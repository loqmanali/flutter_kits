// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/store/models/product_query.dart';
import 'package:woocommerce_kit/src/store/models/term.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-attribute-terms.md
extension AttributeTermsApi on WooStoreClient {
  /// [orderBy] is `id`, `name`, `name_num`, `slug`, `count` or `menu_order`.
  Future<WooPage<Term>> attributeTerms(
    int attributeId, {
    SortOrder? order,
    String? orderBy,
  }) => fetchPage(
    'products/attributes/$attributeId/terms',
    Term.fromJson,
    query: {'order': order?.name, 'orderby': orderBy},
  );
}
