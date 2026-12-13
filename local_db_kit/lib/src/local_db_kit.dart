import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:local_db_kit/src/encryption/encryption_resolver.dart';
import 'package:local_db_kit/src/local_db_options.dart';
import 'package:local_db_kit/src/recovery/set_aside.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Entry point for the kit's plumbing.
///
/// You bring a `@DriftDatabase` and its tables; this class builds the
/// [QueryExecutor] underneath it. Nothing here knows about your schema.
///
/// ```dart
/// @DriftDatabase(tables: [Users, Orders])
/// class MyDb extends $MyDb {
///   MyDb(super.e);
///   @override
///   int get schemaVersion => 1;
/// }
///
/// final db = MyDb(LocalDbKit.openExecutor(const LocalDbOptions(name: 'my.sqlite')));
/// ```
///
/// On sqlite3 v3 the native library is bundled via build hooks (see the
/// `hooks:` block in this package's pubspec). Encryption uses the
/// SQLite3MultipleCiphers build — there is no runtime library override to
/// register, and `sqlcipher_flutter_libs` is not used.
abstract final class LocalDbKit {
  /// Builds a lazily-opened on-disk [QueryExecutor] for [options].
  ///
  /// The (async) path resolution, native setup, and optional key resolution all
  /// run on first query via [LazyDatabase] — not in your database constructor.
  /// The native sqlite work runs on a background isolate so it stays off the UI
  /// thread.
  ///
  /// An encrypted database that cannot be decrypted is renamed into a
  /// `<name>.quarantine-<UTC stamp>` directory beside it and a fresh, empty one
  /// is opened. Nothing is deleted (only [deleteDatabase] removes the copy);
  /// see [quarantinedFileCount]. If the rename
  /// fails the open fails with a [FileSystemException].
  static QueryExecutor openExecutor(LocalDbOptions options) {
    return LazyDatabase(() async {
      final file = await _resolveFile(options);

      if (Platform.isAndroid) {
        // The default sqlite temp location isn't always writable by the native
        // library on Android. Harmless elsewhere.
        sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
      }

      final passphrase = await EncryptionResolver().resolve(options.encryption);

      // Before any probe or open: a set-aside the last launch did not finish
      // leaves the main file beside side files it no longer has.
      finishInterruptedSetAside(file);

      // A file this key cannot decrypt (a plaintext database from before
      // encryption was enabled, or a key lost from the keychain) is renamed
      // aside, never deleted, so a fresh database can take its place. Probed
      // here so the failure surfaces now, not on the first real query.
      if (passphrase != null && file.existsSync()) {
        _setAsideIfUndecryptable(file, options, passphrase);
      }

      // Encrypted databases open on the CURRENT isolate, not a background one.
      // `NativeDatabase.createInBackground` spawns a Dart isolate whose FFI
      // `@Native` lookups for `package:sqlite3` don't inherit the app's
      // native-asset mapping to the bundled SQLite3MultipleCiphers build — so
      // there the connection resolves to a plain SQLite with no cipher support,
      // and the key pragmas throw. Opening here keeps the mc library that the
      // main isolate (and the decryption probe above) already sees. The open is a
      // one-time cost at boot, not per-query, so the UI-thread impact is
      // negligible. Plain (unencrypted) databases keep the background open.
      if (passphrase != null) {
        return NativeDatabase(
          file,
          logStatements: options.logStatements,
          setup: (db) => _configureConnection(db, options, passphrase),
        );
      }

      return NativeDatabase.createInBackground(
        file,
        logStatements: options.logStatements,
        setup: (db) => _configureConnection(db, options, passphrase),
      );
    });
  }

  /// An in-memory executor for tests and ephemeral use. Never touches disk and
  /// is never encrypted (there is no file to protect).
  static QueryExecutor inMemory({bool foreignKeys = true}) {
    return NativeDatabase.memory(
      setup: (db) {
        if (foreignKeys) db.execute('PRAGMA foreign_keys = ON;');
      },
    );
  }

