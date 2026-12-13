// The controller: view, search, unseen problems, reveal.
import 'dart:convert';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controller_rig.dart';
import 'support/helpers.dart';

late ControllerRig rig;

DevLogController get c => rig.controller;

void main() {
  setUp(() => rig = ControllerRig());
  tearDown(() => rig.dispose());

  Future<ApiCall> record(String path, {Object? data, int status = 200}) async {
    final inner = Scripted((_, _) => jsonBody({'ok': path}, status: status));
    final adapter = rig.log.record(inner);
    await drain(await adapter.fetch(req(path: path, data: data), null, null));
    await rig.store.settled;
    return rig.store.snapshot().whereType<ApiCall>().last;
  }

  group('view', () {
    test('newest first, filters apply at once', () async {
      await record('/a');
      rig.log.event(DevEventKind.navigation, '/home');
      await record('/b', status: 500);
      await rig.pump();
      expect(c.view.value.entries.map((e) => e.id), [3, 2, 1]);
      expect(c.view.value.total, 3);
      c.setFilter(DevLogFilter.problems);
      expect(c.view.value.entries.map((e) => e.id), [3]);
      c.setFilter(DevLogFilter.events);
      expect(c.view.value.entries.single, isA<AppEvent>());
      c.setFilter(DevLogFilter.calls);
      expect(c.view.value.entries.length, 2);
      expect(c.view.value.isNarrowed, isTrue);
    });

    test(
      'a search waits for a pause (200 ms by default) and finds bodies',
      () async {
        await record('/profile');
        await record('/items', data: {'note': 'needle in body'});
        await rig.pump();
        c.setSearch('nee');
        c.setSearch('needle');
        expect(c.view.value.entries.length, 2, reason: 'not applied yet');
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(c.view.value.query, 'needle');
        expect(c.view.value.entries.map((e) => (e as ApiCall).path), [
          '/v1/items',
        ]);
        c.setSearch('#1');
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(c.view.value.entries.single.id, 1);
        expect(
          DevLogController(
            log: rig.log,
            sessionInfo: () => info,
          ).searchDebounce,
          const Duration(milliseconds: 200),
        );
      },
    );

    test(
      'equal views are equal; a changed entry makes a different one',
      () async {
        await record('/a');
        await rig.pump();
        final first = c.view.value;
        var notified = 0;
        c.view.addListener(() => notified++);
        c.setFilter(DevLogFilter.all);
        expect(c.view.value, first);
        expect(notified, 0, reason: 'same view, no rebuild');
        rig.log.event(DevEventKind.info, 'x');
        await rig.pump();
        expect(c.view.value, isNot(first));
        expect(notified, 1);
        expect(c.view.value.hashCode, c.view.value.hashCode);
      },
    );
  });

  group('unseen problems', () {
    test('counted until seen; a late failure of a seen call counts', () async {
      final call = await record('/a');
      await rig.pump();
      expect(c.unseenProblems.value, 0);
      c.markAllSeen();
      // The call was fine when the tester looked; the app fails it afterwards.
      rig.store.update(
        call.id,
        (e) => (e as ApiCall).copyWith(
          outcome: const DevCallOutcome.failed(
            type: 'ParseFailure',
            code: 'PARSE',
          ),
        ),
      );
      await rig.pump();
      expect(
        c.unseenProblems.value,
        1,
        reason: 'a call that failed after it was seen',
      );
      c.markAllSeen();
      expect(c.unseenProblems.value, 0);
    });

    test('clear empties the log and the count', () async {
      await record('/a', status: 500);
      await rig.pump();
      expect(c.unseenProblems.value, 1);
      c.clear();
      await rig.pump();
      expect(c.unseenProblems.value, 0);
      expect(c.view.value.total, 0);
    });
  });

  group('reveal', () {
    test(
      'off by default; the switch shows credentials in every render path',
      () async {
        final call = await record(
          '/login',
          data: {'password': 'S3cret!pass', 'phone': '+15550100000'},
        );
        expect(c.revealSecrets.value, isFalse);
        expect(c.entryText(call), isNot(contains('S3cret!pass')));
        expect(c.entryText(call), contains('+15550100000'));
        expect(c.curl(call), isNot(contains('S3cret!pass')));
        final maskedBody = call.requestBody!.text;
        expect(c.shown(call, maskedBody), maskedBody);

        c.revealSecrets.value = true;
        expect(c.entryText(call), contains('S3cret!pass'));
        expect(c.curl(call), contains('S3cret!pass'));
        expect(c.shown(call, maskedBody), contains('S3cret!pass'));
        // The stored entry itself never holds it.
        expect(call.requestBody!.text, isNot(contains('S3cret!pass')));
      },
    );

    test(
      'a revealed password with quotes still gives a runnable curl',
      () async {
        const password = 'it\'s"x\\pw';
        final call = await record('/login', data: {'password': password});
        expect(c.curl(call), startsWith('# Replace the masked values'));
        c.revealSecrets.value = true;
        final command = c.curl(call);
        final data = jsonEncode({'password': password});
        expect(
          command,
          contains("--data-raw '${data.replaceAll("'", "'\\''")}'"),
        );
        expect(command, isNot(contains('Replace the masked values')));
      },
    );

    test('a new controller starts hidden: the switch is not remembered', () {
      rig.controller.revealSecrets.value = true;
      final other = DevLogController(log: rig.log, sessionInfo: () => info);
      expect(other.revealSecrets.value, isFalse);
      other.dispose();
    });
  });

  group('settings', () {
    test('kept in memory by default', () async {
      expect(c.loadSetting(DevLogPersistence.bubbleKey), isNull);
      await c.saveSetting(DevLogPersistence.bubbleKey, '1.0,0.2');
      expect(c.loadSetting(DevLogPersistence.bubbleKey), '1.0,0.2');
    });

    test('a failing store is swallowed', () async {
      final other = ControllerRig(persistence: ThrowingPersistence());
      expect(other.controller.loadSetting('k'), isNull);
      await other.controller.saveSetting('k', 'v');
      other.dispose();
    });
  });
}
