// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/core/slug_segment.dart';
import 'package:woocommerce_kit/src/store/models/term.dart';
import 'package:woocommerce_kit/src/store/models/term_query.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-brands.md
extension BrandsApi on WooStoreClient {
  Future<WooPage<CatalogTerm>> brands([TermQuery query = const TermQuery()]) =>
      fetchPage(
        'products/brands',
        CatalogTerm.fromJson,
        query: query.toQuery(),
      );

  Future<CatalogTerm> brand(String idOrSlug) =>
      fetch('products/brands/${slugSegment(idOrSlug)}', CatalogTerm.fromJson);
}
