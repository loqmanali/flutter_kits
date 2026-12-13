// The shared file: masked, capped, real, and gone afterwards.
import 'dart:convert';
import 'dart:io';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controller_rig.dart';
import 'support/helpers.dart';

late ControllerRig rig;

Future<void> recordLogin() async {
  final adapter = rig.log.record(
    Scripted(
      (_, _) =>
          jsonBody({'accessToken': 'mock-access-3-99120044', 'name': 'Tester'}),
    ),
  );
  await drain(
    await adapter.fetch(
      req(
        method: 'POST',
        path: '/login',
        data: {'phone': '+15550100000', 'password': 'S3cret!pass'},
        headers: {'Authorization': 'Bearer mock-access-17-1837462910'},
      ),
      null,
      null,
    ),
  );
}

void main() {
  setUp(() => rig = ControllerRig());
  tearDown(() => rig.dispose());

  test('credentials stay masked, everything else is in the file', () async {
    await recordLogin();
    final result = await rig.controller.export();
    final shared = rig.sharer.shared.single;
    expect(shared.existed, isTrue);
    expect(shared.name, 'developer-log-20261208-140322.txt');
    for (final raw in ['S3cret!pass', '1837462910', '99120044']) {
      expect(shared.text, isNot(contains(raw)), reason: raw);
    }
    // D3: the tester sees the rest, personal data included.
    expect(shared.text, contains('+15550100000'));
    expect(shared.text, contains('"name": "Tester"'));
    expect(shared.text, contains('Example developer log'));
    expect(shared.text, contains('Device: test phone'));
    expect(result.entries, 1);
    expect(result.revealed, isFalse);
    expect(result.bytes, utf8.encode(shared.text).length);
  });

  test(
    'with the switch on at export time the file holds them in full',
    () async {
      await recordLogin();
      rig.controller.revealSecrets.value = true;
      final result = await rig.controller.export();
      final text = rig.sharer.shared.single.text;
      expect(result.revealed, isTrue);
      expect(text, contains('S3cret!pass'));
      expect(text, contains('mock-access-17-1837462910'));
      expect(text, contains('99120044'));
      expect(text, contains('IN THIS FILE in full'));
    },
  );

  test('the backend address in the header is masked too', () async {
    await recordLogin();
    await rig.controller.export();
    final head = rig.sharer.shared.single.text
        .split('\n')
        .firstWhere((l) => l.startsWith('Backend:'));
    expect(
      head,
      'Backend: https://api.example.com/v1?token=${head.split('token=').last}',
    );
    expect(head, isNot(contains('abcdef123456')));
    expect(head, isNot(contains('user:pw')));
  });

  test(
    'a real file in a folder made for it, deleted when the share is done',
    () async {
      await recordLogin();
      await rig.controller.export();
      final path = rig.sharer.lastPath!;
      expect(path, startsWith(rig.temp.path));
      expect(rig.sharer.shared.single.existed, isTrue);
      expect(File(path).existsSync(), isFalse);
      expect(Directory(File(path).parent.path).existsSync(), isFalse);
      expect(rig.temp.listSync(), isEmpty);
    },
  );

  test(
    'also deleted when the share sheet fails, and the error reaches the caller',
    () async {
      await recordLogin();
      rig.sharer.failWith = StateError('no share sheet');
      await expectLater(rig.controller.export(), throwsStateError);
      expect(rig.temp.listSync(), isEmpty);
    },
  );

  test(
    'never says nothing was written: it says where, and who deletes it',
    () async {
      await recordLogin();
      await rig.controller.export();
      final text = rig.sharer.shared.single.text.toLowerCase();
      expect(text, isNot(contains('nothing is written')));
      expect(text, isNot(contains('nothing written')));
      expect(text, contains('temporary folder'));
      expect(text, contains('deletes its own copy'));
    },
  );

  test(
    'a huge log is capped: newest entries kept, a visible note says so',
    () async {
      final capped = ControllerRig(exporter: const LogExporter(maxBytes: 4000));
      for (var i = 0; i < 100; i++) {
        capped.log.event(DevEventKind.info, 'event number $i ${'x' * 100}');
      }
      final result = await capped.controller.export();
      final text = capped.sharer.shared.single.text;
      expect(result.omitted, greaterThan(0));
      expect(result.entries + result.omitted, 100);
      expect(text, contains('TRUNCATED'));
      expect(text, contains('the ${result.omitted} oldest entries'));
      expect(text, contains('event number 99'));
      expect(text, isNot(contains('event number 0 ')));
      expect(text.length, lessThan(4000 + 2000));
      // Still oldest first inside the file.
      expect(
        text.indexOf('event number ${100 - result.entries}'),
        lessThan(text.indexOf('event number 99')),
      );
      capped.dispose();
    },
  );

  test('"filtered" exports only what the list shows', () async {
    await recordLogin();
    rig.log.event(DevEventKind.bluetooth, 'scan started');
    await rig.pump();
    rig.controller.setFilter(DevLogFilter.events);
    final result = await rig.controller.export(filtered: true);
    final text = rig.sharer.shared.single.text;
    expect(result.entries, 1);
    expect(text, contains('BLUETOOTH: scan started'));
    expect(text, isNot(contains('POST /v1/login')));
  });

  test(
    'an entry that waits on a background decode is in the file complete',
    () async {
      final heavy = ControllerRig();
      final big = 'z' * 200000;
      final adapter = heavy.log.record(
        Scripted(
          (_, _) => jsonBody({'blob': big, 'password': 'late-secret-1'}),
        ),
      );
      await drain(await adapter.fetch(req(), null, null));
      await heavy.controller.export();
      final text = heavy.sharer.shared.single.text;
      expect(text, contains('Response body (JSON'));
      expect(text, isNot(contains('late-secret-1')));
      heavy.dispose();
    },
  );

  test('an export that fails while writing leaves no folder behind', () async {
    await expectLater(
      const LogExporter().write(
        root: rig.temp,
        fileName: 'x.txt',
        entries: const [],
        render: (e) => '',
        header: (counts) => throw const FormatException('no header'),
      ),
      throwsFormatException,
    );
    expect(rig.temp.listSync(), isEmpty);
  });
}
