import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_image.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product_values.dart';
import 'package:woocommerce_kit/src/admin/models/admin_sellable_draft.dart';

class AdminProductDraft extends AdminSellableDraft implements AdminDraft {
  const AdminProductDraft({
    super.description,
    super.sku,
    super.globalUniqueId,
    super.regularPrice,
    super.salePrice,
    super.dateOnSaleFrom,
    super.dateOnSaleFromGmt,
    super.dateOnSaleTo,
    super.dateOnSaleToGmt,
    super.status,
    super.virtual,
    super.downloadable,
    super.downloads,
    super.downloadLimit,
    super.downloadExpiry,
    super.taxStatus,
    super.taxClass,
    super.manageStock,
    super.stockQuantity,
    super.stockStatus,
    super.backorders,
    super.weight,
    super.dimensions,
    super.shippingClass,
    super.menuOrder,
    super.metaData,
    this.name,
    this.slug,
    this.type,
    this.featured,
    this.catalogVisibility,
    this.shortDescription,
    this.soldIndividually,
    this.reviewsAllowed,
    this.externalUrl,
    this.buttonText,
    this.upsellIds,
    this.crossSellIds,
    this.parentId,
    this.purchaseNote,
    this.categories,
    this.tags,
    this.brands,
    this.images,
    this.attributes,
    this.defaultAttributes,
    this.groupedProducts,
  });

  final String? name;
  final String? slug;
  final String? type;
  final bool? featured;
  final String? catalogVisibility;
  final String? shortDescription;
  final bool? soldIndividually;
  final bool? reviewsAllowed;
  final String? externalUrl;
  final String? buttonText;
  final List<int>? upsellIds;
  final List<int>? crossSellIds;
  final int? parentId;
  final String? purchaseNote;
  final List<AdminTermRef>? categories;
  final List<AdminTermRef>? tags;
  final List<AdminTermRef>? brands;
  final List<AdminImage>? images;
  final List<AdminProductAttribute>? attributes;
  final List<AdminAttributeOption>? defaultAttributes;
  final List<int>? groupedProducts;

  @override
  Map<String, Object?> toJson() => {
    ...sellableJson(),
    'name': ?name,
    'slug': ?slug,
    'type': ?type,
    'featured': ?featured,
    'catalog_visibility': ?catalogVisibility,
    'short_description': ?shortDescription,
    'sold_individually': ?soldIndividually,
    'reviews_allowed': ?reviewsAllowed,
    'external_url': ?externalUrl,
    'button_text': ?buttonText,
    'upsell_ids': ?upsellIds,
    'cross_sell_ids': ?crossSellIds,
    'parent_id': ?parentId,
    'purchase_note': ?purchaseNote,
    'categories': ?draftListJson(categories),
    'tags': ?draftListJson(tags),
    'brands': ?draftListJson(brands),
    'images': ?draftListJson(images),
    'attributes': ?draftListJson(attributes),
    'default_attributes': ?draftListJson(defaultAttributes),
    'grouped_products': ?groupedProducts,
  };
}
