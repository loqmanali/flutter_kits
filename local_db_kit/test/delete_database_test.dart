import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_db_kit/local_db_kit.dart';

import 'recovery_fixture.dart';

/// An explicit wipe leaves nothing of that database behind, and nothing else
/// is touched.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fx = RecoveryFixture.register();
  const options = LocalDbOptions(name: 'replica.sqlite');

  List<String> remaining() => [
    for (final e in fx.dir.listSync(recursive: true))
      e.path.substring(fx.dir.path.length + 1),
  ]..sort();

  void write(String path) => fx.file(path)
    ..createSync(recursive: true)
    ..writeAsStringSync('previous user');

  test('removes the file, side files, marker and every copy', () async {
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      write('replica.sqlite$suffix');
    }
    write('replica.sqlite.quarantine-pending');
    write('replica.sqlite.quarantine-20260101T120000Z/replica.sqlite');
    write('replica.sqlite.quarantine-20260101T120000Z/replica.sqlite-wal');
    write('replica.sqlite.quarantine-20260101T120000Z-1/replica.sqlite');

    await LocalDbKit.deleteDatabase(options);

    expect(remaining(), isEmpty);
    expect(await LocalDbKit.quarantinedFileCount(options), 0);
  });

  test('removes copies even when the database file is already gone', () async {
    write('replica.sqlite.quarantine-20260101T120000Z/replica.sqlite');

    await LocalDbKit.deleteDatabase(options);

    expect(remaining(), isEmpty);
  });

  test('leaves other databases and their copies alone', () async {
    const siblings = [
      'other.sqlite',
      'other.sqlite.quarantine-20260101T120000Z/other.sqlite',
      'replica.sqlite2',
      'replica.sqlite2-wal',
      'replica.sqlite2.quarantine-pending',
      'replica.sqlite2.quarantine-20260101T120000Z/replica.sqlite2',
      'replica.sqlitex.quarantine-20260101T120000Z/replica.sqlitex',
      'replica.sqlite.quarantine-not-a-stamp/keep',
    ];
    siblings.forEach(write);
    write('replica.sqlite');
    final kept = remaining()..remove('replica.sqlite');

    await LocalDbKit.deleteDatabase(options);

    expect(remaining(), kept);
  });

  test('a missing directory is not an error', () async {
    await LocalDbKit.deleteDatabase(
      const LocalDbOptions(name: 'nowhere/replica.sqlite'),
    );
    expect(Directory('${fx.dir.path}/nowhere').existsSync(), isFalse);
  });
}
