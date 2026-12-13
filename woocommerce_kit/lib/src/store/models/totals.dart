import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';

/// The totals of a cart or an order. An amount is null when the API sends none,
/// for example shipping before it is calculated.
class Totals {
  Totals.fromJson(JsonMap json, this.currency)
    : subtotal = Money.read(json, 'subtotal', currency),
      totalItems = Money.read(json, 'total_items', currency),
      totalItemsTax = Money.read(json, 'total_items_tax', currency),
      totalFees = Money.read(json, 'total_fees', currency),
      totalFeesTax = Money.read(json, 'total_fees_tax', currency),
      totalDiscount = Money.read(json, 'total_discount', currency),
      totalDiscountTax = Money.read(json, 'total_discount_tax', currency),
      totalShipping = Money.read(json, 'total_shipping', currency),
      totalShippingTax = Money.read(json, 'total_shipping_tax', currency),
      totalPrice = Money.read(json, 'total_price', currency),
      totalTax = Money.read(json, 'total_tax', currency),
      totalRefund = Money.read(json, 'total_refund', currency),
      taxLines = json.list(
        'tax_lines',
        (line) => TaxLine.fromJson(line, currency),
      );

  final Currency currency;

  /// Orders only, as is [totalRefund].
  final Money? subtotal;
  final Money? totalItems;
  final Money? totalItemsTax;
  final Money? totalFees;
  final Money? totalFeesTax;
  final Money? totalDiscount;
  final Money? totalDiscountTax;
  final Money? totalShipping;
  final Money? totalShippingTax;
  final Money? totalPrice;
  final Money? totalTax;
  final Money? totalRefund;
  final List<TaxLine> taxLines;
}

class TaxLine {
  TaxLine.fromJson(JsonMap json, Currency currency)
    : name = json.text('name'),
      price = Money.read(json, 'price', currency),
      rate = json.string('rate');

  final String name;
  final Money? price;

  /// As written, such as `10%`.
  final String rate;
}
