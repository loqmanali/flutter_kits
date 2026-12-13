// spec: WOO-7
/// Copyable snippets for the woocommerce_kit shopper (Store API) page.
library;

const String kShopperClientSnippet = r'''final store = WooStoreClient(
  baseUrl: 'https://example.com/shop', // the site, subdirectory included
  cartTokens: SecureCartTokens(storage), // default: in memory
  headers: () async => {'X-My-Login': await session()}, // optional
);
''';

const String kCartTokenStoreSnippet =
    r'''/// Keeps the Cart-Token across app starts. Back it with secure storage.
class SecureCartTokens implements CartTokenStore {
  SecureCartTokens(this.storage);

  final SecretStorage storage; // any secure key-value store

  @override
  Future<String?> read() => storage.read('woo_cart_token');

  /// Null forgets the cart, for example on sign-out.
  @override
  Future<void> write(String? token) => token == null
      ? storage.delete('woo_cart_token')
      : storage.write('woo_cart_token', token);
}
''';

const String kShopperCatalogSnippet =
    r'''final page = await store.products(const ProductQuery(perPage: 20));
final first = page.items.first;

final product = await store.product(first.id);
final bySlug = await store.productBySlug('blue-tee');
final categories = await store.categories();
''';

const String kShopperCartSnippet = r'''var cart = await store.cart();
cart = await store.addCartItem(first.id, quantity: 2);
cart = await store.updateCartItem(cart.items.first.key, quantity: 3);
cart = await store.removeCartItem(cart.items.first.key);
cart = await store.applyCoupon('SUMMER');
cart = await store.removeCoupon('SUMMER');
''';

const String kShopperVariationSnippet =
    r'''// Fetch the matched variation for its price and stock, then send the
// chosen terms: a null value on the variation means "any".
final chosen = product.variations.first;
await store.addCartItem(chosen.id, variation: {'pa_color': 'blue'});
''';

const String kShopperCheckoutSnippet = r'''const billing = WooAddress(
  firstName: 'Ada',
  lastName: 'Lovelace',
  address1: '1 Example Street',
  city: 'Example City',
  postcode: '10001',
  country: 'US',
  email: 'ada@example.com',
);

final cart = await store.cart();
final placed = await store.placeOrder(
  billingAddress: billing,
  shippingAddress: billing,
  paymentMethod: cart.paymentMethods.first,
  paymentData: {'token': gatewayToken}, // whatever the gateway expects
  expectedTotal: cart.totals?.totalPrice, // refused if the total changed
);

final redirect = placed.paymentResult?.redirectUrl;
if (redirect != null && redirect.isNotEmpty) {
  // Open the redirect URL in a browser or web view.
}
''';

const String kShopperOrderSnippet =
    r'''final order = await store.order(placed.orderId, key: placed.orderKey);

// Pay for an existing order later, for example after a failed payment.
final paid = await store.payForOrder(
  placed.orderId,
  key: placed.orderKey,
  billingAddress: billing,
  shippingAddress: billing,
  paymentMethod: cart.paymentMethods.first,
  paymentData: {'token': gatewayToken},
);
''';

const String kShopperRequestSnippet =
    r'''// Any path under the Store API namespace the kit does not type.
final response = await store.request(
  'GET',
  'products',
  query: {'per_page': 1},
);
final json = response.data; // decoded JSON; response.header('x-wp-total')
''';
