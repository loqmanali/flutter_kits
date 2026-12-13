# woocommerce_kit

Pure-Dart WooCommerce client. No Flutter import; the only dependency is `dio`.

**Status: 0.1.0-dev.** Pre-release, the API may change. Two entry points:
`store.dart` for shopper apps (no keys) and `admin.dart` for the store owner or a
server (`wc/v3`, consumer key and secret).

Every typed operation was tried against a throwaway local store running
WooCommerce 10.6.1 on WordPress 7.1.4 (cash on delivery and bank transfer, no
online gateway, HTTPS faked by a test-only plugin). Other versions were not
tried; what is said below about "10.6.1" was seen there.

```yaml
dependencies:
  woocommerce_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: woocommerce_kit
      ref: <tag or commit> # not in v4.0.0
```

A console example is in [example/](example/main.dart):
`dart run example/main.dart https://your-store.example`.

## Use

```dart
import 'package:woocommerce_kit/store.dart';

final store = WooStoreClient(
  baseUrl: 'https://example.com/shop', // the site, subdirectory included
  cartTokens: MySecureTokenStore(),    // default: in memory
  headers: () async => {'X-My-Login': await session()}, // optional
);

final page = await store.products(const ProductQuery(perPage: 20));
var cart = await store.cart();
cart = await store.addCartItem(page.items.first.id);
final placed = await store.placeOrder(
  billingAddress: billing,
  shippingAddress: shipping,
  paymentMethod: cart.paymentMethods.first,
  expectedTotal: cart.totals?.totalPrice,
);
```

| Area | Calls |
|---|---|
| Catalog | `products`, `product`, `productBySlug`, `categories`, `category`, `tags`, `brands`, `brand`, `attributes`, `attribute`, `attributeTerms`, `reviews`, `collectionData` |
| Cart | `cart`, `addCartItem`, `updateCartItem`, `removeCartItem`, `applyCoupon`, `removeCoupon`, `updateCustomer`, `selectShippingRate` |
| Checkout | `checkout`, `placeOrder`, `payForOrder`, `order` |
| Anything else | `request(method, path, ...)` |

- **Money** is `Money(minorUnits, currency)`, never a `double`.
- **Text.** Names are decoded from HTML entities. Descriptions, summaries and
  review bodies are HTML and are left as sent.
- **Errors** are one sealed `WooException`: network (`timedOut`), auth, not
  found, validation (`params`), conflict (`cart`), server, other request,
  unreadable response. Their text holds no cart token, order key, password,
  payment data or app header.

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

```dart
import 'package:woocommerce_kit/admin.dart';

final admin = WooAdminClient(
  baseUrl: 'https://example.com/shop',
  consumerKey: key,       // from secure configuration, never from a shopper app
  consumerSecret: secret,
);

final orders = await admin.orders(const AdminOrderQuery(status: ['processing']));
await admin.updateOrder(orders.items.first.id,
    const AdminOrderDraft(status: 'completed'));
```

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
