# woocommerce_kit

Pure-Dart WooCommerce client. No Flutter import; the only dependency is `dio`.

**Status: 0.1.0-dev.** Pre-release, the API may change. Two entry points:
`store.dart` for shopper apps (no keys) and `admin.dart` for the store owner or a
server (`wc/v3`, consumer key and secret).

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
of them opens its own cart.

## Payments

`placeOrder` sends `paymentData` to the gateway as it is; each gateway plugin
defines its own keys. When `paymentResult.redirectUrl` is not empty, open it.

## Known limits

- A store that sells fractional quantities is not supported: quantities are
  integers.
- `fees`, `crossSells`, `errors` and `itemData` are raw maps.
- Products do not type `categories`, `tags`, `brands`, `grouped_products`,
  `price_html`, stock availability text, weight or dimensions.
- Stock status counts of collection data and the checkout `PUT` are not typed.
- No retry on rate limiting (429).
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
  http, so it may still answer 401). The OAuth and query-string key methods are
  not supported.
- **Prices** are the store's decimal strings, never a `double`.
- **Updates** send only what the draft sets. Clear a value with `''`, `[]` or `0`.
- **Delete** moves products, orders and coupons to the trash unless
  `force: true`; everything else is removed for good, as are batch deletions.
- **Batches** (up to 100 objects) succeed even when items fail: check `errors`.
- **Dates** on models are the strings sent; each has a `_gmt` twin.
- Every resource model has `raw`, the whole object. Not typed: order actions, refund
  preview, product duplication, customer downloads; use `request`.

## Develop

```bash
dart pub get && dart analyze && dart test
```
