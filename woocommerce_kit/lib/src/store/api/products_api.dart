// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/core/slug_segment.dart';
import 'package:woocommerce_kit/src/store/models/product.dart';
import 'package:woocommerce_kit/src/store/models/product_query.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/products.md
/// https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/src/StoreApi/Schemas/V1/ProductSchema.php
extension ProductsApi on WooStoreClient {
  Future<WooPage<Product>> products([
    ProductQuery query = const ProductQuery(),
  ]) => fetchPage('products', Product.fromJson, query: query.toQuery());

  Future<Product> product(int id) => fetch('products/$id', Product.fromJson);

  /// Takes a slug as typed or already percent-encoded, as the API sends
  /// non-Latin ones.
  Future<Product> productBySlug(String slug) =>
      fetch('products/${slugSegment(slug)}', Product.fromJson);
}
