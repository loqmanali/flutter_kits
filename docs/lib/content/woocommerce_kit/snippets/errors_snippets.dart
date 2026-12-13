// spec: WOO-7
/// Copyable snippets for the woocommerce_kit errors page.
library;

const String kErrorsCatchSnippet = r'''final cart = await store.cart();
try {
  await store.placeOrder(
    billingAddress: billing,
    shippingAddress: billing,
    paymentMethod: cart.paymentMethods.first,
    expectedTotal: cart.totals?.totalPrice,
  );
} on WooConflictException catch (error) {
  // The cart or the total changed. error.cart is the server's current cart.
  final current = error.cart;
} on WooNetworkException catch (error) {
  if (error.timedOut) {
    // Offer a retry.
  }
} on WooValidationException catch (error) {
  // error.params says what was wrong with each field.
  final problems = error.params;
} on WooException catch (error) {
  // Every other failure: error.statusCode, error.code, error.message.
}
''';

const String kErrorsSwitchSnippet =
    r'''String describe(WooException error) => switch (error) {
  WooNetworkException(:final timedOut) =>
    timedOut ? 'The store took too long' : 'No connection',
  WooAuthException() => 'Sign in again or check the keys',
  WooNotFoundException() => 'That item no longer exists',
  WooValidationException(:final params) => 'Check: ${params.keys.join(', ')}',
  WooConflictException() => 'The cart changed. Review it and retry',
  WooServerException() => 'The store failed. Try again later',
  WooRequestException() => 'The store refused the request',
  WooUnreadableResponseException() => 'The store sent an unexpected answer',
};
''';
