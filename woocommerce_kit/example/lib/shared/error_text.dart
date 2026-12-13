// spec: WOO-7, WOO-3
import 'package:woocommerce_kit/store.dart';

/// What to tell the user. `WooException` is sealed, so the compiler reports a
/// case that is missing here.
String errorText(Object error) => switch (error) {
  final WooException woo => switch (woo) {
    WooNetworkException(timedOut: true) => 'The store took too long to answer.',
    WooNetworkException() => 'Could not reach the store.',
    WooAuthException() => 'The store refused access: ${woo.message}',
    WooNotFoundException() => 'Not found: ${woo.message}',
    // `params` says what was wrong with each field.
    WooValidationException(:final params) when params.isNotEmpty =>
      '${woo.message} (${params.values.join(' ')})',
    WooValidationException() => woo.message,
    WooConflictException() =>
      'The cart changed. Check the new total and try again.',
    WooServerException() => 'The store has a problem. Try again later.',
    WooRequestException() => 'The request failed: ${woo.message}',
    WooUnreadableResponseException() =>
      'The answer was not understood. Is this a WooCommerce store?',
  },
  _ => 'Something went wrong.',
};
