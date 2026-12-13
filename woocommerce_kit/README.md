# woocommerce_kit

Pure-Dart WooCommerce client. No Flutter import; the only dependency is `dio`.

**Status: 0.1.0-dev.** Pre-release, the API may change. Two entry points:
`store.dart` for shopper apps (no keys) and `admin.dart` for the store owner or a
server (`wc/v3`, consumer key and secret).

Every typed operation was tried against a throwaway local store running
WooCommerce 10.6.1 on WordPress 7.1.4 (cash on delivery and bank transfer, no
online gateway, HTTPS faked by a test-only plugin). Other versions were not
tried; what is said below about "10.6.1" was seen there.

## Getting started

### 1. Add the dependency

```yaml
dependencies:
  woocommerce_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: woocommerce_kit
      ref: v4.0.0
```

`v4.0.0` has the library; the Flutter app in [example/](example/lib/main.dart)
was added after it, so run that from `main`.

### 2. Prepare the store

- **Permalinks:** WordPress → Settings → Permalinks, anything but "Plain".
  `https://your-store.example/wp-json/` must answer with JSON.
- **HTTPS.** The admin client refuses plain `http`, and a cart token or order
  key sent over it can be read on the way.
- **Payment gateway:** it must support the Store API (the block checkout). Cash
  on delivery and bank transfer do; check an online gateway's plugin.
- **CORS, web apps only:** the store, or a proxy in front of it, must allow your
  origin and the `Cart-Token`, `Content-Type` and `Authorization` request
  headers, and expose `Cart-Token`, `X-WP-Total` and `X-WP-TotalPages`.

### 3. Shopper flow (no keys)

```dart
import 'package:woocommerce_kit/store.dart';

final store = WooStoreClient(
  baseUrl: 'https://example.com/shop', // the site, subdirectory included
  cartTokens: MySecureTokenStore(), // default: in memory
);
```

`MySecureTokenStore` is yours. It keeps the cart across app starts:

```dart
class MySecureTokenStore implements CartTokenStore {
  @override
  Future<String?> read() async => null; // read from secure storage

  @override
  Future<void> write(String? token) async {
    // save to secure storage; null means delete it
  }
}
```

Browse, fill the cart, order:

```dart
final page = await store.products(const ProductQuery(page: 1, perPage: 20));

var cart = await store.cart(); // await this first: it brings the token
cart = await store.addCartItem(page.items.first.id, quantity: 1);
cart = await store.updateCartItem(cart.items.first.key, quantity: 2);
cart = await store.applyCoupon('welcome'); // a coupon of your store

const address = WooAddress(
  firstName: 'Test',
  lastName: 'Shopper',
  address1: '1 Example Street',
  city: 'Sample City',
  state: 'CA',
  postcode: '90000',
  country: 'US',
  email: 'shopper@example.com',
  phone: '000-0000',
);
final placed = await store.placeOrder(
  billingAddress: address,
  shippingAddress: address,
  paymentMethod: 'cod', // one of cart.paymentMethods
  expectedTotal: cart.totals?.totalPrice,
);
```

`store.removeCartItem(key)` and `store.removeCoupon(code)` undo. Keep
`placed.orderKey` secret; `store.order(placed.orderId, key: placed.orderKey,
billingEmail: 'shopper@example.com')` reads a guest order later.

### 4. Get admin keys

In wp-admin: **WooCommerce → Settings → Advanced → REST API → Add key**. Choose
the user and Read/Write (or Read), and copy both values: the secret is shown
once.

The keys can read and change the whole store. Keep them on your server, or in
secure storage on the store owner's own device, typed in by the owner. Never put
them in a shopper app, in the source, in `--dart-define` or in a log. Revoke a
leaked key on the same page.

### 5. Admin flow

```dart
import 'package:woocommerce_kit/admin.dart';

final admin = WooAdminClient(
  baseUrl: 'https://example.com/shop',
  consumerKey: key,
  consumerSecret: secret,
);

final orders = await admin.orders(const AdminOrderQuery(status: ['processing']));
if (orders.items.isNotEmpty) {
  await admin.updateOrder(
    orders.items.first.id,
    const AdminOrderDraft(status: 'completed'),
  );
}
final products = await admin.products(const AdminProductQuery(perPage: 20));
```

### 6. Handle errors

Every failed call throws a `WooException`. It is sealed, so a `switch` over it
is checked for missing cases:

```dart
String messageFor(WooException error) => switch (error) {
  WooNetworkException(:final timedOut) => timedOut ? 'Timed out' : 'Offline',
  WooAuthException() => 'Not allowed',
  WooNotFoundException() => 'Not found',
  WooValidationException(:final params) => '${error.message} $params',
  WooConflictException() => 'The cart changed, check the total',
  WooServerException() => 'The store has a problem',
  WooRequestException(:final statusCode) => 'Failed ($statusCode)',
  WooUnreadableResponseException() => 'Not a WooCommerce answer',
};
```

After a `WooConflictException`, `error.cart` (import `store.dart`) is the new
cart to show, or null when the error carried none. A client given a bad
`baseUrl` throws `ArgumentError` or `FormatException` instead.

### 7. Run the example

A small Flutter app: a shop, and an owner screen that asks for keys at run time.
No platform folders are committed, so create the one you need:

```bash
cd woocommerce_kit/example
flutter create --platforms=web .   # or android, ios, macos
flutter pub get
flutter run -d chrome --dart-define=WOO_BASE_URL=https://your-store.example
```

- Delete `test/widget_test.dart` if `flutter create` adds it: it tests the
  template app.
- On the web the store needs the CORS settings above; without them every call
  is a `WooNetworkException`. A mobile or desktop run needs none.
