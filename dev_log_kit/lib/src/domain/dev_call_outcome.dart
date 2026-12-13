/// What the app made of an answer. The kit knows no failure types of the host:
/// the host describes its own result with these plain fields.
final class DevCallOutcome {
  /// The answer was decoded and is usable.
  const DevCallOutcome.ok()
    : ok = true,
      cancelled = false,
      type = null,
      code = null,
      status = null,
      message = null,
      detail = null;

  /// The answer was not usable. [type] names the kind of failure
  /// (`ApiFailure`, `ParseFailure`, ...), [code] its code. A [cancelled]
  /// outcome (a screen that went away) is not a problem.
  const DevCallOutcome.failed({
    required String this.type,
    required String this.code,
    this.status,
    this.message,
    this.detail,
    this.cancelled = false,
  }) : ok = false;

  /// The body was decoded into the app's model.
  final bool ok;

  /// The caller gave up; never counted as a problem.
  final bool cancelled;

  /// Name of the failure kind, null when [ok].
  final String? type;

  /// The failure's code (`OTP_INVALID`, `TIMEOUT`, ...), null when [ok].
  final String? code;

  /// HTTP status the app read the failure from, when it has one.
  final int? status;

  /// Short message of the failure.
  final String? message;

  /// Field errors, the underlying exception, the first stack frames.
  final String? detail;

  /// Roughly how many characters the outcome keeps in memory.
  int get weight => (message?.length ?? 0) + (detail?.length ?? 0);

  /// A copy with [message] and [detail] replaced (used after masking).
  DevCallOutcome withText({String? message, String? detail}) => ok
      ? this
      : DevCallOutcome.failed(
          type: type!,
          code: code!,
          status: status,
          message: message,
          detail: detail,
          cancelled: cancelled,
        );
}
