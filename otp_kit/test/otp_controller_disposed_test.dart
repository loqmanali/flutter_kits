import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:otp_kit/otp_kit.dart';

/// A host awaits its verify call, then writes back to the controller. A
/// successful verify can take the field, and this autoDispose controller with
/// it, off screen first. Those late writes must be no-ops, not a throw.
void main() {
  test('late writes after dispose do not throw', () {
    const config = OTPConfig(enableHapticFeedback: false);
    final container = ProviderContainer();
    final otp = container.read(otpControllerProvider(config).notifier);

    container.dispose();

    expect(() => otp.setProcessing(false), returnsNormally);
    expect(() => otp.setError('Invalid OTP'), returnsNormally);
    expect(otp.clear, returnsNormally);
    expect(() => otp.setValue('1234'), returnsNormally);
  });
}
