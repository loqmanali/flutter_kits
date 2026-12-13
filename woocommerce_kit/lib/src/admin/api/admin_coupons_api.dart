// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_batch.dart';
import 'package:woocommerce_kit/src/admin/models/admin_coupon.dart';
import 'package:woocommerce_kit/src/admin/models/admin_coupon_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_coupon_query.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#coupons
extension AdminCouponsApi on WooAdminClient {
  Future<WooPage<AdminCoupon>> coupons([
    AdminCouponQuery query = const AdminCouponQuery(),
  ]) => fetchPage('coupons', AdminCoupon.fromJson, query: query.toQuery());

  Future<AdminCoupon> coupon(int id) =>
      fetch('coupons/$id', AdminCoupon.fromJson);

  Future<AdminCoupon> createCoupon(AdminCouponDraft draft) => fetch(
    'coupons',
    AdminCoupon.fromJson,
    method: 'POST',
    body: draft.toJson(),
  );

  Future<AdminCoupon> updateCoupon(int id, AdminCouponDraft draft) => fetch(
    'coupons/$id',
    AdminCoupon.fromJson,
    method: 'PUT',
    body: draft.toJson(),
  );

  /// Moves it to the trash, or removes it for good with [force].
  Future<AdminCoupon> deleteCoupon(int id, {bool? force}) => fetch(
    'coupons/$id',
    AdminCoupon.fromJson,
    method: 'DELETE',
    query: {'force': force},
  );

  /// The docs give no `force` for a batch: treat its deletions as permanent.
  Future<AdminBatch<AdminCoupon>> batchCoupons({
    List<AdminCouponDraft> create = const [],
    Map<int, AdminCouponDraft> update = const {},
    List<int> delete = const [],
  }) => fetchBatch(
    'coupons',
    AdminCoupon.fromJson,
    create: create,
    update: update,
    delete: delete,
  );
}