  /// Wipes everything on disk for [options]: the database file, its `-wal`,
  /// `-shm` and `-journal` files and every copy set aside as undecryptable.
  /// Other databases are untouched. Useful for "log out and wipe local data"
  /// flows. The database must be closed first.
  static Future<void> deleteDatabase(LocalDbOptions options) async =>
      wipeDatabase(await _resolveFile(options));

  /// Number of files kept from databases that could not be decrypted (each copy
  /// is the database file plus any `-wal`, `-shm` and `-journal` beside it).
  /// Zero means nothing was ever set aside. See [openExecutor].
  static Future<int> quarantinedFileCount(LocalDbOptions options) async =>
      setAsideFileCount(await _resolveFile(options));

  /// sqlite's "file is not a database": what an encrypted file answers when the
  /// key is wrong.
  static const int _sqliteNotADb = 26;

  /// Sets [file] aside if [passphrase] cannot decrypt it.
  ///
  /// Only [_sqliteNotADb] counts. Anything else (locked, unreadable, disk
  /// error, no cipher support) is rethrown with every file untouched.
  static void _setAsideIfUndecryptable(
    File file,
    LocalDbOptions options,
    String passphrase,
  ) {
    Database? probe;
    try {
      // Read-only and immutable: a plain open would delete an unreadable
      // -journal and remove -wal/-shm on close, destroying the side files the
      // set-aside copy must keep.
      probe = sqlite3.open(
        Uri.file(file.path).replace(query: 'immutable=1').toString(),
        uri: true,
        mode: OpenMode.readOnly,
      );
      _configureConnection(probe, options, passphrase);
      // The key is only verified by reading a page.
      probe.select('PRAGMA user_version;');
      return;
    } on SqliteException catch (e) {
      if (e.resultCode != _sqliteNotADb) rethrow;
    } finally {
      probe?.close();
    }
    setAside(file);
  }

  /// Runs the per-connection setup: applies the encryption key (when present)
  /// before any other access, then enforces foreign keys.
  ///
  /// Runs on the background isolate opened by [NativeDatabase.createInBackground].
  static void _configureConnection(
    Database db,
    LocalDbOptions options,
    String? passphrase,
  ) {
    if (passphrase != null) {
      // Guard against silently writing plaintext: if the bundled sqlite build
      // is plain upstream (no `source: sqlite3mc` hook), the key pragmas are
      // accepted as no-ops and the data would NOT be encrypted. SQLCipher
      // exposes `cipher_version`; SQLite3MultipleCiphers exposes `cipher`.
      if (!_hasCipherSupport(db)) {
        throw StateError(
          'local_db_kit: encryption was requested but the bundled sqlite3 has '
          'no cipher support. Add the `hooks: { user_defines: { sqlite3: '
          '{ source: sqlite3mc } } }` block to your app pubspec.yaml.',
        );
      }
      // SQLite3MultipleCiphers, configured for SQLCipher-compatible encryption.
      // These must run before any read/write on the connection.
      final escaped = passphrase.replaceAll("'", "''");
      db
        ..execute("PRAGMA cipher = 'sqlcipher';")
        ..execute('PRAGMA legacy = 4;')
        ..execute("PRAGMA key = '$escaped';");
    }

    if (options.foreignKeys) {
      db.execute('PRAGMA foreign_keys = ON;');
    }
  }

  static bool _hasCipherSupport(Database db) {
    if (db.select('PRAGMA cipher_version;').isNotEmpty) {
      return true;
    }

    return db.select('PRAGMA cipher;').isNotEmpty;
  }

  static Future<File> _resolveFile(LocalDbOptions options) async {
    final dir = await _baseDirectory(options.directory);
    return File(p.join(dir.path, options.name));
  }

  static Future<Directory> _baseDirectory(DbDirectory which) {
    switch (which) {
      case DbDirectory.documents:
        return getApplicationDocumentsDirectory();
      case DbDirectory.support:
        return getApplicationSupportDirectory();
      case DbDirectory.temporary:
        return getTemporaryDirectory();
    }
  }
}
