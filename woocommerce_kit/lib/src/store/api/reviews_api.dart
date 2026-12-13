// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/store/models/product_query.dart';
import 'package:woocommerce_kit/src/store/models/review.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-reviews.md
extension ReviewsApi on WooStoreClient {
  /// [orderBy] is `date`, `date_gmt`, `id`, `rating` or `product`.
  Future<WooPage<Review>> reviews({
    List<int>? productIds,
    List<int>? categoryIds,
    int? page,
    int? perPage,
    int? offset,
    SortOrder? order,
    String? orderBy,
  }) => fetchPage(
    'products/reviews',
    Review.fromJson,
    query: {
      'product_id': productIds,
      'category_id': categoryIds,
      'page': page,
      'per_page': perPage,
      'offset': offset,
      'order': order?.name,
      'orderby': orderBy,
    },
  );
}
