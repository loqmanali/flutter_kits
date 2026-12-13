import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';

/// The `prices` of a product or a cart line.
/// https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/src/StoreApi/Schemas/V1/ProductSchema.php
class ProductPrices {
  ProductPrices._(JsonMap json, this.currency)
    : price = Money.read(json, 'price', currency),
      regularPrice = Money.read(json, 'regular_price', currency),
      salePrice = Money.read(json, 'sale_price', currency),
      priceRange = json.object(
        'price_range',
        (range) => ProductPriceRange._(range, currency),
      );

  factory ProductPrices.fromJson(JsonMap json) =>
      ProductPrices._(json, Currency.fromJson(json));

  final Currency currency;
  final Money? price;
  final Money? regularPrice;
  final Money? salePrice;

  /// Sent for variable and grouped products whose prices differ.
  final ProductPriceRange? priceRange;
}

class ProductPriceRange {
  ProductPriceRange._(JsonMap json, Currency currency)
    : min = Money.read(json, 'min_amount', currency),
      max = Money.read(json, 'max_amount', currency);

  final Money? min;
  final Money? max;
}
