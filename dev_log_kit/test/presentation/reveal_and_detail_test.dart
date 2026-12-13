// The reveal switch on every surface that shows text out of an entry, and
// the two detail pages.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

void main() {
  late UiRig ui;
  setUp(() => ui = UiRig());
  tearDown(() => ui.dispose());

  Future<void> pumpLog(WidgetTester tester) async {
    usePhone(tester, 390);
    await tester.pumpWidget(ui.app());
    await ui.settle(tester);
    await openLog(tester);
  }

  Future<void> flip(WidgetTester tester) async {
    final label = find.text('Reveal secrets').first;
    await tester.ensureVisible(label);
    await tester.pumpAndSettle();
    await tester.tap(label);
    await tester.pumpAndSettle();
  }

  /// Text of the dark blocks included (they are rich text).
  String screen(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((t) => t.text.toPlainText())
      .join('\n');

  void expectMasked(WidgetTester tester) {
    expect(screen(tester), contains(mask));
    expect(screen(tester), isNot(contains(raw)));
  }

  void expectRaw(WidgetTester tester) {
    expect(screen(tester), contains(raw));
    expect(screen(tester), isNot(contains(mask)));
  }

  testWidgets('a row: masked, raw, masked again', (tester) async {
    ui.addEvent(DevEventKind.session, 'guest -> signedIn token=$mask');
    await pumpLog(tester);
    await tester.ensureVisible(find.byKey(const ValueKey(1)));
    await tester.pumpAndSettle();
    expectMasked(tester);
    ui.controller.revealSecrets.value = true;
    await tester.pumpAndSettle();
    expectRaw(tester);
    ui.controller.revealSecrets.value = false;
    await tester.pumpAndSettle();
    expectMasked(tester);
  });

  testWidgets('the backend URL of the session card follows the switch', (
    tester,
  ) async {
    await pumpLog(tester);
    expect(allText(tester), isNot(contains('abcdef123456')));
    await flip(tester);
    expect(allText(tester), contains('abcdef123456'));
  });

  group('call detail', () {
    Future<void> openCall(WidgetTester tester) async {
      ui.controller.updateSettings(const DevLogViewSettings(headersOpen: true));
      ui.addCall(status: 404, withSecret: true);
      await pumpLog(tester);
      await openEntry(tester, 1);
    }

    Future<void> side(WidgetTester tester, String name) async {
      await tester.tap(find.byKey(ValueKey('dev-log-side-$name')));
      await tester.pumpAndSettle();
    }

    testWidgets('opens on the response, one side at a time', (tester) async {
      await openCall(tester);
      expect(screen(tester), contains('404 OK'));
      expect(screen(tester), contains('212 ms'));
      expect(screen(tester), contains('40 B'));
      expect(screen(tester), contains('Content-Type'));
      expect(screen(tester), isNot(contains('Authorization')));
      expect(screen(tester), isNot(contains('req-1')));
      await side(tester, 'request');
      expect(screen(tester), contains('Authorization'));
      expect(screen(tester), contains('?token=$mask&page=2'));
      expect(screen(tester), contains('{"password": "$mask"}'));
      expect(screen(tester), isNot(contains('Content-Type')));
    });

    testWidgets('masked, raw, masked on screen and on every copy', (
      tester,
    ) async {
      final copied = captureClipboard(tester);
      await openCall(tester);
      await side(tester, 'request');
      Future<void> copyAll() async {
        for (final key in ['dev-log-copy-headers', 'dev-log-copy-body']) {
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pump();
        }
        await tester.tap(find.text('cURL'));
        await tester.tap(find.byTooltip('Share'));
        await tester.pump();
      }

      expectMasked(tester);
      await copyAll();
      expect(copied, hasLength(3), reason: 'headers, body, cURL');
      for (final text in [...copied, ui.rig.sharer.texts.last]) {
        expect(text, contains(mask));
        expect(text, isNot(contains(raw)));
      }
      copied.clear();
      ui.controller.revealSecrets.value = true;
      await tester.pumpAndSettle();
      expectRaw(tester);
      await copyAll();
      expect(copied[2], contains("-H 'Authorization: Bearer $raw'"));
      for (final text in [...copied, ui.rig.sharer.texts.last]) {
        expect(text, contains(raw));
        expect(text, isNot(contains(mask)));
      }
      ui.controller.revealSecrets.value = false;
      await tester.pumpAndSettle();
      expectMasked(tester);
    });

    testWidgets('a call that left the log says so', (tester) async {
      await openCall(tester);
      ui.controller.clear();
      await ui.settle(tester);
      expect(find.text('This entry is gone'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing recorded yet'), findsOneWidget);
    });

    testWidgets('no response yet says so', (tester) async {
      ui.addCall(status: null, phase: CallPhase.sent, path: '/v1/waiting');
      await pumpLog(tester);
      await openEntry(tester, 1);
      expect(find.text('No response yet'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget, reason: 'the pill');
    });

    testWidgets('a call that never got an answer shows the transport error', (
      tester,
    ) async {
      ui.addCall(
        status: null,
        phase: CallPhase.failed,
        errorType: 'connectionError',
        error: 'Failed host lookup',
      );
      await pumpLog(tester);
      await openEntry(tester, 1);
      expect(find.text('No response'), findsOneWidget);
      expect(find.text('connectionError: Failed host lookup'), findsOneWidget);
    });
  });

  group('event detail', () {
    testWidgets('message, number, repeats, detail, copy', (tester) async {
      final copied = captureClipboard(tester);
      ui.addEvent(
        DevEventKind.error,
        'Bad state token=$mask',
        detail: '#0  main (package:app/main.dart:10)',
        repeats: 3,
      );
      await pumpLog(tester);
      await openEntry(tester, 1);
      expect(find.text('Error'), findsWidgets);
      expect(allText(tester), contains('#0  main (package:app/main.dart:10)'));
      expect(allText(tester), contains('×3'));
      expectMasked(tester);
      await flip(tester);
      expectRaw(tester);
      await tester.tap(find.byTooltip('Copy details'));
      await tester.pump();
      expect(copied.single, contains('token=$raw'));
    });
  });
}
