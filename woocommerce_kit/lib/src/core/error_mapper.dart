// spec: WOO-3
import 'package:woocommerce_kit/src/core/errors.dart';
import 'package:woocommerce_kit/src/core/html_entities.dart';
import 'package:woocommerce_kit/src/core/redactor.dart';

/// Turns a non-success answer into its [WooException]. [body] is the decoded
/// JSON, or null when the body was not JSON.
WooException mapError(int status, Object? body, Redactor redactor) {
  final json = body is Map<String, Object?> ? body : const <String, Object?>{};
  final data = switch (json['data']) {
    final Map<String, Object?> map => map,
    _ => const <String, Object?>{},
  };
  final code = switch (json['code']) {
    final String value => redactor.clean(value),
    _ => null,
  };
  final message = switch (json['message']) {
    final String value => redactor.clean(unescapeHtml(value)),
    _ => 'HTTP $status',
  };
  return switch (status) {
    400 => WooValidationException(
      message,
      statusCode: status,
      code: code,
      params: switch (data['params']) {
        final Map<String, Object?> params => {
          for (final MapEntry(:key, :value) in params.entries)
            key: value is String ? redactor.clean(value) : value,
        },
        _ => const {},
      },
    ),
    401 || 403 => WooAuthException(message, statusCode: status, code: code),
    404 => WooNotFoundException(message, statusCode: status, code: code),
    409 => WooConflictException(
      message,
      statusCode: status,
      code: code,
      data: data,
    ),
    >= 500 => WooServerException(message, statusCode: status, code: code),
    _ => WooRequestException(message, statusCode: status, code: code),
  };
}
