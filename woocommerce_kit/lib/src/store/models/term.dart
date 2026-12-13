import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/product_image.dart';

/// A tag or an attribute term:
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-tags.md
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-attribute-terms.md
class Term {
  Term.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      name = json.text('name'),
      slug = json.string('slug'),
      description = json.string('description'),
      parent = json.optInt('parent') ?? 0,
      count = json.optInt('count') ?? 0;

  final int id;
  final String name;
  final String slug;
  final String description;
  final int parent;
  final int count;
}

/// A category or a brand, which also has a picture and a page:
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-categories.md
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-brands.md
class CatalogTerm extends Term {
  CatalogTerm.fromJson(super.json)
    : image = json.object('image', ProductImage.fromJson),
      reviewCount = json.optInt('review_count') ?? 0,
      permalink = json.string('permalink'),
      super.fromJson();

  final ProductImage? image;
  final int reviewCount;
  final String permalink;
}
