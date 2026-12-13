import 'package:woocommerce_kit/src/admin/models/admin_image.dart';
import 'package:woocommerce_kit/src/admin/models/admin_json.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product_values.dart';
import 'package:woocommerce_kit/src/admin/models/admin_sellable.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminProduct extends AdminSellable {
  AdminProduct.fromJson(super.json)
    : name = json.text('name'),
      slug = json.string('slug'),
      type = json.string('type'),
      featured = json.flag('featured'),
      catalogVisibility = json.optString('catalog_visibility'),
      shortDescription = json.optString('short_description'),
      soldIndividually = json.flag('sold_individually'),
      reviewsAllowed = json.flag('reviews_allowed'),
      externalUrl = json.optString('external_url'),
      buttonText = json.optString('button_text'),
      upsellIds = json.ints('upsell_ids'),
      crossSellIds = json.ints('cross_sell_ids'),
      parentId = json.optInt('parent_id'),
      purchaseNote = json.optString('purchase_note'),
      categories = json.list('categories', AdminTermRef.fromJson),
      tags = json.list('tags', AdminTermRef.fromJson),
      brands = json.list('brands', AdminTermRef.fromJson),
      images = json.list('images', AdminImage.fromJson),
      attributes = json.list('attributes', AdminProductAttribute.fromJson),
      defaultAttributes = json.list(
        'default_attributes',
        AdminAttributeOption.fromJson,
      ),
      groupedProducts = json.ints('grouped_products'),
      priceHtml = json.optString('price_html'),
      totalSales = json.optInt('total_sales'),
      shippingRequired = json.flag('shipping_required'),
      shippingTaxable = json.flag('shipping_taxable'),
      averageRating = json.string('average_rating'),
      ratingCount = json.optInt('rating_count'),
      relatedIds = json.ints('related_ids'),
      variations = json.ints('variations'),
      super.fromJson();

  final String name;
  final String slug;
  final String type;
  final bool featured;
  final String? catalogVisibility;
  final String? shortDescription;
  final bool soldIndividually;
  final bool reviewsAllowed;
  final String? externalUrl;
  final String? buttonText;
  final List<int> upsellIds;
  final List<int> crossSellIds;
  final int? parentId;
  final String? purchaseNote;
  final List<AdminTermRef> categories;
  final List<AdminTermRef> tags;
  final List<AdminTermRef> brands;
  final List<AdminImage> images;
  final List<AdminProductAttribute> attributes;
  final List<AdminAttributeOption> defaultAttributes;
  final List<int> groupedProducts;
  final String? priceHtml;
  final int? totalSales;
  final bool shippingRequired;
  final bool shippingTaxable;
  final String averageRating;
  final int? ratingCount;
  final List<int> relatedIds;
  final List<int> variations;
}
