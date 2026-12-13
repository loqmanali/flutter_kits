import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';

/// A coupon applied to a cart or an order.
class AppliedCoupon {
  AppliedCoupon._(JsonMap json, JsonMap totals, this.currency)
    : code = json.string('code'),
      discountType = json.string('discount_type'),
      totalDiscount = Money.read(totals, 'total_discount', currency),
      totalDiscountTax = Money.read(totals, 'total_discount_tax', currency);

  factory AppliedCoupon.fromJson(JsonMap json) {
    final totals = json.mapOrEmpty('totals');
    return AppliedCoupon._(json, totals, Currency.fromJson(totals));
  }

  final String code;

  /// Empty on orders.
  final String discountType;
  final Currency currency;
  final Money? totalDiscount;
  final Money? totalDiscountTax;
}
