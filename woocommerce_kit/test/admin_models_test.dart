// spec: WOO-6, WOO-21
import 'package:test/test.dart';
import 'package:woocommerce_kit/admin.dart';

import 'support/fake_admin.dart';

void main() {
  late FakeAdmin server;
  setUp(() => server = FakeAdmin());

  test('prices stay the strings the store sent', () async {
    server.answer({
      'id': 1,
      'name': 'Salt &amp; pepper',
      'regular_price': '12345678901234.10',
      'sale_price': '',
      'manage_stock': 'parent',
      'dimensions': <Object>[],
      'meta_data': [
        {
          'id': 2,
          'key': 'k',
          'value': {'any': 1},
        },
      ],
    });

    final product = await server.admin().product(1);

    expect(product.name, 'Salt & pepper');
    expect(product.regularPrice, '12345678901234.10');
    expect(product.salePrice, '');
    expect(product.manageStock, 'parent');
    expect(product.dimensions, isNull);
    expect(product.metaData.single.value, {'any': 1});
  });

  test('an empty draft sends nothing and empty values clear', () {
    expect(const AdminProductDraft().toJson(), isEmpty);
    expect(const AdminOrderDraft().toJson(), isEmpty);
    expect(
      const AdminCouponDraft(
        dateExpires: '',
        usageLimit: 0,
        emailRestrictions: <String>[],
      ).toJson(),
      {'date_expires': '', 'usage_limit': 0, 'email_restrictions': <String>[]},
    );
  });

  test('read-only fields of a read line are not sent back', () {
    final line = AdminLineItem.fromJson(const {
      'id': 1,
      'quantity': 2,
      'sku': 'A',
      'price': 3.5,
      'total_tax': '0.00',
    });

    expect(line.price, '3.5');
    expect(line.toJson(), {'id': 1, 'quantity': 2});
  });

  test('a batch maps updates to ids and reports refused items', () async {
    server.answer({
      'create': [
        {
          'id': 0,
          'error': {'code': 'dup', 'message': 'Exists'},
        },
      ],
      'update': [
        {'id': 2},
      ],
    });

    final batch = await server.admin().batchCoupons(
      create: const [AdminCouponDraft(code: 'a')],
      update: const {2: AdminCouponDraft(amount: '1.00')},
    );

    expect(server.lastBody, {
      'create': [
        {'code': 'a'},
      ],
      'update': [
        {'id': 2, 'amount': '1.00'},
      ],
    });
    expect(batch.updated.single.id, 2);
    expect([...batch.created, ...batch.deleted], isEmpty);
    final error = batch.errors.single;
    expect(
      (error.operation, error.code, error.message),
      ('create', 'dup', 'Exists'),
    );
  });

  test('queries use the documented names', () async {
    server.answer(<Object>[]);

    await server.admin().orders(
      AdminOrderQuery(
        perPage: 5,
        include: const [1, 2],
        order: SortOrder.asc,
        status: const ['processing', 'on-hold'],
        modifiedAfter: DateTime.utc(2026, 1, 2),
        datesAreGmt: true,
      ),
    );

    expect(server.last.uri.queryParameters, {
      'per_page': '5',
      'include': '1,2',
      'order': 'asc',
      'status': 'processing,on-hold',
      'modified_after': '2026-01-02T00:00:00.000Z',
      'dates_are_gmt': 'true',
    });
  });

  test('an object without an id is unreadable', () async {
    server.answer({'name': 'x'});

    await expectLater(
      server.admin().product(1),
      throwsA(isA<WooUnreadableResponseException>()),
    );
  });
}
