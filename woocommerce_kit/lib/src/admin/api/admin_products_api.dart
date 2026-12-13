// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_batch.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product_query.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#products
extension AdminProductsApi on WooAdminClient {
  Future<WooPage<AdminProduct>> products([
    AdminProductQuery query = const AdminProductQuery(),
  ]) => fetchPage('products', AdminProduct.fromJson, query: query.toQuery());

  Future<AdminProduct> product(int id) =>
      fetch('products/$id', AdminProduct.fromJson);

  Future<AdminProduct> createProduct(AdminProductDraft draft) => fetch(
    'products',
    AdminProduct.fromJson,
    method: 'POST',
    body: draft.toJson(),
  );

  Future<AdminProduct> updateProduct(int id, AdminProductDraft draft) => fetch(
    'products/$id',
    AdminProduct.fromJson,
    method: 'PUT',
    body: draft.toJson(),
  );

  /// Moves it to the trash, or removes it for good with [force].
  Future<AdminProduct> deleteProduct(int id, {bool? force}) => fetch(
    'products/$id',
    AdminProduct.fromJson,
    method: 'DELETE',
    query: {'force': force},
  );

  /// The docs give no `force` for a batch: treat its deletions as permanent.
  Future<AdminBatch<AdminProduct>> batchProducts({
    List<AdminProductDraft> create = const [],
    Map<int, AdminProductDraft> update = const {},
    List<int> delete = const [],
  }) => fetchBatch(
    'products',
    AdminProduct.fromJson,
    create: create,
    update: update,
    delete: delete,
  );
}
