// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_batch.dart';
import 'package:woocommerce_kit/src/admin/models/admin_variation.dart';
import 'package:woocommerce_kit/src/admin/models/admin_variation_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_variation_query.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#product-variations
extension AdminVariationsApi on WooAdminClient {
  Future<WooPage<AdminVariation>> variations(
    int productId, [
    AdminVariationQuery query = const AdminVariationQuery(),
  ]) => fetchPage(
    'products/$productId/variations',
    AdminVariation.fromJson,
    query: query.toQuery(),
  );

  Future<AdminVariation> variation(int productId, int id) =>
      fetch('products/$productId/variations/$id', AdminVariation.fromJson);

  Future<AdminVariation> createVariation(
    int productId,
    AdminVariationDraft draft,
  ) => fetch(
    'products/$productId/variations',
    AdminVariation.fromJson,
    method: 'POST',
    body: draft.toJson(),
  );

  Future<AdminVariation> updateVariation(
    int productId,
    int id,
    AdminVariationDraft draft,
  ) => fetch(
    'products/$productId/variations/$id',
    AdminVariation.fromJson,
    method: 'PUT',
    body: draft.toJson(),
  );

  /// A variation cannot be trashed: this removes it for good.
  Future<AdminVariation> deleteVariation(int productId, int id) => fetch(
    'products/$productId/variations/$id',
    AdminVariation.fromJson,
    method: 'DELETE',
    query: {'force': true},
  );

  /// The docs give no `force` for a batch: treat its deletions as permanent.
  Future<AdminBatch<AdminVariation>> batchVariations(
    int productId, {
    List<AdminVariationDraft> create = const [],
    Map<int, AdminVariationDraft> update = const {},
    List<int> delete = const [],
  }) => fetchBatch(
    'products/$productId/variations',
    AdminVariation.fromJson,
    create: create,
    update: update,
    delete: delete,
  );
}
