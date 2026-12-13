import 'package:woocommerce_kit/src/admin/models/admin_dimensions.dart';
import 'package:woocommerce_kit/src/admin/models/admin_download.dart';
import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';

/// What can be written on a product and on a variation alike. [manageStock] is
/// a bool, or `parent` on a variation.
abstract class AdminSellableDraft {
  const AdminSellableDraft({
    this.description,
    this.sku,
    this.globalUniqueId,
    this.regularPrice,
    this.salePrice,
    this.dateOnSaleFrom,
    this.dateOnSaleFromGmt,
    this.dateOnSaleTo,
    this.dateOnSaleToGmt,
    this.status,
    this.virtual,
    this.downloadable,
    this.downloads,
    this.downloadLimit,
    this.downloadExpiry,
    this.taxStatus,
    this.taxClass,
    this.manageStock,
    this.stockQuantity,
    this.stockStatus,
    this.backorders,
    this.weight,
    this.dimensions,
    this.shippingClass,
    this.menuOrder,
    this.metaData,
  });

  final String? description;
  final String? sku;
  final String? globalUniqueId;
  final String? regularPrice;
  final String? salePrice;
  final String? dateOnSaleFrom;
  final String? dateOnSaleFromGmt;
  final String? dateOnSaleTo;
  final String? dateOnSaleToGmt;
  final String? status;
  final bool? virtual;
  final bool? downloadable;
  final List<AdminDownload>? downloads;
  final int? downloadLimit;
  final int? downloadExpiry;
  final String? taxStatus;
  final String? taxClass;
  final Object? manageStock;
  final int? stockQuantity;
  final String? stockStatus;
  final String? backorders;
  final String? weight;
  final AdminDimensions? dimensions;
  final String? shippingClass;
  final int? menuOrder;
  final List<AdminMeta>? metaData;

  Map<String, Object?> sellableJson() => {
    'description': ?description,
    'sku': ?sku,
    'global_unique_id': ?globalUniqueId,
    'regular_price': ?regularPrice,
    'sale_price': ?salePrice,
    'date_on_sale_from': ?dateOnSaleFrom,
    'date_on_sale_from_gmt': ?dateOnSaleFromGmt,
    'date_on_sale_to': ?dateOnSaleTo,
    'date_on_sale_to_gmt': ?dateOnSaleToGmt,
    'status': ?status,
    'virtual': ?virtual,
    'downloadable': ?downloadable,
    'downloads': ?draftListJson(downloads),
    'download_limit': ?downloadLimit,
    'download_expiry': ?downloadExpiry,
    'tax_status': ?taxStatus,
    'tax_class': ?taxClass,
    'manage_stock': ?manageStock,
    'stock_quantity': ?stockQuantity,
    'stock_status': ?stockStatus,
    'backorders': ?backorders,
    'weight': ?weight,
    if (dimensions != null) 'dimensions': dimensions!.toJson(),
    'shipping_class': ?shippingClass,
    'menu_order': ?menuOrder,
    'meta_data': ?draftListJson(metaData),
  };
}
