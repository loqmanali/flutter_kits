import 'dart:convert';

/// What a tester may read of a JWT: when it expires, when it was issued,
/// who issued it and what kind it is. Never the subject, e-mail, phone or
/// any other claim.
abstract final class JwtClaims {
  static final _shape = RegExp(
    r'^[A-Za-z0-9_-]{4,}\.[A-Za-z0-9_-]{4,}\.[A-Za-z0-9_-]*$',
  );
  static final _plainClaim = RegExp(r'^[A-Za-z0-9_.:@/+ -]{1,48}$');

  /// Seconds since the epoch of the year 5000: beyond that a number is not a
  /// timestamp.
  static const _maxSeconds = 95617584000;

  /// The shown claims of [token] (`iss=app typ=JWT iat=... exp=...`), or null
  /// when [token] is not a JWT with a JSON payload.
  static String? describe(String token) {
    if (!_shape.hasMatch(token)) {
      return null;
    }
    final Object? payload;
    try {
      final part = base64Url.normalize(token.split('.')[1]);
      payload = jsonDecode(utf8.decode(base64Url.decode(part)));
    } on FormatException {
      return null;
    }
    if (payload is! Map) {
      return null;
    }
    final parts = <String>[];
    for (final claim in const ['iss', 'typ']) {
      final value = payload[claim];
      if (value is String && _plainClaim.hasMatch(value)) {
        parts.add('$claim=$value');
      }
    }
    for (final claim in const ['iat', 'exp']) {
      final value = payload[claim];
      if (value is num && value >= 0 && value < _maxSeconds) {
        final at = DateTime.fromMillisecondsSinceEpoch(
          (value * 1000).round(),
          isUtc: true,
        );
        parts.add('$claim=${at.toIso8601String()}');
      }
    }
    return parts.isEmpty ? '${token.length} chars' : parts.join(' ');
  }
}
