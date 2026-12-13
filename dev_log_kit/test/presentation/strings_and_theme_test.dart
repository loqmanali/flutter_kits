// The words (English, Arabic, the host's own) and the geometry a host may
// set.
import 'dart:io';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dev_log_kit/src/presentation/bubble/dev_log_bubble.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

void main() {
  const en = DevLogStrings.en;
  const ar = DevLogStrings.ar;

  test('English plurals', () {
    expect(en.count(1, 1), '1 entry · 1 problem');
    expect(en.count(0, 2), '0 entries · 2 problems');
    expect(en.unseenProblems(1), '1 unseen problem');
  });

  test('Arabic plurals: one, two, 3 to 10, more', () {
    expect(ar.count(1, 1), 'سجل واحد · مشكلة واحدة');
    expect(ar.count(2, 2), 'سجلان · مشكلتان');
    expect(ar.count(5, 10), '5 سجلات · 10 مشكلات');
    expect(ar.count(11, 0), '11 سجلًا · 0 مشكلة');
  });

  test('Arabic keeps technical terms in English, with no bidi controls', () {
    final source = File('lib/src/presentation/strings/dev_log_strings_ar.dart')
        .readAsStringSync();
    expect(
      RegExp(
        'ترويس|الطلب|طلبات|الرد(?!و)|المحتوى|الرابط|الرمز|الرموز|الخادم|بلوتوث',
      ).allMatches(source).map((m) => m[0]),
      isEmpty,
    );
    expect(
      RegExp('[\u200E\u200F\u202A-\u202E\u2066-\u2069]').hasMatch(source),
      isFalse,
    );
  });

  group('the host picks the words', () {
    late UiRig ui;
    setUp(() => ui = UiRig());
    tearDown(() => ui.dispose());

    testWidgets('by the ambient locale', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(ui.app(locale: const Locale('ar')));
      await openLog(tester);
      expect(find.text('Developer Log'), findsOneWidget);
      expect(find.text(ar.filterAll), findsOneWidget);
      expect(find.text('Developer log'), findsNothing);
    });

    testWidgets('unless the host passes its own', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(
        ui.app(locale: const Locale('ar'), strings: DevLogStrings.en),
      );
      await openLog(tester);
      expect(find.text('Developer log'), findsOneWidget);
    });

    testWidgets('a theme on the host sets the geometry', (tester) async {
      usePhone(tester, 390);
      ui.addCall();
      await tester.pumpWidget(
        ui.app(theme: const DevLogTheme(minTap: 64, bubbleSize: 80)),
      );
      expect(tester.getSize(find.byType(DevLogBubble)).width, 80);
      await ui.settle(tester);
      await openLog(tester);
      for (final b in find.byType(DevLogButton).evaluate()) {
        expect(
          tester.getSize(find.byWidget(b.widget)).height,
          greaterThanOrEqualTo(64),
        );
      }
    });

    testWidgets('or the one in ThemeData.extensions', (tester) async {
      usePhone(tester, 390);
      await tester.pumpWidget(
        ui.app(extensions: const [DevLogTheme(bubbleSize: 70)]),
      );
      expect(tester.getSize(find.byType(DevLogBubble)).width, 70);
    });
  });
}
