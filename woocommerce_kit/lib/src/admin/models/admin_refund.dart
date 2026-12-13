import 'package:woocommerce_kit/src/admin/models/admin_fee_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_line_item.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/admin/models/admin_shipping_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_tax_line.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminRefund {
  AdminRefund.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      amount = json.string('amount'),
      reason = json.text('reason'),
      refundedBy = json.optInt('refunded_by'),
      refundedPayment = json.flag('refunded_payment'),
      dateCreated = json.optString('date_created'),
      dateCreatedGmt = json.optString('date_created_gmt'),
      metaData = json.list('meta_data', AdminMeta.fromJson),
      lineItems = json.list('line_items', AdminLineItem.fromJson),
      taxLines = json.list('tax_lines', AdminTaxLine.fromJson),
      shippingLines = json.list('shipping_lines', AdminShippingLine.fromJson),
      feeLines = json.list('fee_lines', AdminFeeLine.fromJson),
      raw = json;

  final int id;
  final String amount;
  final String reason;
  final int? refundedBy;
  final bool refundedPayment;
  final String? dateCreated;
  final String? dateCreatedGmt;
  final List<AdminMeta> metaData;
  final List<AdminLineItem> lineItems;
  final List<AdminTaxLine> taxLines;
  final List<AdminShippingLine> shippingLines;
  final List<AdminFeeLine> feeLines;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
