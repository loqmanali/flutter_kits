import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/assigned_attribute.dart';
import 'package:woocommerce_kit/src/store/models/cart_item.dart';
import 'package:woocommerce_kit/src/store/models/product_image.dart';
import 'package:woocommerce_kit/src/store/models/product_prices.dart';
import 'package:woocommerce_kit/src/store/models/product_variation.dart';

/// Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/products.md
/// and, for [parent], [type], [attributes], [variations] and
/// [addToCartLimits],
/// https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/src/StoreApi/Schemas/V1/ProductSchema.php
class Product {
  Product.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      name = json.text('name'),
      slug = json.string('slug'),
      parent = json.optInt('parent') ?? 0,
      type = json.string('type'),
      variation = json.text('variation'),
      permalink = json.string('permalink'),
      sku = json.string('sku'),
      globalUniqueId = json.string('global_unique_id'),
      summary = json.string('summary'),
      shortDescription = json.string('short_description'),
      description = json.string('description'),
      onSale = json.flag('on_sale'),
      prices = json.object('prices', ProductPrices.fromJson),
      averageRating = double.tryParse(json.string('average_rating')) ?? 0,
      reviewCount = json.optInt('review_count') ?? 0,
      images = json.list('images', ProductImage.fromJson),
      attributes = json.list('attributes', AssignedAttribute.fromJson),
      variations = json.list('variations', ProductVariation.fromJson),
      hasOptions = json.flag('has_options'),
      isPurchasable = json.flag('is_purchasable'),
      isInStock = json.flag('is_in_stock'),
      isPasswordProtected = json.flag('is_password_protected'),
      lowStockRemaining = json.optInt('low_stock_remaining'),
      addToCartText = json.mapOrEmpty('add_to_cart').text('text'),
      addToCartDescription = json.mapOrEmpty('add_to_cart').text('description'),
      addToCartLimits = json.object('add_to_cart', QuantityLimits.fromJson);

  final int id;
  final String name;
  final String slug;

  /// The parent's id on a variation, else zero.
  final int parent;

  /// `simple`, `variable`, `variation`, `grouped`, `external` or a plugin's.
  final String type;
  final String variation;
  final String permalink;
  final String sku;
  final String globalUniqueId;

  /// HTML, as are [shortDescription] and [description].
  final String summary;
  final String shortDescription;
  final String description;
  final bool onSale;
  final ProductPrices? prices;
  final double averageRating;
  final int reviewCount;
  final List<ProductImage> images;
  final List<AssignedAttribute> attributes;

  /// Empty unless [type] is `variable`.
  final List<ProductVariation> variations;
  final bool hasOptions;
  final bool isPurchasable;
  final bool isInStock;
  final bool isPasswordProtected;
  final int? lowStockRemaining;
  final String addToCartText;
  final String addToCartDescription;

  /// The quantities `addCartItem` accepts.
  final QuantityLimits? addToCartLimits;
}
