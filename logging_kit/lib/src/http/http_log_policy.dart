import 'package:flutter/foundation.dart';

/// Controls when a request/response/error body is logged.
enum HttpLogBodies {
  /// Never log bodies, only the one-line summary.
  never,

  /// Only log the body of a request/response that produced an [HttpLogger.logError].
  onError,

  /// Always log bodies (still subject to [HttpLogPolicy.maxBodyChars] /
  /// [HttpLogPolicy.maxBodyLines] caps).
  always,
}

/// {@template http_log_policy}
/// Configuration for [HttpLogger]: whether it logs at all, how much of a
/// body it prints, and which map/query keys get redacted.
///
/// Decision: [bodies] defaults to [HttpLogBodies.always] rather than
/// `onError`, matching the previous PrettyDioLogger behaviour of logging
/// every request/response body in debug builds — the performance problem
/// being fixed here was the *unbounded* size of that output (7,000+
/// lines/sec, one 3,417-line response), not that bodies were logged at all.
/// [maxBodyChars] and [maxBodyLines] are what cap it now.
/// {@endtemplate}
@immutable
class HttpLogPolicy {
  /// {@macro http_log_policy}
  const HttpLogPolicy({
    this.enabled = kDebugMode,
    this.maxBodyLines = 40,
    this.maxBodyChars = 4000,
    this.bodies = HttpLogBodies.always,
    this.redactKeys = defaultRedactKeys,
  });

  /// Master on/off switch. Defaults to off in release builds.
  final bool enabled;

  /// Maximum number of lines of a (pretty-printed) body to print before
  /// appending a `… N more lines not printed` marker.
  final int maxBodyLines;

  /// Maximum number of characters of a String (or other non-collection) body
  /// that are printed. The cut is made after redaction. A body too large to
  /// redact (200,000 characters) is omitted instead.
  ///
  /// A body that is already a Map/List is not cut by characters; it is
  /// pretty-printed and capped by [maxBodyLines].
  final int maxBodyChars;

  /// When request/response bodies are logged at all.
  final HttpLogBodies bodies;

  /// Map/form/query keys (matched case-insensitively, at any nesting
  /// depth) whose value is replaced with `***` before logging.
  final Set<String> redactKeys;

  /// Exact-match key list. Deliberately simple: matched by exact key name
  /// only, not by substring or heuristic. This is why plain `code` (e.g. an
  /// HTTP status code carried as `statusCode`, not `code`) is unaffected —
  /// only a field literally named `code` (as in an OTP/verification code)
  /// is redacted.
  ///
  /// The match lowercases the key first, so camelCase fields must be listed
  /// lower-cased (`refreshToken` is `refreshtoken`). Email and phone are not
  /// redacted by default; add them to [redactKeys] if your app needs it.
  static const Set<String> defaultRedactKeys = {
    'password',
    'password_confirmation',
    'current_password',
    'new_password',
    'token',
    'access_token',
    'refresh_token',
    'fcm_token',
    'otp',
    'code',
    'card_number',
    'cvv',
    'cvc',
    'pin',
    'authorization',
    'cookie',
    'set-cookie',
    'confirm_password',
    'old_password',
    'accesstoken',
    'refreshtoken',
    'legacyaccesstoken',
    'actiontoken',
    'pushtoken',
    'pushfid',
    'voiptoken',
    'fcmtoken',
    'newpassword',
    'oldpassword',
    'currentpassword',
    'confirmpassword',
    'passwordconfirmation',
    'passwordhash',
    'cardnumber',
  };
}
