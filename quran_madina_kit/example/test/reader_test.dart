import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_madina_kit_example/main.dart';
import 'package:quran_madina_kit_example/features/reader/reader_state.dart';
import 'package:quran_madina_kit/quran_madina_kit.dart';

void main() {
  testWidgets(
    'reader navigation respects first and last pages with reduced motion',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MadinaExampleApp(),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pumpAndSettle();
      expect(find.text('سورة البقرة'), findsWidgets);
      await tester.tap(find.text('التالية'));
      await tester.pumpAndSettle();
      expect(container.read(readerProvider).page, 4);
      await tester.drag(
        find.byType(MadinaPageTurnView),
        const Offset(220, -60),
      );
      await tester.pumpAndSettle();
      expect(container.read(readerProvider).page, 5);
      await tester.drag(
        find.byType(MadinaPageTurnView),
        const Offset(-220, 60),
      );
      await tester.pumpAndSettle();
      expect(container.read(readerProvider).page, 4);
      await tester.drag(find.byType(MadinaPageTurnView), const Offset(30, -20));
      await tester.pumpAndSettle();
      expect(container.read(readerProvider).page, 4);

      container.read(readerProvider.notifier).page(1);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(
              find.ancestor(
                of: find.text('السابقة'),
                matching: find.byType(TextButton),
              ),
            )
            .onPressed,
        isNull,
      );
      container.read(readerProvider.notifier).page(604);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.ancestor(
                of: find.text('التالية'),
                matching: find.byType(FilledButton),
              ),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Arabic page jump validates bounds and changes the actual reader',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MadinaExampleApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('خيارات القراءة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '٦٠٥');
      await tester.tap(find.text('انتقال'));
      await tester.pumpAndSettle();
      expect(find.text('أدخل رقمًا من ١ إلى ٦٠٤'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '١٠٦');
      await tester.tap(find.text('انتقال'));
      await tester.pumpAndSettle();
      expect(container.read(readerProvider).page, 106);
      expect(find.byType(MadinaPageTurnView), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
