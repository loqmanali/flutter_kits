// spec: WOO-10, WOO-11, WOO-13
import 'package:test/test.dart';
import 'package:woocommerce_kit/store.dart';

import 'support/fake_store.dart';
import 'support/fixtures.dart';

const _address = WooAddress(firstName: 'Test', country: 'US');
const _addressJson = {'first_name': 'Test', 'country': 'US'};

/// One row per typed operation: what it sends.
typedef _Case = (
  String name,
  Object? answer,
  Future<Object?> Function(WooStoreClient store) call,
  String method,
  String path,
  Object? body,
);

final _cases = <_Case>[
  ('products', [product], (s) => s.products(), 'GET', 'products', null),
  ('product', product, (s) => s.product(34), 'GET', 'products/34', null),
  (
    'productBySlug',
    product,
    (s) => s.productBySlug('a b/c'),
    'GET',
    'products/a%20b%2Fc',
    null,
  ),
  (
    'categories',
    [category],
    (s) => s.categories(),
    'GET',
    'products/categories',
    null,
  ),
  (
    'category',
    category,
    (s) => s.category(16),
    'GET',
    'products/categories/16',
    null,
  ),
  ('tags', [category], (s) => s.tags(), 'GET', 'products/tags', null),
  ('brands', [category], (s) => s.brands(), 'GET', 'products/brands', null),
  (
    'brand',
    category,
    (s) => s.brand('adidas'),
    'GET',
    'products/brands/adidas',
    null,
  ),
  (
    'attributes',
    [attribute],
    (s) => s.attributes(),
    'GET',
    'products/attributes',
    null,
  ),
  (
    'attribute',
    attribute,
    (s) => s.attribute(1),
    'GET',
    'products/attributes/1',
    null,
  ),
  (
    'attributeTerms',
    [category],
    (s) => s.attributeTerms(1),
    'GET',
    'products/attributes/1/terms',
    null,
  ),
  ('reviews', [review], (s) => s.reviews(), 'GET', 'products/reviews', null),
  (
    'collectionData',
    collectionData,
    (s) => s.collectionData(),
    'GET',
    'products/collection-data',
    null,
  ),
  ('cart', cart, (s) => s.cart(), 'GET', 'cart', null),
  (
    'addCartItem',
    cart,
    (s) => s.addCartItem(13, variation: {'pa_color': 'blue'}),
    'POST',
    'cart/add-item',
    {
      'id': 13,
      'quantity': 1,
      'variation': [
        {'attribute': 'pa_color', 'value': 'blue'},
      ],
    },
  ),
  (
    'updateCartItem',
    cart,
    (s) => s.updateCartItem('k1', quantity: 3),
    'POST',
    'cart/update-item',
    {'key': 'k1', 'quantity': 3},
  ),
  (
    'removeCartItem',
    cart,
    (s) => s.removeCartItem('k1'),
    'POST',
    'cart/remove-item',
    {'key': 'k1'},
  ),
  (
    'applyCoupon',
    cart,
    (s) => s.applyCoupon('ten'),
    'POST',
    'cart/apply-coupon',
    {'code': 'ten'},
  ),
  (
    'removeCoupon',
    cart,
    (s) => s.removeCoupon('ten'),
    'POST',
    'cart/remove-coupon',
    {'code': 'ten'},
  ),
  (
    'updateCustomer',
    cart,
    (s) => s.updateCustomer(billingAddress: _address),
    'POST',
    'cart/update-customer',
    {'billing_address': _addressJson},
  ),
  (
    'selectShippingRate',
    cart,
    (s) => s.selectShippingRate(packageId: 0, rateId: 'flat_rate:10'),
    'POST',
    'cart/select-shipping-rate',
    {'package_id': 0, 'rate_id': 'flat_rate:10'},
  ),
  ('checkout', checkout, (s) => s.checkout(), 'GET', 'checkout', null),
  (
    'placeOrder',
    checkout,
    (s) => s.placeOrder(
      billingAddress: _address,
      shippingAddress: _address,
      paymentMethod: 'cod',
      paymentData: {'token': 'abc', 'save': true},
      customerNote: 'Ring twice',
      expectedTotal: const Money(3240, Currency(code: 'USD', minorUnit: 2)),
    ),
    'POST',
    'checkout',
    {
      'billing_address': _addressJson,
      'shipping_address': _addressJson,
      'payment_method': 'cod',
      'payment_data': [
        {'key': 'token', 'value': 'abc'},
        {'key': 'save', 'value': true},
      ],
      'customer_note': 'Ring twice',
      'expected_total': '3240',
    },
  ),
  (
    'payForOrder',
    checkout,
    (s) => s.payForOrder(
      146,
      key: 'wc_order_TESTKEY12345',
      billingEmail: 'shopper@example.com',
      billingAddress: _address,
      shippingAddress: _address,
      paymentMethod: 'cod',
    ),
    'POST',
    'checkout/146',
    {
      'key': 'wc_order_TESTKEY12345',
      'billing_email': 'shopper@example.com',
      'billing_address': _addressJson,
      'shipping_address': _addressJson,
      'payment_method': 'cod',
      'payment_data': <Object?>[],
    },
  ),
  (
    'order',
    order,
    (s) => s.order(147, key: 'wc_order_TESTKEY12345'),
    'GET',
    'order/147',
    null,
  ),
];

