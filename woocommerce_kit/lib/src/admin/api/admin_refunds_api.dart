// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_refund.dart';
import 'package:woocommerce_kit/src/admin/models/admin_refund_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_refund_query.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#order-refunds
///
/// Refunds cannot be updated or sent in batches.
extension AdminRefundsApi on WooAdminClient {
  Future<WooPage<AdminRefund>> refunds(
    int orderId, [
    AdminRefundQuery query = const AdminRefundQuery(),
  ]) => fetchPage(
    'orders/$orderId/refunds',
    AdminRefund.fromJson,
    query: query.toQuery(),
  );

  /// [dp] is the number of decimals of the amounts.
  Future<AdminRefund> refund(int orderId, int id, {int? dp}) => fetch(
    'orders/$orderId/refunds/$id',
    AdminRefund.fromJson,
    query: {'dp': dp},
  );

  /// Not safe to retry blindly: after a `WooNetworkException` list the refunds
  /// first, as the money may already be on its way back.
  Future<AdminRefund> createRefund(int orderId, AdminRefundDraft draft) =>
      fetch(
        'orders/$orderId/refunds',
        AdminRefund.fromJson,
        method: 'POST',
        body: draft.toJson(),
      );

  /// A refund cannot be trashed: this removes it for good.
  Future<AdminRefund> deleteRefund(int orderId, int id) => fetch(
    'orders/$orderId/refunds/$id',
    AdminRefund.fromJson,
    method: 'DELETE',
    query: {'force': true},
  );
}
