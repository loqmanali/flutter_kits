import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otp_kit/otp_kit.dart';

const _arabic = '١٢٣٤'; // Arabic-Indic 1234
const _persian = '۱۲۳۴'; // Persian 1234

void main() {
  const config = OTPConfig(enableHapticFeedback: false);

  test('sanitize turns them into ASCII', () {
    for (final input in [_arabic, _persian]) {
      expect(OTPValidator.sanitize(input, OTPInputType.numeric), '1234');
    }
  });

  test('extractOTPFromText reads them', () {
    for (final input in [_arabic, _persian]) {
      expect(OTPUtils.extractOTPFromText('code: $input.'), '1234');
    }
  });

  test('updateDigit keeps one as ASCII', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(otpControllerProvider(config), (_, _) {});

    container.read(otpControllerProvider(config).notifier).updateDigit(0, '۷');

    expect(container.read(otpControllerProvider(config)).digits.first, '7');
  });

  testWidgets('the field accepts them as typed input', (tester) async {
    String? completed;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: OTPTextField(
              config: config.copyWith(showCursor: false),
              onCompleted: (code) => completed = code,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), _arabic);
    await tester.pumpAndSettle();

    expect(completed, '1234');
  });
}
