import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_image.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product_values.dart';
import 'package:woocommerce_kit/src/admin/models/admin_sellable_draft.dart';

class AdminVariationDraft extends AdminSellableDraft implements AdminDraft {
  const AdminVariationDraft({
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
    this.image,
    this.attributes,
  });

  final AdminImage? image;
  final List<AdminAttributeOption>? attributes;

  @override
  Map<String, Object?> toJson() => {
    ...sellableJson(),
    if (image != null) 'image': image!.toJson(),
    'attributes': ?draftListJson(attributes),
  };
}
