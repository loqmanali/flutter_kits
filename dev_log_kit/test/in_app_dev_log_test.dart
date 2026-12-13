// The app's side of the log: outcomes, uncaught errors, events.
import 'dart:convert';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/helpers.dart';

void main() {
  late InAppDevLog log;
  setUp(() => log = InAppDevLog(redactor: redactor));

  group('outcome', () {
    test('lands on the recorded call, masked', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      final request = req();
      await rig.send(request);
      rig.log.outcome(
        const DevCallOutcome.failed(
          type: 'ApiFailure',
          code: 'OTP_INVALID',
          status: 400,
          message: 'bad code, password=hunter22',
          detail: 'errorCode: x',
        ),
        request: request,
      );
      final o = rig.call.outcome!;
      expect(o.code, 'OTP_INVALID');
      expect(o.message, isNot(contains('hunter22')));
      expect(rig.call.isProblem, isTrue);
      expect(rig.store.secretsOf(rig.call.id).values, contains('hunter22'));
    });

    test('a failure that never reached the wire gets a line of its own', () {
      log.outcome(
        const DevCallOutcome.failed(type: 'NetworkFailure', code: 'OFFLINE'),
        operation: 'syncProfile',
      );
      final e = log.store.snapshot().single as AppEvent;
      expect(e.kind, DevEventKind.failure);
      expect(e.message, 'syncProfile: NetworkFailure OFFLINE');
      expect(e.isProblem, isTrue);
    });

    test('a decoded answer or a cancelled one adds nothing', () {
      log.outcome(const DevCallOutcome.ok());
      log.outcome(
        const DevCallOutcome.failed(
          type: 'CancelledFailure',
          code: 'CANCELLED',
          cancelled: true,
        ),
      );
      expect(log.store.length, 0);
    });

    test('compatFix is recorded on the call', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      final request = req();
      await rig.send(request);
      rig.log.compatFix(request, ['id', 'name']);
      expect(rig.call.compatFields, ['id', 'name']);
    });
  });

  group('uncaught', () {
    test('keeps the first line and the frames, drops the widget dump', () {
      log.uncaught(
        'RenderFlex overflowed by 12 pixels\nThe relevant error-causing widget was:\n'
        '  Column  file:///lib/a.dart:1\nThe overflowing RenderFlex has an orientation of\n',
        StackTrace.fromString('#0 main (a.dart:1)\n#1 run (b.dart:2)'),
        context: 'during layout',
      );
      final e = log.store.snapshot().single as AppEvent;
      expect(e.message, 'RenderFlex overflowed by 12 pixels (during layout)');
      expect(e.detail, '#0 main (a.dart:1)\n#1 run (b.dart:2)');
      expect(e.detail, isNot(contains('Column')));
    });

    test('credentials in the message and in the context are masked', () {
      log.uncaught(
        'failed: token=abcdef123456',
        null,
        context: 'password=hunter22',
      );
      final e = log.store.snapshot().single as AppEvent;
      expect(e.message, isNot(contains('abcdef123456')));
      expect(e.message, isNot(contains('hunter22')));
      expect(
        log.store.secretsOf(e.id).values,
        containsAll(['abcdef123456', 'hunter22']),
      );
    });

    test(
      'the same error again, even between others, is one line with a count',
      () {
        for (var i = 0; i < 30; i++) {
          log.uncaught('A: boom', null);
          log.uncaught('B: bang', null);
        }
        final events = log.store.snapshot().whereType<AppEvent>().toList();
        expect(events.map((e) => e.message), ['A: boom', 'B: bang']);
        expect(events.map((e) => e.repeats), [30, 30]);
      },
    );

    test('a storm of distinct errors leaves the API history alone', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      for (var i = 0; i < 5; i++) {
        await rig.send(req(path: '/p$i'));
      }
      for (var i = 0; i < 1000; i++) {
        rig.log.uncaught('Error number $i', null);
      }
      expect(rig.calls.length, 5);
      expect(rig.events.length, rig.store.maxErrorEntries);
    });
  });

  group('event', () {
    test('kinds, including bluetooth, and the router repeating itself', () {
      log.event(DevEventKind.navigation, '/home');
      log.event(DevEventKind.navigation, '/home');
      log.event(
        DevEventKind.bluetooth,
        'scan started',
        detail: 'filter: scale',
      );
      log.event(DevEventKind.session, 'guest -> signedIn');
      final events = log.store.snapshot().whereType<AppEvent>().toList();
      expect(events.map((e) => e.kind), [
        DevEventKind.navigation,
        DevEventKind.bluetooth,
        DevEventKind.session,
      ]);
      expect(events[1].detail, 'filter: scale');
      expect(LogText.eventKind(DevEventKind.bluetooth), 'BLUETOOTH');
    });

    test('a message with a credential is masked', () {
      log.event(DevEventKind.info, 'login {"password":"pw-12345678"}');
      expect(
        jsonEncode((log.store.last! as AppEvent).message),
        isNot(contains('pw-12345678')),
      );
    });
  });
}
