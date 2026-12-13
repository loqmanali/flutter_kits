// spec: WOO-7
/// Copyable snippets for the woocommerce_kit admin (wc/v3) page.
library;

const String kAdminClientSnippet = r'''final admin = WooAdminClient(
  baseUrl: 'https://example.com/shop',
  consumerKey: key, // from secure configuration, never from a shopper app
  consumerSecret: secret,
);
''';

const String kAdminOrdersSnippet = r'''final orders = await admin.orders(
  const AdminOrderQuery(status: ['processing']),
);
final first = orders.items.first;

await admin.updateOrder(first.id, const AdminOrderDraft(status: 'completed'));

// customerNote: true shows the note to the customer and notifies them.
await admin.createOrderNote(
  first.id,
  'Packed and shipped',
  customerNote: true,
);
''';

const String kAdminProductsSnippet =
    r'''final created = await admin.createProduct(
  const AdminProductDraft(name: 'Blue tee', regularPrice: '25.00'),
);

// Updates send only the fields the draft sets.
await admin.updateProduct(
  created.id,
  const AdminProductDraft(salePrice: '19.00'),
);

// One request for up to 100 objects. Items can fail on their own.
final result = await admin.batchProducts(delete: [7, 8]);
for (final error in result.errors) {
  // error.operation, error.id, error.code, error.message
}

// Moves to the trash; force: true removes it for good.
await admin.deleteProduct(created.id, force: true);
''';

const String kAdminRefundSnippet = r'''final refund = await admin.createRefund(
  first.id,
  const AdminRefundDraft(amount: '5.00', reason: 'Damaged on arrival'),
);
''';

const String kAdminRawSnippet =
    r'''final order = await admin.order(first.id, dp: 2);

// Every typed model keeps the object as sent, for anything not typed.
final raw = order.raw;
final total = order.total; // a decimal string, never a double

// For an endpoint the kit does not type, use request.
final response = await admin.request('GET', 'system_status');
''';
