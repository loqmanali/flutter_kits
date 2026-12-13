import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';
import 'package:woocommerce_kit/src/store/models/product_image.dart';
import 'package:woocommerce_kit/src/store/models/product_prices.dart';

/// A line of a cart or an order. Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/cart.md
/// and, for the entries of [variation],
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/cart-items.md
class CartItem {
  CartItem.fromJson(JsonMap json)
    : key = json.string('key'),
      parentItemKey = json.optString('parent_item_key'),
      id = json.reqInt('id'),
      quantity = json.reqInt('quantity'),
      quantityLimits = json.object('quantity_limits', QuantityLimits.fromJson),
      name = json.text('name'),
      shortDescription = json.string('short_description'),
      description = json.string('description'),
      sku = json.string('sku'),
      lowStockRemaining = json.optInt('low_stock_remaining'),
      backordersAllowed = json.flag('backorders_allowed'),
      showBackorderBadge = json.flag('show_backorder_badge'),
      soldIndividually = json.flag('sold_individually'),
      permalink = json.string('permalink'),
      images = json.list('images', ProductImage.fromJson),
      variation = json.list('variation', VariationAttribute.fromJson),
      // A cart sends a list, an order an object keyed by meta id.
      itemData = switch (json['item_data']) {
        final JsonMap byId => [
          for (final entry in byId.values)
            asJsonMap(entry, 'an entry of "item_data"'),
        ],
        _ => json.maps('item_data'),
      },
      prices = json.object('prices', ProductPrices.fromJson),
      totals = json.object('totals', LineTotals.fromJson),
      catalogVisibility = json.string('catalog_visibility'),
      extensions = json.mapOrEmpty('extensions');

  /// Identifies the line in `updateCartItem` and `removeCartItem`.
  final String key;
  final String? parentItemKey;
  final int id;
  final int quantity;
  final QuantityLimits? quantityLimits;
  final String name;

  /// HTML, as is [description].
  final String shortDescription;
  final String description;
  final String sku;
  final int? lowStockRemaining;
  final bool backordersAllowed;
  final bool showBackorderBadge;
  final bool soldIndividually;
  final String permalink;
  final List<ProductImage> images;
  final List<VariationAttribute> variation;

  /// Raw: carts and orders use different keys, and extensions add more.
  final List<Map<String, Object?>> itemData;
  final ProductPrices? prices;
  final LineTotals? totals;
  final String catalogVisibility;
  final Map<String, Object?> extensions;
}

class QuantityLimits {
  QuantityLimits.fromJson(JsonMap json)
    : minimum = json.optInt('minimum') ?? 1,
      maximum = json.optInt('maximum'),
      multipleOf = json.optInt('multiple_of') ?? 1,
      // Only cart lines send it.
      editable = json['editable'] != false;

  final int minimum;
  final int? maximum;
  final int multipleOf;
  final bool editable;
}

class VariationAttribute {
  VariationAttribute.fromJson(JsonMap json)
    : rawAttribute = json.string('raw_attribute'),
      attribute = json.text('attribute'),
      value = json.text('value');

  final String rawAttribute;
  final String attribute;
  final String value;
}

class LineTotals {
  LineTotals._(JsonMap json, this.currency)
    : subtotal = Money.read(json, 'line_subtotal', currency),
      subtotalTax = Money.read(json, 'line_subtotal_tax', currency),
      total = Money.read(json, 'line_total', currency),
      totalTax = Money.read(json, 'line_total_tax', currency);

  factory LineTotals.fromJson(JsonMap json) =>
      LineTotals._(json, Currency.fromJson(json));

  final Currency currency;
  final Money? subtotal;
  final Money? subtotalTax;
  final Money? total;
  final Money? totalTax;
}
