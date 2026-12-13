// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/store/models/term.dart';
import 'package:woocommerce_kit/src/store/models/term_query.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-categories.md
extension CategoriesApi on WooStoreClient {
  Future<WooPage<CatalogTerm>> categories([
    TermQuery query = const TermQuery(),
  ]) => fetchPage(
    'products/categories',
    CatalogTerm.fromJson,
    query: query.toQuery(),
  );

  Future<CatalogTerm> category(int id) =>
      fetch('products/categories/$id', CatalogTerm.fromJson);
}
