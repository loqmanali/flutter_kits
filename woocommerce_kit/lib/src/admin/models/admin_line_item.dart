import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

/// To take a line off an order send its [id] with a [quantity] of 0.
class AdminLineItem implements AdminDraft {
  const AdminLineItem({
    this.id,
    this.name,
    this.productId,
    this.variationId,
    this.quantity,
    this.taxClass,
    this.subtotal,
    this.total,
    this.metaData,
  }) : subtotalTax = null,
       totalTax = null,
       sku = null,
       price = null,
       taxes = const [];

  AdminLineItem.fromJson(JsonMap json)
    : id = json.optInt('id'),
      name = json.optString('name'),
      productId = json.optInt('product_id'),
      variationId = json.optInt('variation_id'),
      quantity = json.optInt('quantity'),
      taxClass = json.optString('tax_class'),
      subtotal = json.optString('subtotal'),
      total = json.optString('total'),
      metaData = json['meta_data'] == null
          ? null
          : json.list('meta_data', AdminMeta.fromJson),
      subtotalTax = json.optString('subtotal_tax'),
      totalTax = json.optString('total_tax'),
      sku = json.optString('sku'),
      price = json.optString('price'),
      taxes = json.maps('taxes');

  final int? id;
  final String? name;
  final int? productId;
  final int? variationId;
  final int? quantity;
  final String? taxClass;
  final String? subtotal;
  final String? total;
  final List<AdminMeta>? metaData;

  // Read-only: never sent.
  final String? subtotalTax;
  final String? totalTax;
  final String? sku;
  final String? price;
  final List<JsonMap> taxes;

  @override
  Map<String, Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'product_id': ?productId,
    'variation_id': ?variationId,
    'quantity': ?quantity,
    'tax_class': ?taxClass,
    'subtotal': ?subtotal,
    'total': ?total,
    'meta_data': ?draftListJson(metaData),
  };
}
