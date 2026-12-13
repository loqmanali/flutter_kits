import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/cart_item.dart';
import 'package:woocommerce_kit/src/store/models/coupon.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';
import 'package:woocommerce_kit/src/store/models/shipping.dart';
import 'package:woocommerce_kit/src/store/models/totals.dart';

/// Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/cart.md
class Cart {
  Cart.fromJson(JsonMap json)
    : items = json.list('items', CartItem.fromJson),
      coupons = json.list('coupons', AppliedCoupon.fromJson),
      fees = json.maps('fees'),
      totals = json.object(
        'totals',
        (totals) => Totals.fromJson(totals, Currency.fromJson(totals)),
      ),
      shippingAddress = json.object('shipping_address', WooAddress.fromJson),
      billingAddress = json.object('billing_address', WooAddress.fromJson),
      needsPayment = json.flag('needs_payment'),
      needsShipping = json.flag('needs_shipping'),
      paymentRequirements = json.strings('payment_requirements'),
      hasCalculatedShipping = json.flag('has_calculated_shipping'),
      shippingPackages = json.list('shipping_rates', ShippingPackage.fromJson),
      itemsCount = json.optInt('items_count') ?? 0,
      itemsWeight = num.tryParse(json.string('items_weight')) ?? 0,
      crossSells = json.maps('cross_sells'),
      errors = json.maps('errors'),
      paymentMethods = json.strings('payment_methods'),
      extensions = json.mapOrEmpty('extensions');

  final List<CartItem> items;
  final List<AppliedCoupon> coupons;

  /// Raw, as are [crossSells] and [errors]: the documentation shows them empty.
  final List<Map<String, Object?>> fees;
  final Totals? totals;
  final WooAddress? shippingAddress;
  final WooAddress? billingAddress;
  final bool needsPayment;
  final bool needsShipping;
  final List<String> paymentRequirements;
  final bool hasCalculatedShipping;
  final List<ShippingPackage> shippingPackages;
  final int itemsCount;
  final num itemsWeight;
  final List<Map<String, Object?>> crossSells;
  final List<Map<String, Object?>> errors;
  final List<String> paymentMethods;
  final Map<String, Object?> extensions;
}
