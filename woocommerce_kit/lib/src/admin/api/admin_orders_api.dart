// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_batch.dart';
import 'package:woocommerce_kit/src/admin/models/admin_order.dart';
import 'package:woocommerce_kit/src/admin/models/admin_order_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_order_query.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#orders
extension AdminOrdersApi on WooAdminClient {
  Future<WooPage<AdminOrder>> orders([
    AdminOrderQuery query = const AdminOrderQuery(),
  ]) => fetchPage('orders', AdminOrder.fromJson, query: query.toQuery());

  /// [dp] is the number of decimals of the amounts.
  Future<AdminOrder> order(int id, {int? dp}) =>
      fetch('orders/$id', AdminOrder.fromJson, query: {'dp': dp});

  Future<AdminOrder> createOrder(AdminOrderDraft draft) => fetch(
    'orders',
    AdminOrder.fromJson,
    method: 'POST',
    body: draft.toJson(),
  );

  Future<AdminOrder> updateOrder(int id, AdminOrderDraft draft) => fetch(
    'orders/$id',
    AdminOrder.fromJson,
    method: 'PUT',
    body: draft.toJson(),
  );

  /// Moves it to the trash, or removes it for good with [force].
  Future<AdminOrder> deleteOrder(int id, {bool? force}) => fetch(
    'orders/$id',
    AdminOrder.fromJson,
    method: 'DELETE',
    query: {'force': force},
  );

  /// The docs give no `force` for a batch: treat its deletions as permanent.
  Future<AdminBatch<AdminOrder>> batchOrders({
    List<AdminOrderDraft> create = const [],
    Map<int, AdminOrderDraft> update = const {},
    List<int> delete = const [],
  }) => fetchBatch(
    'orders',
    AdminOrder.fromJson,
    create: create,
    update: update,
    delete: delete,
  );
}
