// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/store/models/collection_data.dart';
import 'package:woocommerce_kit/src/store/models/product_query.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-collection-data.md
extension CollectionDataApi on WooStoreClient {
  /// Aggregates over the products that match [products].
  Future<CollectionData> collectionData({
    ProductQuery products = const ProductQuery(),
    bool priceRange = false,
    bool ratingCounts = false,
    List<AttributeCountRequest> attributeCounts = const [],
    List<String> taxonomyCounts = const [],
  }) => fetch(
    'products/collection-data',
    CollectionData.fromJson,
    query: {
      ...products.toQuery(),
      if (priceRange) 'calculate_price_range': true,
      if (ratingCounts) 'calculate_rating_counts': true,
      for (final (index, request) in attributeCounts.indexed) ...{
        'calculate_attribute_counts[$index][taxonomy]': request.taxonomy,
        'calculate_attribute_counts[$index][query_type]': request.queryType,
      },
      if (taxonomyCounts.isNotEmpty)
        'calculate_taxonomy_counts': taxonomyCounts,
    },
  );
}

/// Counts the terms of [taxonomy]; [queryType] is `and` or `or`.
class AttributeCountRequest {
  const AttributeCountRequest(this.taxonomy, {this.queryType = 'or'});

  final String taxonomy;
  final String queryType;
}
