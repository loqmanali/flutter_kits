import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/product_image.dart';

/// Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-reviews.md
class Review {
  Review.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      dateCreated = DateTime.tryParse(json.string('date_created')),
      formattedDateCreated = json.text('formatted_date_created'),
      // The API sends UTC without a zone.
      dateCreatedGmt = DateTime.tryParse('${json['date_created_gmt']}Z'),
      productId = json.reqInt('product_id'),
      productName = json.text('product_name'),
      productPermalink = json.string('product_permalink'),
      productImage = json.object('product_image', ProductImage.fromJson),
      reviewer = json.text('reviewer'),
      review = json.string('review'),
      rating = json.optInt('rating') ?? 0,
      verified = json.flag('verified'),
      avatarUrls = {
        for (final MapEntry(:key, :value)
            in json.mapOrEmpty('reviewer_avatar_urls').entries)
          key: '$value',
      };

  final int id;

  /// In the store's time zone.
  final DateTime? dateCreated;
  final String formattedDateCreated;
  final DateTime? dateCreatedGmt;
  final int productId;
  final String productName;
  final String productPermalink;
  final ProductImage? productImage;
  final String reviewer;

  /// HTML.
  final String review;
  final int rating;
  final bool verified;

  /// Keyed by size in pixels.
  final Map<String, String> avatarUrls;
}
