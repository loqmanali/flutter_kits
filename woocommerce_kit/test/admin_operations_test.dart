// spec: WOO-21
import 'package:test/test.dart';
import 'package:woocommerce_kit/admin.dart';

import 'support/fake_admin.dart';

typedef _Case = (
  String name,
  Future<Object?> Function(WooAdminClient admin) call,
  String method,
  String path,
  Map<String, String> query,
  Object? body,
);

const _force = {'force': 'true'};

final List<_Case> _cases = [
  ('products', (a) => a.products(), 'GET', 'products', {}, null),
  ('product', (a) => a.product(5), 'GET', 'products/5', {}, null),
  (
    'createProduct',
    (a) => a.createProduct(const AdminProductDraft(name: 'Mug')),
    'POST',
    'products',
    {},
    {'name': 'Mug'},
  ),
  (
    'updateProduct',
    (a) => a.updateProduct(5, const AdminProductDraft(regularPrice: '9.50')),
    'PUT',
    'products/5',
    {},
    {'regular_price': '9.50'},
  ),
  (
    'deleteProduct',
    (a) => a.deleteProduct(5),
    'DELETE',
    'products/5',
    {},
    null,
  ),
  (
    'deleteProduct forced',
    (a) => a.deleteProduct(5, force: true),
    'DELETE',
    'products/5',
    _force,
    null,
  ),
  (
    'variations',
    (a) => a.variations(5),
    'GET',
    'products/5/variations',
    {},
    null,
  ),
  (
    'variation',
    (a) => a.variation(5, 6),
    'GET',
    'products/5/variations/6',
    {},
    null,
  ),
  (
    'createVariation',
    (a) => a.createVariation(
      5,
      const AdminVariationDraft(
        regularPrice: '3',
        attributes: [AdminAttributeOption(id: 1, option: 'Red')],
      ),
    ),
    'POST',
    'products/5/variations',
    {},
    {
      'regular_price': '3',
      'attributes': [
        {'id': 1, 'option': 'Red'},
      ],
    },
  ),
  (
    'updateVariation',
    (a) => a.updateVariation(5, 6, const AdminVariationDraft(stockQuantity: 2)),
    'PUT',
    'products/5/variations/6',
    {},
    {'stock_quantity': 2},
  ),
  (
    'deleteVariation',
    (a) => a.deleteVariation(5, 6),
    'DELETE',
    'products/5/variations/6',
    _force,
    null,
  ),
  ('orders', (a) => a.orders(), 'GET', 'orders', {}, null),
  ('order', (a) => a.order(7, dp: 3), 'GET', 'orders/7', {'dp': '3'}, null),
  (
    'createOrder',
    (a) => a.createOrder(
      const AdminOrderDraft(
        setPaid: true,
        billing: WooAddress(firstName: 'A'),
        lineItems: [AdminLineItem(productId: 5, quantity: 2)],
      ),
    ),
    'POST',
    'orders',
    {},
    {
      'billing': {'first_name': 'A'},
      'line_items': [
        {'product_id': 5, 'quantity': 2},
      ],
      'set_paid': true,
    },
  ),
  (
    'updateOrder',
    (a) => a.updateOrder(7, const AdminOrderDraft(status: 'completed')),
    'PUT',
    'orders/7',
    {},
    {'status': 'completed'},
  ),
  ('deleteOrder', (a) => a.deleteOrder(7), 'DELETE', 'orders/7', {}, null),
  (
    'orderNotes',
    (a) => a.orderNotes(7, type: 'customer'),
    'GET',
    'orders/7/notes',
    {'type': 'customer'},
    null,
  ),
  ('orderNote', (a) => a.orderNote(7, 8), 'GET', 'orders/7/notes/8', {}, null),
  (
    'createOrderNote',
    (a) => a.createOrderNote(7, 'Packed', customerNote: true),
    'POST',
    'orders/7/notes',
    {},
    {'note': 'Packed', 'customer_note': true},
  ),
  (
    'deleteOrderNote',
    (a) => a.deleteOrderNote(7, 8),
    'DELETE',
    'orders/7/notes/8',
    _force,
    null,
  ),
  ('refunds', (a) => a.refunds(7), 'GET', 'orders/7/refunds', {}, null),
  ('refund', (a) => a.refund(7, 9), 'GET', 'orders/7/refunds/9', {}, null),
  (
    'createRefund',
    (a) => a.createRefund(
      7,
      const AdminRefundDraft(
        amount: '30.00',
        apiRefund: false,
        lineItems: [
          AdminRefundLine(
            id: 111,
            refundTotal: '10.10',
            refundTax: [AdminRefundTax(id: 2, refundTotal: '1.01')],
          ),
        ],
      ),
    ),
    'POST',
    'orders/7/refunds',
    {},
    {
      'amount': '30.00',
      'line_items': [
        {
          'id': 111,
          'refund_total': '10.10',
          'refund_tax': [
            {'id': 2, 'refund_total': '1.01'},
          ],
        },
      ],
      'api_refund': false,
    },
  ),
  (
    'deleteRefund',
    (a) => a.deleteRefund(7, 9),
    'DELETE',
    'orders/7/refunds/9',
    _force,
    null,
  ),
  ('customers', (a) => a.customers(), 'GET', 'customers', {}, null),
  ('customer', (a) => a.customer(3), 'GET', 'customers/3', {}, null),
  (
    'createCustomer',
    (a) => a.createCustomer(const AdminCustomerDraft(email: 'a@example.com')),
    'POST',
    'customers',
    {},
    {'email': 'a@example.com'},
  ),
  (
    'updateCustomer',
    (a) => a.updateCustomer(3, const AdminCustomerDraft(firstName: 'B')),
    'PUT',
    'customers/3',
    {},
    {'first_name': 'B'},
  ),
  (
    'deleteCustomer',
    (a) => a.deleteCustomer(3, reassign: 2),
    'DELETE',
    'customers/3',
    {'force': 'true', 'reassign': '2'},
    null,
  ),
  ('coupons', (a) => a.coupons(), 'GET', 'coupons', {}, null),
  ('coupon', (a) => a.coupon(4), 'GET', 'coupons/4', {}, null),
  (
    'createCoupon',
    (a) => a.createCoupon(const AdminCouponDraft(code: 'ten', amount: '10.00')),
    'POST',
    'coupons',
    {},
    {'code': 'ten', 'amount': '10.00'},
  ),
  (
    'updateCoupon',
    (a) => a.updateCoupon(4, const AdminCouponDraft(amount: '5')),
    'PUT',
    'coupons/4',
    {},
    {'amount': '5'},
  ),
  (
    'deleteCoupon',
    (a) => a.deleteCoupon(4, force: true),
    'DELETE',
    'coupons/4',
    _force,
    null,
  ),
];

