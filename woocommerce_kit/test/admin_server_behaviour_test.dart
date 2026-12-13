// spec: WOO-21
// What a real store (WooCommerce 10.6.1) does that its pages do not say.
import 'package:test/test.dart';
import 'package:woocommerce_kit/admin.dart';

import 'support/fake_admin.dart';

void main() {
  late FakeAdmin server;
  setUp(() => server = FakeAdmin());

  test('a variation batch names a refused deletion by an object', () async {
    server.answer({
      'delete': [
        {
          'id': {'id': 9, 'product_id': 5, 'force': true},
          'error': {'code': 'invalid_id', 'message': 'Invalid ID.'},
        },
      ],
    });

    final batch = await server.admin().batchVariations(5, delete: [9]);

    expect(batch.errors.single.id, 9);
  });

  test('encoded term names and options are decoded', () async {
    server.answer({
      'id': 1,
      'categories': [
        {'id': 2, 'name': 'R &amp; D'},
      ],
      'attributes': [
        {
          'id': 3,
          'options': ['Black &amp; White'],
        },
      ],
      'default_attributes': [
        {'id': 3, 'option': 'Black &amp; White'},
      ],
    });

    final product = await server.admin().product(1);

    expect(product.categories.single.name, 'R & D');
    expect(product.attributes.single.options, ['Black & White']);
    expect(product.defaultAttributes.single.option, 'Black & White');
  });

  test('a fee or shipping line is removed with a null', () async {
    server.answer({'id': 1});

    await server.admin().updateOrder(
      1,
      const AdminOrderDraft(
        feeLines: [AdminFeeLine.remove(7)],
        shippingLines: [AdminShippingLine.remove(8)],
      ),
    );

    expect(server.lastBody, {
      'fee_lines': [
        {'id': 7, 'name': null},
      ],
      'shipping_lines': [
        {'id': 8, 'method_id': null},
      ],
    });
  });

  test('a coupon line that was read is sent back without its id', () {
    final line = AdminCouponLine.fromJson({'id': 4, 'code': 'ten'});

    expect(line.id, 4);
    expect(line.toJson(), {'code': 'ten'});
  });
}
