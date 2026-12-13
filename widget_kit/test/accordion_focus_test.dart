import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_kit/widget_kit.dart';

void main() {
  testWidgets('the keyboard reaches a panel only while it is open', (
    tester,
  ) async {
    var pressed = 0;

    // Tab around the screen; press Enter if focus ever lands on the button.
    Future<void> tabAndEnter() async {
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        if (Focus.of(tester.element(find.text('act'))).hasPrimaryFocus) {
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          return;
        }
      }
    }

    for (final mode in AccordionBorderMode.values) {
      pressed = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Accordion(
              key: ValueKey(mode),
              borderMode: mode,
              items: [
                AccordionItemData(
                  header: const Text('head'),
                  content: TextButton(
                    onPressed: () => pressed++,
                    child: const Text('act'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tabAndEnter();
      expect(pressed, 0, reason: '$mode, closed');

      await tester.tap(find.text('head'));
      await tester.pumpAndSettle();
      await tabAndEnter();
      expect(pressed, 1, reason: '$mode, open');

      await tester.tap(find.text('head'));
      await tester.pumpAndSettle();
      await tabAndEnter();
      expect(pressed, 1, reason: '$mode, closed again');
    }
  });
}
