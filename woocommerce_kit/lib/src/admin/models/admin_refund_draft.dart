import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_fee_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/admin/models/admin_shipping_line.dart';

/// A new refund.
///
/// [apiRefund] defaults to true on the server: the payment gateway is then asked
/// to pay the money back. Stores below WooCommerce 11.1.0 silently drop
/// [computeTotals]: with quantities alone, 10.6.1 creates a refund of no money,
/// whose `amount` is empty.
class AdminRefundDraft implements AdminDraft {
  const AdminRefundDraft({
    this.amount,
    this.reason,
    this.refundedBy,
    this.metaData,
    this.lineItems,
    this.shippingLines,
    this.feeLines,
    this.apiRefund,
    this.apiRestock,
    this.computeTotals,
  });

  /// Takes precedence over the line totals.
  final String? amount;
  final String? reason;
  final int? refundedBy;
  final List<AdminMeta>? metaData;
  final List<AdminRefundLine>? lineItems;
  final List<AdminShippingLine>? shippingLines;
  final List<AdminFeeLine>? feeLines;
  final bool? apiRefund;
  final bool? apiRestock;
  final bool? computeTotals;

  @override
  Map<String, Object?> toJson() => {
    'amount': ?amount,
    'reason': ?reason,
    'refunded_by': ?refundedBy,
    'meta_data': ?draftListJson(metaData),
    'line_items': ?draftListJson(lineItems),
    'shipping_lines': ?draftListJson(shippingLines),
    'fee_lines': ?draftListJson(feeLines),
    'api_refund': ?apiRefund,
    'api_restock': ?apiRestock,
    'compute_totals': ?computeTotals,
  };
}

/// What to refund of one order line. Amounts are decimal strings.
class AdminRefundLine implements AdminDraft {
  const AdminRefundLine({
    required this.id,
    this.quantity,
    this.refundTotal,
    this.refundTax,
  });

  /// The id of the line item in the order.
  final int id;
  final int? quantity;
  final String? refundTotal;
  final List<AdminRefundTax>? refundTax;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'quantity': ?quantity,
    'refund_total': ?refundTotal,
    'refund_tax': ?draftListJson(refundTax),
  };
}

class AdminRefundTax implements AdminDraft {
  const AdminRefundTax({required this.id, required this.refundTotal});

  /// The id of the tax rate.
  final int id;
  final String refundTotal;

  @override
  Map<String, Object?> toJson() => {'id': id, 'refund_total': refundTotal};
}
