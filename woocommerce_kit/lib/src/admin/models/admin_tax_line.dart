import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminTaxLine {
  AdminTaxLine.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      rateId = json.optInt('rate_id'),
      rateCode = json.string('rate_code'),
      label = json.string('label'),
      compound = json.flag('compound'),
      taxTotal = json.string('tax_total'),
      shippingTaxTotal = json.string('shipping_tax_total'),
      metaData = json.list('meta_data', AdminMeta.fromJson),
      raw = json;

  final int id;
  final int? rateId;
  final String rateCode;
  final String label;
  final bool compound;
  final String taxTotal;
  final String shippingTaxTotal;
  final List<AdminMeta> metaData;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}

/// A refund as an order lists it.
class AdminRefundSummary {
  AdminRefundSummary.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      reason = json.text('reason'),
      total = json.string('total'),
      raw = json;

  final int id;
  final String reason;
  final String total;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
