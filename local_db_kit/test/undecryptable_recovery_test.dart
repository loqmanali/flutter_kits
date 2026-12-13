import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'recovery_fixture.dart';

/// An encrypted file that cannot be decrypted is renamed aside, never deleted,
/// and a fresh database is opened in its place.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fx = RecoveryFixture.register();
  final options = RecoveryFixture.options();
  const sidecars = ['-wal', '-shm', '-journal'];
  const pending = 'replica.sqlite.quarantine-pending';

  test('a wrong key sets the identical bytes aside and starts empty', () async {
    fx.writeEncrypted('replica.sqlite', 'the-old-key');
    final original = fx.file('replica.sqlite').readAsBytesSync();

    expect(await fx.countTables(options), 0);

    final copy = fx.setAside('replica.sqlite').single;
    expect(File('${copy.path}/replica.sqlite').readAsBytesSync(), original);
    expect(fx.file(pending).existsSync(), isFalse);
  });

  test('a plaintext file is set aside, not deleted', () async {
    fx.file('replica.sqlite').writeAsStringSync('not an encrypted db' * 100);

    expect(await fx.countTables(options), 0);

    final copy = fx.setAside('replica.sqlite').single;
    expect(
      File('${copy.path}/replica.sqlite').readAsStringSync(),
      'not an encrypted db' * 100,
    );
  });

  test('side files move with the database', () async {
    fx.writeEncrypted('replica.sqlite', 'the-old-key');
    for (final suffix in sidecars) {
      fx.file('replica.sqlite$suffix').writeAsStringSync('side $suffix');
    }

    expect(await fx.countTables(options), 0);

    final copy = fx.setAside('replica.sqlite').single;
    for (final suffix in sidecars) {
      expect(
        File('${copy.path}/replica.sqlite$suffix').readAsStringSync(),
        'side $suffix',
      );
    }
  });

  test('a second failure keeps the first copy', () async {
    fx.writeEncrypted('replica.sqlite', 'old-key-0');
    final first = fx.file('replica.sqlite').readAsBytesSync();
    expect(await fx.countTables(options), 0);
    fx.file('replica.sqlite').deleteSync();
    fx.writeEncrypted('replica.sqlite', 'old-key-1');
    final second = fx.file('replica.sqlite').readAsBytesSync();
    expect(await fx.countTables(options), 0);

    final copies = [
      for (final d in fx.setAside('replica.sqlite'))
        File('${d.path}/replica.sqlite').readAsBytesSync(),
    ];
    expect(copies, unorderedEquals([first, second]));
  });

  test('a crash between moves is finished before the database opens', () async {
    // The -wal already moved, the main file not yet. The RIGHT key is used on
    // purpose: opening now would use the main file without its WAL.
    fx.writeEncrypted('replica.sqlite', 'the-right-key');
    final original = fx.file('replica.sqlite').readAsBytesSync();
    const target = 'replica.sqlite.quarantine-20260101T120000Z';
    Directory('${fx.dir.path}/$target').createSync();
    fx.file(pending).writeAsStringSync(target);
    fx.file('$target/replica.sqlite-wal').writeAsStringSync('committed pages');
    fx.file('replica.sqlite-shm').writeAsStringSync('shm');

    expect(
      await fx.countTables(RecoveryFixture.options(key: 'the-right-key')),
      0,
    );

    expect(fx.file('$target/replica.sqlite').readAsBytesSync(), original);
    expect(
      fx.file('$target/replica.sqlite-wal').readAsStringSync(),
      'committed pages',
    );
    expect(fx.file('$target/replica.sqlite-shm').readAsStringSync(), 'shm');
    expect(fx.file(pending).existsSync(), isFalse);
    expect(fx.setAside('replica.sqlite'), hasLength(1));
  });

  test('a crash after the last move never overwrites the copy', () async {
    const target = 'replica.sqlite.quarantine-20260101T120000Z';
    Directory('${fx.dir.path}/$target').createSync();
    fx.file('$target/replica.sqlite').writeAsStringSync('earlier data');
    fx.file(pending).writeAsStringSync(target);
    fx.writeEncrypted('replica.sqlite', 'the-right-key');

    expect(
      await fx.countTables(RecoveryFixture.options(key: 'the-right-key')),
      1,
    );

    expect(
      fx.file('$target/replica.sqlite').readAsStringSync(),
      'earlier data',
    );
    expect(fx.file(pending).existsSync(), isFalse);
  });

  test('a marker with no name yet does not block the next start', () async {
    fx.writeEncrypted('replica.sqlite', 'the-old-key');
    fx.file(pending).createSync();

    expect(await fx.countTables(options), 0);

    expect(fx.setAside('replica.sqlite'), hasLength(1));
    expect(fx.file(pending).existsSync(), isFalse);
  });

  test('a failed move surfaces the error and deletes nothing', () async {
    fx.writeEncrypted('replica.sqlite', 'the-old-key');
    final original = fx.file('replica.sqlite').readAsBytesSync();
    const target = 'replica.sqlite.quarantine-20260101T120000Z';
    // A directory where the -wal must land makes that rename fail.
    final blocker = Directory('${fx.dir.path}/$target/replica.sqlite-wal/x')
      ..createSync(recursive: true);
    fx.file(pending).writeAsStringSync(target);
    fx.file('replica.sqlite-wal').writeAsStringSync('wal');

    await expectLater(
      fx.countTables(options),
      throwsA(isA<FileSystemException>()),
    );
    expect(fx.file('replica.sqlite').readAsBytesSync(), original);
    expect(fx.file('replica.sqlite-wal').readAsStringSync(), 'wal');

    // Once the obstacle is gone, the next start finishes the job.
    blocker.parent.deleteSync(recursive: true);
    expect(await fx.countTables(options), 0);
    expect(fx.file('$target/replica.sqlite').readAsBytesSync(), original);
    expect(fx.file('$target/replica.sqlite-wal').readAsStringSync(), 'wal');
  });
}
