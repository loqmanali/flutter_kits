// spec: WOO-3
/// Every failure of the kit. No credential, cart token or order key is ever in
/// [message], [code] or [toString].
sealed class WooException implements Exception {
  const WooException(this.message, {this.statusCode, this.code});

  /// The server's message (entities decoded) or a description of the failure.
  final String message;

  /// The HTTP status, or null when there was no answer.
  final int? statusCode;

  /// The server's error code, such as `woocommerce_rest_cart_invalid_key`.
  final String? code;

  @override
  String toString() {
    final details = [?statusCode, ?code].join(', ');
    return '$runtimeType($details): $message';
  }
}

/// No answer: offline, DNS, TLS, or a timeout.
final class WooNetworkException extends WooException {
  const WooNetworkException(super.message, {this.timedOut = false});

  final bool timedOut;
}

/// 401 or 403.
final class WooAuthException extends WooException {
  const WooAuthException(super.message, {super.statusCode, super.code});
}

/// 404.
final class WooNotFoundException extends WooException {
  const WooNotFoundException(super.message, {super.statusCode, super.code});
}

/// 400.
final class WooValidationException extends WooException {
  const WooValidationException(
    super.message, {
    super.statusCode,
    super.code,
    this.params = const {},
  });

  /// `data.params`: what was wrong with each parameter.
  final Map<String, Object?> params;
}

/// 409: the cart changed under you, or the confirmed total no longer matches
/// (then [statusCode] is null when the kit itself noticed it).
final class WooConflictException extends WooException {
  const WooConflictException(
    super.message, {
    super.statusCode,
    super.code,
    this.data = const {},
  });

  /// The error's `data`, which carries the current cart.
  final Map<String, Object?> data;
}

/// 5xx.
final class WooServerException extends WooException {
  const WooServerException(super.message, {super.statusCode, super.code});
}

/// Any other non-success status, such as 405 or 429.
final class WooRequestException extends WooException {
  const WooRequestException(super.message, {super.statusCode, super.code});
}

/// The answer was not the JSON that was expected.
final class WooUnreadableResponseException extends WooException {
  const WooUnreadableResponseException(super.message, {super.statusCode});
}
