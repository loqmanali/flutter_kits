import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminFeeLine implements AdminDraft {
  const AdminFeeLine({
    this.id,
    this.name,
    this.taxClass,
    this.taxStatus,
    this.total,
    this.metaData,
  }) : totalTax = null,
       taxes = const [];

  AdminFeeLine.fromJson(JsonMap json)
    : id = json.optInt('id'),
      name = json.optString('name'),
      taxClass = json.optString('tax_class'),
      taxStatus = json.optString('tax_status'),
      total = json.optString('total'),
      metaData = json['meta_data'] == null
          ? null
          : json.list('meta_data', AdminMeta.fromJson),
      totalTax = json.optString('total_tax'),
      taxes = json.maps('taxes');

  final int? id;
  final String? name;
  final String? taxClass;
  final String? taxStatus;
  final String? total;
  final List<AdminMeta>? metaData;

  // Read-only: never sent.
  final String? totalTax;
  final List<JsonMap> taxes;

  @override
  Map<String, Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'tax_class': ?taxClass,
    'tax_status': ?taxStatus,
    'total': ?total,
    'meta_data': ?draftListJson(metaData),
  };
}
