// spec: WOO-3, WOO-10, WOO-11, WOO-12, WOO-13
// What a real store (WooCommerce 10.6.1) does that its pages do not say.
import 'package:test/test.dart';
import 'package:woocommerce_kit/store.dart';

import 'support/fake_store.dart';
import 'support/fixtures.dart';

const _address = WooAddress(country: 'US');
const _missingNonce = {
  'code': 'woocommerce_rest_missing_nonce',
  'message': 'Missing the Nonce header.',
  'data': {'status': 401},
};

Money _usd(int minorUnits) =>
    Money(minorUnits, const Currency(code: 'USD', minorUnit: 2));

Future<Checkout> _place(WooStoreClient store, int expected) => store.placeOrder(
  billingAddress: _address,
  shippingAddress: _address,
  paymentMethod: 'cod',
  expectedTotal: _usd(expected),
);

void main() {
  late FakeStore server;
  setUp(() => server = FakeStore());

  group('a write without a valid cart token', () {
    test('is sent again with the token the refusal carries', () async {
      server
        ..answer(_missingNonce, status: 401, headers: {'cart-token': 'new'})
        ..answer(cart);

      await server.client().addCartItem(34);

      expect(server.requests, hasLength(2));
      expect(server.last.headers['Cart-Token'], 'new');
      expect(server.lastPath, 'cart/add-item');
    });

    test('is not sent a third time', () async {
      server
        ..answer(_missingNonce, status: 401)
        ..answer(_missingNonce, status: 401);

      await expectLater(
        server.client().addCartItem(34),
        throwsA(isA<WooAuthException>()),
      );
      expect(server.requests, hasLength(2));
    });
  });

  group('placeOrder with an expected total', () {
    test('checks the cart and still sends the field', () async {
      server
        ..answer(cart)
        ..answer(checkout);

      await _place(server.client(), 3240);

      expect(server.requests.first.uri.path, endsWith('cart/update-customer'));
      expect(server.lastPath, 'checkout');
      expect((server.lastBody! as Map)['expected_total'], '3240');
    });

    test('places nothing when the total changed', () async {
      server.answer(cart);

      await expectLater(
        _place(server.client(), 1),
        throwsA(
          isA<WooConflictException>().having(
            (error) => error.cart?.itemsCount,
            'cart',
            2,
          ),
        ),
      );
      expect(server.requests, hasLength(1));
    });
  });

  test('a non-Latin slug can be passed as typed', () async {
    server
      ..answer(product)
      ..answer(category);
    final store = server.client();

    await store.productBySlug('\u0639\u0644\u0645');
    expect(server.lastPath, 'products/%D8%B9%D9%84%D9%85');
    await store.brand('\u0639\u0644\u0645');
    expect(server.lastPath, 'products/brands/%D8%B9%D9%84%D9%85');
  });

  test('an order line reads item data sent as an object', () async {
    server.answer({
      ...order,
      'items': [
        {
          ...cartItem,
          'item_data': {
            '11': {'key': 'pa_color', 'value': 'red'},
          },
        },
      ],
    });

    final read = await server.client().order(147, key: 'wc_order_TESTKEY12345');

    expect(read.items.single.itemData.single['value'], 'red');
  });

  test('address fields and the customer note are decoded', () async {
    server.answer({
      ...checkout,
      'customer_note': 'A &amp; B',
      'billing_address': {...address, 'last_name': 'O&#8217;Test'},
    });

    final read = await server.client().checkout();

    expect(read.customerNote, 'A & B');
    expect(read.billingAddress!.lastName, 'O\u2019Test');
  });
}
