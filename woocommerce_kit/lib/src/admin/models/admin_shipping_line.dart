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
       taxes = const [],
       _remove = false;

  /// Takes the line [id] off the order in `updateOrder`; `shippingLines: []`
  /// removes nothing.
  const AdminShippingLine.remove(int this.id)
    : methodTitle = null,
      methodId = null,
      total = null,
      metaData = null,
      totalTax = null,
      taxes = const [],
      _remove = true;

  AdminShippingLine.fromJson(JsonMap json)
    : id = json.optInt('id'),
      methodTitle = json.optString('method_title'),
      methodId = json.optString('method_id'),
      total = json.optString('total'),
      metaData = json['meta_data'] == null
          ? null
          : json.list('meta_data', AdminMeta.fromJson),
      totalTax = json.optString('total_tax'),
      taxes = json.maps('taxes'),
      _remove = false;

  final bool _remove;
  final int? id;
  final String? methodTitle;
  final String? methodId;
  final String? total;
  final List<AdminMeta>? metaData;

  // Read-only: never sent.
  final String? totalTax;
  final List<JsonMap> taxes;

  @override
  Map<String, Object?> toJson() => _remove
      // A null method id is how the server is told to drop the line.
      ? {'id': id, 'method_id': null}
      : {
          'id': ?id,
          'method_title': ?methodTitle,
          'method_id': ?methodId,
          'total': ?total,
          'meta_data': ?draftListJson(metaData),
        };
}
