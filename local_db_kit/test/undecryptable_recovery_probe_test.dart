import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_db_kit/local_db_kit.dart';
import 'package:sqlite3/sqlite3.dart';

import 'recovery_fixture.dart';

/// What counts as a decryption failure, and what must be left untouched.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fx = RecoveryFixture.register();
  final rightKey = RecoveryFixture.options(key: 'the-right-key');

  test('a file the key opens is left alone', () async {
    fx.writeEncrypted('replica.sqlite', 'the-right-key');

    expect(await fx.countTables(rightKey), 1);
    expect(fx.setAside('replica.sqlite'), isEmpty);
  });

  test('a locked database is not set aside', () async {
    fx.writeEncrypted('replica.sqlite', 'the-right-key');
    final bytes = fx.file('replica.sqlite').readAsBytesSync();
    final locked = fx.openKeyed('replica.sqlite', 'the-right-key')
      ..execute('BEGIN EXCLUSIVE;');
    try {
      await expectLater(
        fx.countTables(rightKey),
        throwsA(
          isA<SqliteException>().having((e) => e.resultCode, 'code', 5),
        ),
      );
      expect(fx.file('replica.sqlite').readAsBytesSync(), bytes);
      expect(fx.setAside('replica.sqlite'), isEmpty);
    } finally {
      locked
        ..execute('ROLLBACK;')
        ..close();
    }
  });

  test('an unreadable file and its side files are untouched', () async {
    fx.writeEncrypted('replica.sqlite', 'the-right-key');
    final file = fx.file('replica.sqlite');
    final journal = fx.file('replica.sqlite-journal')
      ..writeAsStringSync('hot journal bytes');
    final wal = fx.file('replica.sqlite-wal')..writeAsStringSync('wal bytes');
    final bytes = file.readAsBytesSync();
    Process.runSync('chmod', ['000', file.path]);
    try {
      await expectLater(
        fx.countTables(rightKey),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      Process.runSync('chmod', ['644', file.path]);
    }
    expect(file.readAsBytesSync(), bytes);
    expect(journal.readAsStringSync(), 'hot journal bytes');
    expect(wal.readAsStringSync(), 'wal bytes');
    expect(fx.setAside('replica.sqlite'), isEmpty);
  }, testOn: '!windows');

  for (final tableBeforeWal in [true, false]) {
    test('an uncheckpointed WAL is not set aside (table '
        '${tableBeforeWal ? 'before' : 'inside'} the WAL)', () async {
      if (tableBeforeWal) {
        fx.openKeyed('src.sqlite', 'the-right-key')
          ..execute('CREATE TABLE t (v TEXT);')
          ..close();
      }
      final writer = fx.openKeyed('src.sqlite', 'the-right-key')
        ..execute('PRAGMA journal_mode = WAL;')
        ..execute('PRAGMA wal_autocheckpoint = 0;');
      if (!tableBeforeWal) writer.execute('CREATE TABLE t (v TEXT);');
      writer.execute("INSERT INTO t VALUES ('row');");
      // Copy while the writer is open: main + WAL, no shm, no checkpoint.
      fx.file('src.sqlite').copySync(fx.file('replica.sqlite').path);
      fx.file('src.sqlite-wal').copySync(fx.file('replica.sqlite-wal').path);
      writer.close();

      expect(await fx.countTables(rightKey), 1);
      expect(fx.setAside('replica.sqlite'), isEmpty);
    });
  }

  test('an unencrypted open never moves a file', () async {
    fx.writeEncrypted('replica.sqlite', 'the-right-key');
    final bytes = fx.file('replica.sqlite').readAsBytesSync();

    await expectLater(
      fx.countTables(const LocalDbOptions(name: 'replica.sqlite')),
      throwsA(anything),
    );
    expect(fx.file('replica.sqlite').readAsBytesSync(), bytes);
    expect(fx.setAside('replica.sqlite'), isEmpty);
  });
}