/// Every batch call, with the path it must post to.
final Map<String, Future<Object?> Function(WooAdminClient admin)> _batches = {
  'products/batch': (a) => a.batchProducts(delete: [1]),
  'products/5/variations/batch': (a) => a.batchVariations(5, delete: [1]),
  'orders/batch': (a) => a.batchOrders(delete: [1]),
  'customers/batch': (a) => a.batchCustomers(delete: [1]),
  'coupons/batch': (a) => a.batchCoupons(delete: [1]),
};

void main() {
  late FakeAdmin server;
  setUp(() => server = FakeAdmin());

  for (final (name, call, method, path, query, body) in _cases) {
    test(name, () async {
      // The plural lists answer an array, everything else one object.
      final list = method == 'GET' && !RegExp(r'\d$').hasMatch(path);
      server.answer(list ? <Object>[] : {'id': 1});

      await call(server.admin());

      expect(server.last.method, method);
      expect(server.adminPath, path);
      expect(server.last.uri.queryParameters, query);
      expect(server.lastBody, body);
    });
  }

  for (final MapEntry(key: path, value: call) in _batches.entries) {
    test('POST $path', () async {
      await call(server.admin());

      expect(server.last.method, 'POST');
      expect(server.adminPath, path);
      expect(server.lastBody, {
        'delete': [1],
      });
    });
  }
}
