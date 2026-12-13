import '../../domain/call_phase.dart';
import '../../domain/dev_event_kind.dart';
import '../../domain/log_entry.dart';

/// What a row's status tile says, as a class of state. Never decided by
/// colour: every kind also has its own text or glyph.
enum DevLogToneKind {
  /// 2xx.
  ok,

  /// 3xx.
  redirect,

  /// 4xx.
  clientError,

  /// 5xx and uncaught errors.
  serverError,

  /// No answer: connection, timeout, a call that never reached the wire.
  failed,

  /// The caller gave up.
  cancelled,

  /// 1xx, a call still waiting, screen and session events.
  info,

  /// Bluetooth steps.
  bluetooth;

  /// The kind of [call].
  static DevLogToneKind ofCall(ApiCall call) {
    if (call.cancelled) {
      return cancelled;
    }
    final status = call.status;
    if (status == null) {
      return call.phase == CallPhase.failed ? failed : info;
    }
    return switch (status) {
      >= 500 => serverError,
      >= 400 => clientError,
      >= 300 => redirect,
      >= 200 => ok,
      _ => info,
    };
  }

  /// The kind of [event].
  static DevLogToneKind ofEvent(AppEvent event) => switch (event.kind) {
    DevEventKind.error => serverError,
    DevEventKind.failure => failed,
    DevEventKind.bluetooth => bluetooth,
    _ => info,
  };
}
