import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../models/resend_state.dart';
import '../services/resend_cooldown_service.dart';

/// Configuration for a resend cooldown flow.
///
/// Two flows that share the same [namespace] share counters and long-cooldown
/// state. Use distinct namespaces for distinct flows ("password_recovery",
/// "phone_change", "registration").
class ResendCooldownConfig {
  const ResendCooldownConfig({
    required this.namespace,
    this.initialCountdownSeconds = 60,
    this.shortCooldownSeconds = 60,
    this.longCooldownSeconds = 5 * 60,
    this.maxAttempts = 3,
  });

  final String namespace;
  final int initialCountdownSeconds;
  final int shortCooldownSeconds;
  final int longCooldownSeconds;
  final int maxAttempts;

  @override
  bool operator ==(Object other) =>
      other is ResendCooldownConfig &&
      other.namespace == namespace &&
      other.initialCountdownSeconds == initialCountdownSeconds &&
      other.shortCooldownSeconds == shortCooldownSeconds &&
      other.longCooldownSeconds == longCooldownSeconds &&
      other.maxAttempts == maxAttempts;

  @override
  int get hashCode => Object.hash(
        namespace,
        initialCountdownSeconds,
        shortCooldownSeconds,
        longCooldownSeconds,
        maxAttempts,
      );
}

/// Single-source-of-truth provider for the [ResendCooldownService]. Override
/// this in tests with a fake-prefs-backed service.
final resendCooldownServiceProvider = Provider<ResendCooldownService>(
  (ref) => ResendCooldownService(),
);

/// Notifier that drives the resend timer. Uses a wall-clock end-time per
/// phase so pause/resume and backgrounding don't drift, and a single 1-second
/// `Timer.periodic` to recompute the public state.
class ResendCooldownNotifier extends Notifier<ResendState> {
  ResendCooldownNotifier(this.config);

  final ResendCooldownConfig config;

  /// Read through `ref` rather than held as a field: a Notifier instance
  /// outlives its builds, so an injected service could go stale.
  ResendCooldownService get _service => ref.read(resendCooldownServiceProvider);

  @override
  ResendState build() {
    // The ticker outlives no rebuild: dispose is registered here, not in an
    // overridden dispose(), because a Notifier is reused across builds.
    ref.onDispose(() => _ticker?.cancel());
    _bootstrap();
    return IdleResendState(attemptsUsed: 0, maxAttempts: config.maxAttempts);
  }

  Timer? _ticker;
  DateTime? _phaseEndsAt;

  /// Restore persisted long-cooldown / attempts, then start the initial
  /// countdown if we're not already locked out.
  Future<void> _bootstrap() async {
    // Cooldown first: reading an expired one also clears the attempt count.
    final longEnd = await _service.readLongCooldownEnd(config.namespace);
    final attempts = await _service.readAttempts(config.namespace);

    if (longEnd != null) {
      _phaseEndsAt = longEnd;
      _emit(_buildLong(attempts));
      _start();
      return;
    }

    // A cooldown from a send that already happened outlives this screen.
    // Without this, leaving and coming back handed the user a brand-new
    // countdown.
    final cooldownEnd = await _service.readCooldownEnd(config.namespace);
    if (cooldownEnd != null) {
      _phaseEndsAt = cooldownEnd;
      _emit(_buildShort(attempts));
      _start();
      return;
    }

    _phaseEndsAt = DateTime.now().add(
      Duration(seconds: config.initialCountdownSeconds),
    );
    _emit(_buildTicking(attempts));
    _start();
  }

