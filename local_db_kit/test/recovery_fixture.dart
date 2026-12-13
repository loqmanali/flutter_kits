import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_db_kit/local_db_kit.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart';

/// Shared setup of the undecryptable-recovery tests: a temp directory that the
/// path provider points at, and the helpers every test uses.
class RecoveryFixture {
  RecoveryFixture._();

  late Directory dir;

  /// Registers the per-test setUp/tearDown and returns the fixture.
  static RecoveryFixture register() {
    final fixture = RecoveryFixture._();
    setUp(() {
      fixture.dir = Directory.systemTemp.createTempSync('local_db_kit_rec');
      PathProviderPlatform.instance = _FixedPathProvider(fixture.dir.path);
    });
    tearDown(() => fixture.dir.deleteSync(recursive: true));
    return fixture;
  }

  File file(String name) => File('${dir.path}/$name');

  static LocalDbOptions options({
    String name = 'replica.sqlite',
    String key = 'a-different-key',
  }) => LocalDbOptions(name: name, encryption: EncryptionConfig.withKey(key));

  /// Opens a raw sqlite3 connection keyed the way the kit keys it.
  Database openKeyed(String name, String key) => sqlite3.open(file(name).path)
    ..execute("PRAGMA cipher = 'sqlcipher';")
    ..execute('PRAGMA legacy = 4;')
    ..execute("PRAGMA key = '$key';");

  void writeEncrypted(String name, String key) => openKeyed(name, key)
    ..execute('CREATE TABLE t (v TEXT);')
    ..execute("INSERT INTO t VALUES ('cached-row');")
    ..close();

  /// Opens through the kit, returns 1 if table `t` is there and 0 if not.
  Future<int> countTables(LocalDbOptions options) async {
    final executor = LocalDbKit.openExecutor(options);
    try {
      await executor.ensureOpen(NoopUser());
      final rows = await executor.runSelect(
        "SELECT count(*) AS c FROM sqlite_master WHERE type = 'table' "
        "AND name = 't'",
        const [],
      );
      return rows.single['c']! as int;
    } finally {
      await executor.close();
    }
  }

  List<Directory> setAside(String name) => dir
      .listSync()
      .whereType<Directory>()
      .where((d) => d.path.contains('$name.quarantine-'))
      .toList();
}

class NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

class _FixedPathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FixedPathProvider(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationSupportPath() async => path;

  @override
  Future<String?> getTemporaryPath() async => path;
}
