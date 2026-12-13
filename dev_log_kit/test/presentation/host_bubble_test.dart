// The bubble above every screen and the log opening from it.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

void main() {
  late UiRig ui;
  setUp(() => ui = UiRig());
  tearDown(() => ui.dispose());

  Rect bubble(WidgetTester tester) => tester.getRect(find.byKey(bubbleKey));

  Future<void> reduceMotion(WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  group('place', () {
    testWidgets('starts at the start edge, below the middle', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      final at = bubble(tester);
      expect(at.left, lessThan(24));
      expect(at.center.dy, greaterThan(400));
      expect(find.byKey(badgeKey), findsNothing);
    });

    testWidgets('the start edge is the right one in Arabic', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app(locale: const Locale('ar')));
      expect(bubble(tester).right, greaterThan(390 - 24));
    });

    testWidgets('a drag settles on the nearer edge and is kept', (
      tester,
    ) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      await tester.drag(find.byKey(bubbleKey), const Offset(250, -120));
      await tester.pump(const Duration(milliseconds: 60));
      expect(bubble(tester).right, lessThan(390 - 24), reason: 'still moving');
      await tester.pumpAndSettle();
      expect(bubble(tester).right, greaterThan(390 - 24));
      final saved = ui.controller.loadSetting(DevLogPersistence.bubbleKey)!;
      expect(saved.startsWith('1.0,'), isTrue, reason: saved);
      // A new run reads it back.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(ui.app());
      expect(bubble(tester).right, greaterThan(390 - 24));
    });

    testWidgets('a short drag returns to the start edge', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      await tester.drag(find.byKey(bubbleKey), const Offset(40, -60));
      await tester.pumpAndSettle();
      expect(bubble(tester).left, lessThan(24));
      expect(
        ui.controller.loadSetting(DevLogPersistence.bubbleKey),
        startsWith('-1.0,'),
      );
    });

    testWidgets('a drag in Arabic follows the finger', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app(locale: const Locale('ar')));
      await tester.drag(find.byKey(bubbleKey), const Offset(-250, 0));
      await tester.pumpAndSettle();
      expect(bubble(tester).left, lessThan(24), reason: 'the end edge in RTL');
      expect(
        ui.controller.loadSetting(DevLogPersistence.bubbleKey),
        startsWith('1.0,'),
      );
    });

    testWidgets('reduced motion jumps to the edge', (tester) async {
      usePhone(tester, 390);
      await reduceMotion(tester);
      await tester.pumpWidget(ui.app());
      await tester.drag(find.byKey(bubbleKey), const Offset(250, 0));
      await tester.pump();
      expect(bubble(tester).right, greaterThan(390 - 24));
    });

    testWidgets('a bad saved place falls back to the start', (tester) async {
      usePhone(tester, 390);
      await ui.controller.saveSetting(DevLogPersistence.bubbleKey, 'nonsense');
      await tester.pumpWidget(ui.app());
      expect(bubble(tester).left, lessThan(24));
    });
  });

  group('badge and semantics', () {
    testWidgets('counts unseen problems, 99+ above 99', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      for (var i = 0; i < 3; i++) {
        ui.addEvent(DevEventKind.error, 'e$i');
      }
      await ui.settle(tester);
      expect(
        find.descendant(of: find.byKey(badgeKey), matching: find.text('3')),
        findsOneWidget,
      );
      for (var i = 0; i < 100; i++) {
        ui.addEvent(DevEventKind.error, 'f$i');
      }
      await ui.settle(tester);
      expect(
        find.descendant(of: find.byKey(badgeKey), matching: find.text('99+')),
        findsOneWidget,
      );
    });

    testWidgets('one node names the button and the count', (tester) async {
      usePhone(tester, 390);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(ui.app());
      expect(find.bySemanticsLabel('Open the developer log'), findsOneWidget);
      ui.addEvent(DevEventKind.error, 'boom');
      await ui.settle(tester);
      expect(
        find.bySemanticsLabel('Open the developer log. 1 unseen problem'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('the badge pops when the count rises, not when reduced', (
      tester,
    ) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      ui.addEvent(DevEventKind.error, 'one');
      await ui.settle(tester);
      ui.addEvent(DevEventKind.error, 'two');
      await tester.runAsync(ui.rig.pump);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final pop = find.ancestor(
        of: find.byKey(badgeKey),
        matching: find.byType(ScaleTransition),
      );
      expect(tester.widget<ScaleTransition>(pop).scale.value, greaterThan(1));
      await tester.pumpAndSettle();
      expect(tester.widget<ScaleTransition>(pop).scale.value, 1);
    });

    testWidgets('pressing scales the bubble down', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(bubbleKey)),
      );
      await tester.pump(const Duration(milliseconds: 120));
      final scale = tester.widget<AnimatedScale>(
        find.ancestor(
          of: find.byKey(bubbleKey),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scale.scale, lessThan(1));
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('Developer log'), findsOneWidget);
    });
  });

  group('opening', () {
    testWidgets('touches off the bubble reach the app', (tester) async {
      usePhone(tester, 390);
      var taps = 0;
      await tester.pumpWidget(
        ui.app(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => taps++,
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      expect(taps, 1);
    });

    testWidgets('a tap opens the log, hides the bubble, Back closes it', (
      tester,
    ) async {
      usePhone(tester, 390);
      ui.addEvent(DevEventKind.error, 'boom');
      await tester.pumpWidget(ui.app());
      await ui.settle(tester);
      expect(find.byKey(badgeKey), findsOneWidget);
      await tester.tap(find.byKey(bubbleKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final route = ModalRoute.of(tester.element(find.text('Developer log')))!;
      expect(route.animation!.value, allOf(greaterThan(0), lessThan(1)));
      await tester.pumpAndSettle();
      expect(route.animation!.value, 1);
      expect(find.byKey(bubbleKey), findsNothing, reason: 'hidden while open');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Developer log'), findsNothing);
      expect(find.byKey(bubbleKey), findsOneWidget);
      expect(find.byKey(badgeKey), findsNothing, reason: 'seen on opening');
    });

    testWidgets('the system back closes it', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      await tester.tap(find.byKey(bubbleKey));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Developer log'), findsNothing);
    });

    testWidgets('the iOS edge swipe closes it', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app());
      await tester.tap(find.byKey(bubbleKey));
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(2, 300), const Offset(320, 0));
      await tester.pumpAndSettle();
      expect(find.text('Developer log'), findsNothing);
      expect(find.byKey(bubbleKey), findsOneWidget);
    });

    testWidgets('reduced motion opens at once', (tester) async {
      usePhone(tester, 390);
      await reduceMotion(tester);
      await tester.pumpWidget(ui.app());
      await tester.tap(find.byKey(bubbleKey));
      await tester.pump();
      await tester.pump();
      final route = ModalRoute.of(tester.element(find.text('Developer log')))!;
      expect(route.animation!.value, 1);
    });
  });
}
