import 'package:woocommerce_kit/src/admin/models/admin_coupon_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_fee_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_line_item.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/admin/models/admin_shipping_line.dart';
import 'package:woocommerce_kit/src/admin/models/admin_tax_line.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';

class AdminOrder {
  AdminOrder.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      parentId = json.optInt('parent_id'),
      status = json.string('status'),
      currency = json.string('currency'),
      customerId = json.optInt('customer_id'),
      customerNote = json.text('customer_note'),
      billing = json.object('billing', WooAddress.fromJson),
      shipping = json.object('shipping', WooAddress.fromJson),
      paymentMethod = json.string('payment_method'),
      paymentMethodTitle = json.text('payment_method_title'),
      transactionId = json.string('transaction_id'),
      metaData = json.list('meta_data', AdminMeta.fromJson),
      lineItems = json.list('line_items', AdminLineItem.fromJson),
      shippingLines = json.list('shipping_lines', AdminShippingLine.fromJson),
      feeLines = json.list('fee_lines', AdminFeeLine.fromJson),
      couponLines = json.list('coupon_lines', AdminCouponLine.fromJson),
      number = json.string('number'),
      orderKey = json.string('order_key'),
      createdVia = json.optString('created_via'),
      version = json.optString('version'),
      dateCreated = json.optString('date_created'),
      dateCreatedGmt = json.optString('date_created_gmt'),
      dateModified = json.optString('date_modified'),
      dateModifiedGmt = json.optString('date_modified_gmt'),
      discountTotal = json.string('discount_total'),
      discountTax = json.string('discount_tax'),
      shippingTotal = json.string('shipping_total'),
      shippingTax = json.string('shipping_tax'),
      cartTax = json.string('cart_tax'),
      total = json.string('total'),
      totalTax = json.string('total_tax'),
      pricesIncludeTax = json.flag('prices_include_tax'),
      customerIpAddress = json.string('customer_ip_address'),
      customerUserAgent = json.string('customer_user_agent'),
      datePaid = json.optString('date_paid'),
      datePaidGmt = json.optString('date_paid_gmt'),
      dateCompleted = json.optString('date_completed'),
      dateCompletedGmt = json.optString('date_completed_gmt'),
      cartHash = json.string('cart_hash'),
      taxLines = json.list('tax_lines', AdminTaxLine.fromJson),
      refunds = json.list('refunds', AdminRefundSummary.fromJson),
      raw = json;

  final int id;
  final int? parentId;
  final String status;
  final String currency;
  final int? customerId;
  final String customerNote;
  final WooAddress? billing;
  final WooAddress? shipping;
  final String paymentMethod;
  final String paymentMethodTitle;
  final String transactionId;
  final List<AdminMeta> metaData;
  final List<AdminLineItem> lineItems;
  final List<AdminShippingLine> shippingLines;
  final List<AdminFeeLine> feeLines;
  final List<AdminCouponLine> couponLines;
  final String number;
  final String orderKey;
  final String? createdVia;
  final String? version;
  final String? dateCreated;
  final String? dateCreatedGmt;
  final String? dateModified;
  final String? dateModifiedGmt;
  final String discountTotal;
  final String discountTax;
  final String shippingTotal;
  final String shippingTax;
  final String cartTax;
  final String total;
  final String totalTax;
  final bool pricesIncludeTax;
  final String customerIpAddress;
  final String customerUserAgent;
  final String? datePaid;
  final String? datePaidGmt;
  final String? dateCompleted;
  final String? dateCompletedGmt;
  final String cartHash;
  final List<AdminTaxLine> taxLines;
  final List<AdminRefundSummary> refunds;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
