import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_kit/widget_kit.dart';

Future<Color?> _disabledFill(
  WidgetTester tester,
  AppButtonVariant style, {
  Color? backgroundColor,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppButton(
          key: ValueKey('$style$backgroundColor'),
          label: 'Go',
          style: style,
          backgroundColor: backgroundColor,
          isDisabled: true,
          onPressed: () {},
        ),
      ),
    ),
  );
  final button = tester.widget<ButtonStyleButton>(
    find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  return button.style!.backgroundColor!.resolve({WidgetState.disabled});
}

void main() {
  testWidgets('a disabled button with no fill stays unfilled', (tester) async {
    for (final style in [AppButtonVariant.text, AppButtonVariant.outlined]) {
      final fill = await _disabledFill(tester, style);
      expect(fill!.a, 0, reason: '$style painted $fill');
    }
  });

  testWidgets('a disabled button with a fill still greys it', (tester) async {
    final fill = await _disabledFill(tester, AppButtonVariant.filled);
    expect(fill!.a, closeTo(0.12, 0.01));
  });
}
