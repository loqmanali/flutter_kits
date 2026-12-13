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
       taxes = const [],
       _remove = false;

  /// Takes the line [id] off the order in `updateOrder`; `feeLines: []` removes
  /// nothing.
  const AdminFeeLine.remove(int this.id)
    : name = null,
      taxClass = null,
      taxStatus = null,
      total = null,
      metaData = null,
      totalTax = null,
      taxes = const [],
      _remove = true;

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
      taxes = json.maps('taxes'),
      _remove = false;

  final bool _remove;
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
  Map<String, Object?> toJson() => _remove
      // A null name is how the server is told to drop the line.
      ? {'id': id, 'name': null}
      : {
          'id': ?id,
          'name': ?name,
          'tax_class': ?taxClass,
          'tax_status': ?taxStatus,
          'total': ?total,
          'meta_data': ?draftListJson(metaData),
        };
}
