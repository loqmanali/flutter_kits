// The list: empty, ready, narrowed, many rows, preview, filter, export,
// clear, copy all.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dev_log_kit/src/presentation/sheets/dev_log_confirm_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

void main() {
  late UiRig ui;
  setUp(() => ui = UiRig());
  tearDown(() => ui.dispose());

  Future<void> pumpLog(WidgetTester tester, {double width = 390}) async {
    usePhone(tester, width);
    await tester.pumpWidget(ui.app());
    await ui.settle(tester);
    await openLog(tester);
  }

  /// Waits for real work (a file is written) and the frames after it.
  Future<void> work(WidgetTester tester) async {
    await tester.pumpAndSettle();
    // Each step of the file work is real IO; its continuation runs on a pump.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<InkWell>(
            find
                .descendant(
                  of: find.widgetWithText(Material, label),
                  matching: find.byType(InkWell),
                )
                .first,
          )
          .onTap !=
      null;

  testWidgets('an empty log says so, and Clear, Copy all and Export wait', (
    tester,
  ) async {
    await pumpLog(tester);
    expect(find.text('Nothing recorded yet'), findsOneWidget);
    expect(enabled(tester, 'Clear'), isFalse);
    expect(enabled(tester, 'Copy all'), isFalse);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.ios_share_rounded),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a ready log: count, groups, clock, newest first', (
    tester,
  ) async {
    ui.addVariety();
    await pumpLog(tester);
    expect(find.text('13 entries · 5 problems'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text(LogFormat.isolate('14:03')), findsOneWidget);
    expect(find.text('14:03:10'), findsWidgets);
    expect(
      find.byKey(const ValueKey(13)),
      findsOneWidget,
      reason: 'the newest event',
    );
    expect(
      find.byKey(const ValueKey(1)),
      findsNothing,
      reason: 'the oldest is far below',
    );
    expect(find.text('Failure'), findsWidgets);
  });

  testWidgets('many rows are built lazily and reachable', (tester) async {
    for (var i = 0; i < 300; i++) {
      ui.addCall(status: 200, path: '/v1/item/$i', secondsLater: i);
    }
    await pumpLog(tester);
    final built = find.byWidgetPredicate((w) => w.key is ValueKey<int>);
    expect(built.evaluate().length, lessThan(40));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey(1)),
      800,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const ValueKey(1)), findsOneWidget);
  });

  testWidgets('filters narrow the list, a search that finds nothing says so', (
    tester,
  ) async {
    ui.addVariety();
    await pumpLog(tester);
    await tester.tap(find.text('Problems'));
    await tester.pumpAndSettle();
    expect(find.text('5 entries · 5 problems'), findsOneWidget);
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('5 entries · 2 problems'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz-nothing');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches'), findsOneWidget);
    expect(find.text('0 entries · 0 problems'), findsOneWidget);
  });

  testWidgets('a row opens its entry with one tap', (tester) async {
    ui.addCall(status: 404, withSecret: true);
    await pumpLog(tester);
    await openEntry(tester, 1);
    expect(find.text('Request details'), findsOneWidget);
  });

  for (final width in [360.0, 390.0, 412.0]) {
    for (final locale in ['en', 'ar']) {
      testWidgets('a long status keeps the clock on its line, $width $locale', (
        tester,
      ) async {
        usePhone(tester, width);
        ui.rig.store.add(
          (id) => ApiCall(
            id: id,
            at: ui.shownAt,
            method: 'POST',
            origin: 'https://api.example.com',
            path: '/v1/devices/pairing/confirm',
            phase: CallPhase.done,
            status: 422,
            statusMessage: 'Unprocessable Content',
            duration: const Duration(milliseconds: 231),
            responseBody: const CapturedBody(
              kind: BodyKind.json,
              text: '{}',
              bytes: 312,
            ),
          ),
        );
        await tester.pumpWidget(ui.app(locale: Locale(locale)));
        await ui.settle(tester);
        await openLog(tester);
        final clock = tester.getRect(find.text('14:03:10'));
        final facts = tester.getRect(
          find
              .ancestor(
                of: find.text('422 Unprocessable Content'),
                matching: find.byType(Wrap),
              )
              .first,
        );
        expect(clock.bottom, moreOrLessEquals(facts.bottom, epsilon: 4));
        expect(clock.left, greaterThan(facts.right));
      });
    }
  }

  testWidgets('the filter sheet checks the current one, Bluetooth and Reset', (
    tester,
  ) async {
    ui.addVariety();
    await pumpLog(tester);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Show'), findsOneWidget);
    for (final label in ['All', 'Problems', 'Calls', 'Events', 'Bluetooth']) {
      expect(find.text(label), findsWidgets);
    }
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Bluetooth'),
      ),
    );
    await tester.pumpAndSettle();
    expect(ui.controller.view.value.filter, DevLogFilter.bluetooth);
    expect(find.text('1 entry · 0 problems'), findsOneWidget);
    await tester.tap(find.widgetWithText(Material, 'Bluetooth').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(ui.controller.view.value.filter, DevLogFilter.all);
    expect(find.byType(BottomSheet), findsNothing);
  });

  group('export', () {
    testWidgets('the whole log, secrets masked until the switch is on', (
      tester,
    ) async {
      ui.addCall(status: 404, withSecret: true);
      ui.addCall(status: 200, path: '/v1/fine');
      await pumpLog(tester);
      await tester.tap(find.byTooltip('Export'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Credentials are in the file only if "Reveal secrets" is on.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('The whole log'));
      await work(tester);
      final file = ui.rig.sharer.shared.single;
      expect(file.name, startsWith('developer-log-'));
      expect(file.text, contains(mask));
      expect(file.text, isNot(contains(raw)));
      expect(find.text('Shared 2 entries'), findsOneWidget);
    });

    testWidgets('what the list shows, with the secrets revealed', (
      tester,
    ) async {
      ui.addCall(status: 404, withSecret: true);
      ui.addCall(status: 200, path: '/v1/fine');
      await pumpLog(tester);
      await tester.tap(find.text('Problems'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Export'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Reveal secrets'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('What the list shows now'));
      await work(tester);
      final text = ui.rig.sharer.shared.single.text;
      expect(text, contains(raw));
      expect(text, isNot(contains('/v1/fine')));
    });

    testWidgets('a share that fails is said, not thrown', (tester) async {
      ui.addCall();
      ui.rig.sharer.failWith = Exception('no sheet');
      await pumpLog(tester);
      await tester.tap(find.byTooltip('Export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('The whole log'));
      await work(tester);
      expect(find.text('The file could not be shared.'), findsOneWidget);
    });
  });

  group('clear and copy all', () {
    testWidgets('Clear asks first; Cancel keeps everything', (tester) async {
      ui.addVariety();
      await pumpLog(tester);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Clear the log?'), findsOneWidget);
      expect(ui.controller.store.length, 13);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(ui.controller.store.length, 13);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(DevLogConfirmDialog),
          matching: find.text('Clear'),
        ),
      );
      await ui.settle(tester);
      expect(ui.controller.store.length, 0);
      expect(find.text('Nothing recorded yet'), findsOneWidget);
    });

    testWidgets('Copy all copies what the list shows, oldest first', (
      tester,
    ) async {
      final copied = captureClipboard(tester);
      ui.addCall(status: 200, path: '/v1/first');
      ui.addCall(status: 500, path: '/v1/second');
      ui.addCall(status: 200, path: '/v1/third');
      await pumpLog(tester);
      await tester.tap(find.text('Copy all'));
      await tester.pumpAndSettle();
      expect(
        copied.single.indexOf('/v1/first'),
        lessThan(copied.single.indexOf('/v1/third')),
      );
      expect(find.text('Copied 3 entries'), findsOneWidget);
      await tester.tap(find.text('Problems'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy all'));
      await tester.pumpAndSettle();
      expect(copied.last, contains('/v1/second'));
      expect(copied.last, isNot(contains('/v1/first')));
    });
  });
}
