// The "clear the log?" card, measured: white ground, a red band that holds
// white at 4.5:1, two equal buttons across it.
import 'package:dev_log_kit/src/presentation/sheets/dev_log_confirm_dialog.dart';
import 'package:dev_log_kit/src/presentation/theme/dev_log_contrast.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

void main() {
  const white = Color(0xFFFFFFFF);

  for (final brightness in Brightness.values) {
    testWidgets('confirm dialog, ${brightness.name}', (tester) async {
      final ui = UiRig();
      addTearDown(ui.dispose);
      usePhone(tester, 360);
      final seeded = ColorScheme.fromSeed(
        seedColor: const Color(0xFF002F87),
        brightness: brightness,
      );
      final scheme = brightness == Brightness.light
          ? seeded.copyWith(surface: white, error: const Color(0xFFDC2626))
          : seeded;
      await tester.pumpWidget(ui.app(scheme: scheme));
      ui.addCall();
      await ui.settle(tester);
      await openLog(tester);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      Finder inside(Finder f) =>
          find.descendant(of: find.byType(DevLogConfirmDialog), matching: f);
      final card = tester.widget<Dialog>(inside(find.byType(Dialog)));
      expect(card.backgroundColor, scheme.surface);
      expect(card.surfaceTintColor, Colors.transparent);

      final band = tester.widget<ColoredBox>(
        find
            .ancestor(
              of: find.text('Clear the log?'),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(
        DevLogContrast.ratio(white, band.color),
        greaterThanOrEqualTo(4.5),
      );
      if (brightness == Brightness.light) {
        expect(band.color, scheme.error);
        expect(DevLogContrast.ratio(white, band.color), closeTo(4.83, 0.01));
      }

      final buttons = inside(find.byType(DevLogButton));
      final cancel = tester.getRect(buttons.first);
      final clear = tester.getRect(buttons.last);
      final cardRect = tester.getRect(
        inside(find.byType(SingleChildScrollView)),
      );
      expect(cancel.size, clear.size);
      expect(cancel.height, 48);
      expect(cancel.left - cardRect.left, 16);
      expect(cardRect.right - clear.right, 16);
      expect(
        tester
            .widget<Material>(
              find
                  .descendant(of: buttons.last, matching: find.byType(Material))
                  .first,
            )
            .color,
        band.color,
      );
    });
  }
}
