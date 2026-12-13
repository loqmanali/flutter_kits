import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:otp_kit/otp_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mounts the notifier and lets its async restore finish.
Future<ProviderContainer> _mount(ResendCooldownConfig config) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.listen(resendCooldownProvider(config), (_, _) {});
  await pumpEventQueue();
  return container;
}

int _millisFromNow(Duration offset) =>
    DateTime.now().add(offset).millisecondsSinceEpoch;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an expired long cooldown also clears the attempt count', () async {
    const config = ResendCooldownConfig(namespace: 'expired');
    SharedPreferences.setMockInitialValues({
      'otp.expired.attempts': 3,
      'otp.expired.longCooldownEndsAt': _millisFromNow(
        const Duration(minutes: -1),
      ),
    });

    final container = await _mount(config);

    expect(container.read(resendCooldownProvider(config)).attemptsUsed, 0);
  });

  test('the short cooldown survives leaving the screen', () async {
    const config = ResendCooldownConfig(
      namespace: 'short',
      initialCountdownSeconds: 0,
    );
    SharedPreferences.setMockInitialValues({});
    final first = await _mount(config);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(
      await first.read(resendCooldownProvider(config).notifier).recordResend(),
      isTrue,
    );
    first.dispose();

    final second = await _mount(config);

    expect(
      second.read(resendCooldownProvider(config)),
      isA<ShortCooldownResendState>(),
    );
  });

  test('a restored cooldown never shows more than its phase lasts', () async {
    const config = ResendCooldownConfig(namespace: 'clock');
    // As left behind by a device clock that was since set back an hour.
    SharedPreferences.setMockInitialValues({
      'otp.clock.longCooldownEndsAt': _millisFromNow(const Duration(hours: 1)),
    });

    final container = await _mount(config);

    final state = container.read(resendCooldownProvider(config));
    expect(
      (state as LongCooldownResendState).remainingSeconds,
      config.longCooldownSeconds,
    );
  });

  test('a countdown that just started reads its full length', () async {
    const config = ResendCooldownConfig(namespace: 'round');
    SharedPreferences.setMockInitialValues({});

    final container = await _mount(config);

    final state = container.read(resendCooldownProvider(config));
    expect((state as TickingResendState).remainingSeconds, 60);
  });
}