- macOS also needs `com.apple.security.network.client` set to true in
  `macos/Runner/DebugProfile.entitlements` and `Release.entitlements`; an
  Android release build needs the `INTERNET` permission in
  `android/app/src/main/AndroidManifest.xml`.
- `flutter test` uses a fake HTTP adapter and needs no store.

## Store API calls

| Area | Calls |
|---|---|
| Catalog | `products`, `product`, `productBySlug`, `categories`, `category`, `tags`, `brands`, `brand`, `attributes`, `attribute`, `attributeTerms`, `reviews`, `collectionData` |
| Cart | `cart`, `addCartItem`, `updateCartItem`, `removeCartItem`, `applyCoupon`, `removeCoupon`, `updateCustomer`, `selectShippingRate` |
| Checkout | `checkout`, `placeOrder`, `payForOrder`, `order` |
| Anything else | `request(method, path, ...)` |

- **Money** is `Money(minorUnits, currency)`, never a `double`.
- **Text.** Names are decoded from HTML entities. Descriptions, summaries and
  review bodies are HTML and are left as sent.
- **Errors** are one sealed `WooException`. Their text holds no cart token, order
  key, password, payment data or app header.
- **Your own headers:** `headers: () async => {'X-My-Login': await session()}`
  on the client.

## Variable products

`Product.attributes` (with their terms) and `Product.variations` describe the
choice; `prices.priceRange` the span of prices. Fetch the matched variation with
`product(id)` for its price and stock, then `addCartItem(id)`. A variation value
of null means "any", so send the chosen term too:

```dart
await store.addCartItem(variation.id, variation: {'pa_color': 'blue'});
```

The key is the attribute's `taxonomy`, or its `name` when it has none.

## The cart

The kit keeps the `Cart-Token` response header and sends it back, so no cookie
and no nonce is needed. Implement `CartTokenStore` with secure storage to keep
the cart across app starts, and `write(null)` on sign-out.

While there is no token yet, await one cart call before starting others, or each
of them opens its own cart. A store refuses a write without a valid token (the
first call, or after the token expired) and hands out a new one; the kit then
sends that call once more. An expired token's cart is gone.

## Payments

`placeOrder` sends `paymentData` to the gateway as it is; each gateway plugin
defines its own keys. When `paymentResult.redirectUrl` is not empty, open it.

10.6.1 ignores `expected_total`, so with `expectedTotal` the kit first sends the
addresses to the cart and compares its total, and throws a
`WooConflictException` without ordering when they differ. A change between those
two requests is only caught by a store that checks the field itself.

## Known limits

- A store that sells fractional quantities is not supported: quantities are
  integers.
- `fees`, `crossSells`, `errors` and `itemData` are raw maps.
- Products do not type `categories`, `tags`, `brands`, `grouped_products`,
  `price_html`, stock availability text, weight or dimensions.
- Stock status counts of collection data and the checkout `PUT` are not typed.
- No retry on rate limiting (429).
- 10.6.1 ignores `ProductQuery.related`, and sends no `summary`,
  `global_unique_id` or `is_password_protected`: those read as empty or false.
- The Store API sends addresses and the customer note entity-encoded with curly
  quotes. The kit decodes the entities; the quotes stay curly.
- On the web the store must expose `Cart-Token` and the `X-WP-*` headers to your
  origin.

## Admin (`wc/v3`)

Setup and a first call are in steps 4 and 5 above.

| Resource | Calls |
|---|---|
| Products | `products`, `product`, `createProduct`, `updateProduct`, `deleteProduct`, `batchProducts` |
| Variations | `variations`, `variation`, `createVariation`, `updateVariation`, `deleteVariation`, `batchVariations` |
| Orders | `orders`, `order`, `createOrder`, `updateOrder`, `deleteOrder`, `batchOrders` |
| Order notes | `orderNotes`, `orderNote`, `createOrderNote`, `deleteOrderNote` |
| Refunds | `refunds`, `refund`, `createRefund`, `deleteRefund` |
| Customers | `customers`, `customer`, `createCustomer`, `updateCustomer`, `deleteCustomer`, `batchCustomers` |
| Coupons | `coupons`, `coupon`, `createCoupon`, `updateCoupon`, `deleteCoupon`, `batchCoupons` |

- **Keys** go as HTTP Basic. A plain `http` base URL is refused unless
  `allowInsecure: true` (local development; WooCommerce documents OAuth 1.0a over
  http, and 10.6.1 answered 401 to Basic over plain http). The OAuth and
  query-string key methods are not supported.
- **Prices** are the store's decimal strings, never a `double`. The exception is
  a line item's `price`, which the store sends as a number (the unit price after
  discounts, not padded to two decimals).
- **Updates** send only what the draft sets. Clear a value with `''`, `[]` or `0`.
  On 10.6.1 `categories: []` leaves the default category, and brands are cleared
  with `[AdminTermRef(id: 0)]`, not `[]`.
- **Order lines.** `couponLines` replaces the coupons. The other lists only add
  and change: remove a line item with `quantity: 0`, a fee or shipping line with
  `AdminFeeLine.remove(id)` or `AdminShippingLine.remove(id)`.
- **Paid orders.** `setPaid` gives `processing`, or `completed` for cash on
  delivery.
- **Delete** moves products, orders and coupons to the trash unless
  `force: true`; everything else is removed for good, as are batch deletions.
- **Batches** (up to 100 objects) succeed even when items fail: check `errors`.
- **Errors by status.** 10.6.1 answers 404 to reading a missing product but 400
  to updating one, and 500 to a refund larger than what is left.
- **Dates** on models are the strings sent; each has a `_gmt` twin.
- Every resource model has `raw`, the whole object. Not typed: order actions, refund
  preview, product duplication, customer downloads; use `request`.

## Develop

```bash
dart pub get && dart analyze && dart test
```
