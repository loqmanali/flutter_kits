import 'package:woocommerce_kit/src/core/json_read.dart';

/// One variation of a variable product. Fetch it by [id] for its price and
/// stock.
///
/// To buy it, pass [id] to `addCartItem`. A null [VariationValue.value] means
/// "any": then also pass the chosen term, keyed by the matching attribute's
/// `taxonomy`, or its `name` when it has none.
/// https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/src/StoreApi/Schemas/V1/ProductSchema.php
class ProductVariation {
  ProductVariation.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      attributes = json.list('attributes', VariationValue.fromJson);

  final int id;
  final List<VariationValue> attributes;
}

class VariationValue {
  VariationValue.fromJson(JsonMap json)
    : name = json.text('name'),
      value = json.optString('value');

  /// The `name` of the attribute in `Product.attributes`.
  final String name;

  /// A term's `slug`, or null when any term fits.
  final String? value;
}
