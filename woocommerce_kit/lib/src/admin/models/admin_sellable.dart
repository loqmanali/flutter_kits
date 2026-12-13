import 'package:woocommerce_kit/src/admin/models/admin_dimensions.dart';
import 'package:woocommerce_kit/src/admin/models/admin_download.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

/// What a product and a variation both have. Prices are the decimal strings
/// the store sent. [manageStock] is a bool, or `parent` on a variation.
abstract class AdminSellable {
  AdminSellable.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      description = json.optString('description'),
      sku = json.string('sku'),
      globalUniqueId = json.optString('global_unique_id'),
      regularPrice = json.string('regular_price'),
      salePrice = json.string('sale_price'),
      dateOnSaleFrom = json.optString('date_on_sale_from'),
      dateOnSaleFromGmt = json.optString('date_on_sale_from_gmt'),
      dateOnSaleTo = json.optString('date_on_sale_to'),
      dateOnSaleToGmt = json.optString('date_on_sale_to_gmt'),
      status = json.optString('status'),
      virtual = json.flag('virtual'),
      downloadable = json.flag('downloadable'),
      downloads = json.list('downloads', AdminDownload.fromJson),
      downloadLimit = json.optInt('download_limit'),
      downloadExpiry = json.optInt('download_expiry'),
      taxStatus = json.optString('tax_status'),
      taxClass = json.optString('tax_class'),
      manageStock = json['manage_stock'],
      stockQuantity = json.optInt('stock_quantity'),
      stockStatus = json.optString('stock_status'),
      backorders = json.optString('backorders'),
      weight = json.optString('weight'),
      dimensions = json.object('dimensions', AdminDimensions.fromJson),
      shippingClass = json.optString('shipping_class'),
      menuOrder = json.optInt('menu_order'),
      metaData = json.list('meta_data', AdminMeta.fromJson),
      permalink = json.optString('permalink'),
      dateCreated = json.optString('date_created'),
      dateCreatedGmt = json.optString('date_created_gmt'),
      dateModified = json.optString('date_modified'),
      dateModifiedGmt = json.optString('date_modified_gmt'),
      price = json.string('price'),
      onSale = json.flag('on_sale'),
      purchasable = json.flag('purchasable'),
      backordersAllowed = json.flag('backorders_allowed'),
      backordered = json.flag('backordered'),
      shippingClassId = json.optInt('shipping_class_id'),
      raw = json;

  final int id;
  final String? description;
  final String sku;
  final String? globalUniqueId;
  final String regularPrice;
  final String salePrice;
  final String? dateOnSaleFrom;
  final String? dateOnSaleFromGmt;
  final String? dateOnSaleTo;
  final String? dateOnSaleToGmt;
  final String? status;
  final bool virtual;
  final bool downloadable;
  final List<AdminDownload> downloads;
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
  final List<AdminMeta> metaData;
  final String? permalink;
  final String? dateCreated;
  final String? dateCreatedGmt;
  final String? dateModified;
  final String? dateModifiedGmt;
  final String price;
  final bool onSale;
  final bool purchasable;
  final bool backordersAllowed;
  final bool backordered;
  final int? shippingClassId;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