  void _start() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_phaseEndsAt == null) return;
    final current = state;
    final remaining = _remaining(_phaseSeconds(current));

    if (remaining > 0) {
      _emit(_rebuild(current, remaining));
      return;
    }

    // Phase complete.
    switch (current) {
      case TickingResendState():
      case ShortCooldownResendState():
        _phaseEndsAt = null;
        _ticker?.cancel();
        unawaited(_service.clearCooldown(config.namespace));
        _emit(
          IdleResendState(
            attemptsUsed: current.attemptsUsed,
            maxAttempts: config.maxAttempts,
          ),
        );
      case LongCooldownResendState():
        // Long cooldown elapsed → reset attempts and return to idle.
        _phaseEndsAt = null;
        _ticker?.cancel();
        unawaited(_service.reset(config.namespace));
        _emit(
          IdleResendState(attemptsUsed: 0, maxAttempts: config.maxAttempts),
        );
      case IdleResendState():
        _ticker?.cancel();
    }
  }

  ResendState _rebuild(ResendState current, int remaining) => switch (current) {
        TickingResendState() => TickingResendState(
            remainingSeconds: remaining,
            attemptsUsed: current.attemptsUsed,
            maxAttempts: config.maxAttempts,
          ),
        ShortCooldownResendState() => ShortCooldownResendState(
            remainingSeconds: remaining,
            attemptsUsed: current.attemptsUsed,
            maxAttempts: config.maxAttempts,
          ),
        LongCooldownResendState() => LongCooldownResendState(
            remainingSeconds: remaining,
            attemptsUsed: current.attemptsUsed,
            maxAttempts: config.maxAttempts,
          ),
        IdleResendState() => current,
      };

  TickingResendState _buildTicking(int attemptsUsed) => TickingResendState(
        remainingSeconds: _remaining(config.initialCountdownSeconds),
        attemptsUsed: attemptsUsed,
        maxAttempts: config.maxAttempts,
      );

  ShortCooldownResendState _buildShort(int attemptsUsed) =>
      ShortCooldownResendState(
        remainingSeconds: _remaining(config.shortCooldownSeconds),
        attemptsUsed: attemptsUsed,
        maxAttempts: config.maxAttempts,
      );

  LongCooldownResendState _buildLong(int attemptsUsed) =>
      LongCooldownResendState(
        remainingSeconds: _remaining(config.longCooldownSeconds),
        attemptsUsed: attemptsUsed,
        maxAttempts: config.maxAttempts,
      );

  int _phaseSeconds(ResendState phase) => switch (phase) {
        LongCooldownResendState() => config.longCooldownSeconds,
        ShortCooldownResendState() => config.shortCooldownSeconds,
        TickingResendState() ||
        IdleResendState() =>
          config.initialCountdownSeconds,
      };

  /// Seconds left in a phase that lasts [phaseSeconds], never more.
  ///
  /// An end-time further out than a whole phase was worked out under a clock
  /// that has since been set back; counting down from it would lock the button
  /// for far longer than the phase. The end is pulled in to one full phase
  /// from now instead.
  int _remaining(int phaseSeconds) {
    final endsAt = _phaseEndsAt;
    if (endsAt == null) return 0;
    final now = DateTime.now();
    final latest = now.add(Duration(seconds: phaseSeconds));
    final capped = endsAt.isAfter(latest) ? latest : endsAt;
    _phaseEndsAt = capped;
    // Rounded up: a countdown that has just started reads its full length,
    // not one second short because a few microseconds have passed.
    final millis = capped.difference(now).inMilliseconds;
    return ((millis + 999) ~/ 1000).clamp(0, phaseSeconds);
  }

  void _emit(ResendState next) {
    if (!ref.mounted) return;
    state = next;
  }

  /// Called by the screen when the user taps the resend button.
  /// Returns true if the resend was triggered, false if it was rate-limited.
  Future<bool> recordResend() async {
    if (state is! IdleResendState) return false;

    final newAttempts = state.attemptsUsed + 1;
    await _service.writeAttempts(config.namespace, newAttempts);

    if (newAttempts >= config.maxAttempts) {
      final endsAt = DateTime.now().add(
        Duration(seconds: config.longCooldownSeconds),
      );
      await _service.writeLongCooldownEnd(config.namespace, endsAt);
      _phaseEndsAt = endsAt;
      _emit(_buildLong(newAttempts));
    } else {
      final endsAt = DateTime.now().add(
        Duration(seconds: config.shortCooldownSeconds),
      );
      await _service.writeCooldownEnd(config.namespace, endsAt);
      _phaseEndsAt = endsAt;
      _emit(_buildShort(newAttempts));
    }
    _start();
    return true;
  }

  /// Reset everything. Use when the verification flow completes successfully.
  Future<void> resetAll() async {
    _ticker?.cancel();
    _phaseEndsAt = null;
    await _service.reset(config.namespace);
    _emit(IdleResendState(attemptsUsed: 0, maxAttempts: config.maxAttempts));
  }
}

/// Family provider keyed by [ResendCooldownConfig].
final resendCooldownProvider = NotifierProvider.family<ResendCooldownNotifier,
    ResendState, ResendCooldownConfig>(ResendCooldownNotifier.new);
