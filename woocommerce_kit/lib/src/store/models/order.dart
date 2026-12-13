import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/cart_item.dart';
import 'package:woocommerce_kit/src/store/models/coupon.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';
import 'package:woocommerce_kit/src/store/models/totals.dart';

/// Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/order.md
/// The currency fields of [totals], which that page's example leaves out, are
/// in
/// https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/src/StoreApi/Schemas/V1/OrderSchema.php
class Order {
  Order.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      status = json.string('status'),
      coupons = json.list('coupons', AppliedCoupon.fromJson),
      shippingAddress = json.object('shipping_address', WooAddress.fromJson),
      billingAddress = json.object('billing_address', WooAddress.fromJson),
      items = json.list('items', CartItem.fromJson),
      needsPayment = json.flag('needs_payment'),
      needsShipping = json.flag('needs_shipping'),
      totals = json.object(
        'totals',
        (totals) => Totals.fromJson(totals, Currency.fromJson(totals)),
      ),
      errors = json.maps('errors'),
      paymentRequirements = json.strings('payment_requirements');

  final int id;
  final String status;
  final List<AppliedCoupon> coupons;
  final WooAddress? shippingAddress;
  final WooAddress? billingAddress;
  final List<CartItem> items;
  final bool needsPayment;
  final bool needsShipping;
  final Totals? totals;
  final List<Map<String, Object?>> errors;
  final List<String> paymentRequirements;
}
