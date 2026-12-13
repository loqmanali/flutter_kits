import 'package:woocommerce_kit/src/admin/models/admin_coupon_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_fee_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_line_item.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/admin/models/admin_shipping_line.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';

/// [createdVia] can only be set on creation. [setPaid] marks the order paid and
/// reduces stock; the gateway decides the status (`processing`, or `completed`
/// for cash on delivery).
///
/// [couponLines] replaces the coupons, so `[]` removes them. The other line lists
/// only add and change: see `AdminLineItem`, `AdminFeeLine.remove` and
/// `AdminShippingLine.remove`.
class AdminOrderDraft implements AdminDraft {
  const AdminOrderDraft({
    this.parentId,
    this.status,
    this.currency,
    this.customerId,
    this.customerNote,
    this.billing,
    this.shipping,
    this.paymentMethod,
    this.paymentMethodTitle,
    this.transactionId,
    this.metaData,
    this.lineItems,
    this.shippingLines,
    this.feeLines,
    this.couponLines,
    this.createdVia,
    this.setPaid,
  });

  final int? parentId;
  final String? status;
  final String? currency;
  final int? customerId;
  final String? customerNote;
  final WooAddress? billing;
  final WooAddress? shipping;
  final String? paymentMethod;
  final String? paymentMethodTitle;
  final String? transactionId;
  final List<AdminMeta>? metaData;
  final List<AdminLineItem>? lineItems;
  final List<AdminShippingLine>? shippingLines;
  final List<AdminFeeLine>? feeLines;
  final List<AdminCouponLine>? couponLines;
  final String? createdVia;
  final bool? setPaid;

  @override
  Map<String, Object?> toJson() => {
    'parent_id': ?parentId,
    'status': ?status,
    'currency': ?currency,
    'customer_id': ?customerId,
    'customer_note': ?customerNote,
    if (billing != null) 'billing': billing!.toJson(),
    if (shipping != null) 'shipping': shipping!.toJson(),
    'payment_method': ?paymentMethod,
    'payment_method_title': ?paymentMethodTitle,
    'transaction_id': ?transactionId,
    'meta_data': ?draftListJson(metaData),
    'line_items': ?draftListJson(lineItems),
    'shipping_lines': ?draftListJson(shippingLines),
    'fee_lines': ?draftListJson(feeLines),
    'coupon_lines': ?draftListJson(couponLines),
    'created_via': ?createdVia,
    'set_paid': ?setPaid,
  };
}
