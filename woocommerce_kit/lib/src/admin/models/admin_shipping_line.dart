import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminShippingLine implements AdminDraft {
  const AdminShippingLine({
    this.id,
    this.methodTitle,
    this.methodId,
    this.total,
    this.metaData,
  }) : totalTax = null,
       taxes = const [];

  AdminShippingLine.fromJson(JsonMap json)
    : id = json.optInt('id'),
      methodTitle = json.optString('method_title'),
      methodId = json.optString('method_id'),
      total = json.optString('total'),
      metaData = json['meta_data'] == null
          ? null
          : json.list('meta_data', AdminMeta.fromJson),
      totalTax = json.optString('total_tax'),
      taxes = json.maps('taxes');

  final int? id;
  final String? methodTitle;
  final String? methodId;
  final String? total;
  final List<AdminMeta>? metaData;

  // Read-only: never sent.
  final String? totalTax;
  final List<JsonMap> taxes;

  @override
  Map<String, Object?> toJson() => {
    'id': ?id,
    'method_title': ?methodTitle,
    'method_id': ?methodId,
    'total': ?total,
    'meta_data': ?draftListJson(metaData),
  };
}