void main() {
  for (final (name, answer, call, method, path, body) in _cases) {
    test('$name sends $method $path and reads the answer', () async {
      final server = FakeStore()..answer(answer);

      expect(await call(server.client()), isNotNull);

      expect(server.last.method, method);
      expect(server.lastPath, path);
      expect(server.lastBody, body);
    });
  }

  test('product filters become the documented query', () async {
    final server = FakeStore()..answer(<Object?>[]);

    await server.client().products(
      const ProductQuery(
        perPage: 20,
        include: [1, 2],
        onSale: true,
        minPrice: 500,
        orderBy: ProductOrderBy.menuOrder,
        order: SortOrder.desc,
        attributes: [AttributeFilter('pa_color', slug: 'red')],
      ),
    );

    expect(server.last.uri.queryParameters, {
      'per_page': '20',
      'include': '1,2',
      'on_sale': 'true',
      'min_price': '500',
      'orderby': 'menu_order',
      'order': 'desc',
      'attributes[0][attribute]': 'pa_color',
      'attributes[0][slug]': 'red',
    });
  });

  test('parent is sent for categories and order reads carry the key', () async {
    final server = FakeStore()
      ..answer(<Object?>[])
      ..answer(order);
    final store = server.client();

    await store.categories(const TermQuery(parent: 3, hideEmpty: false));
    expect(server.last.uri.queryParameters, {
      'parent': '3',
      'hide_empty': 'false',
    });

    await store.order(
      147,
      key: 'wc_order_TESTKEY12345',
      billingEmail: 'shopper@example.com',
    );
    expect(server.last.uri.queryParameters, {
      'key': 'wc_order_TESTKEY12345',
      'billing_email': 'shopper@example.com',
    });
  });

  test('collection data asks for counts', () async {
    final server = FakeStore()..answer(collectionData);

    final data = await server.client().collectionData(
      priceRange: true,
      attributeCounts: const [AttributeCountRequest('pa_color')],
      taxonomyCounts: ['product_cat', 'product_tag'],
    );

    expect(server.last.uri.queryParameters, {
      'calculate_price_range': 'true',
      'calculate_attribute_counts[0][taxonomy]': 'pa_color',
      'calculate_attribute_counts[0][query_type]': 'or',
      'calculate_taxonomy_counts': 'product_cat,product_tag',
    });
    expect(data.priceRange!.max!.minorUnits, 9000);
    expect(data.taxonomyCounts, isEmpty);
  });

  test('an already encoded slug is not encoded twice', () async {
    final server = FakeStore()..answer(product);

    await server.client().productBySlug('%d8%b9%d9%84%d9%85');

    expect(server.lastPath, 'products/%D8%B9%D9%84%D9%85');
  });
}
