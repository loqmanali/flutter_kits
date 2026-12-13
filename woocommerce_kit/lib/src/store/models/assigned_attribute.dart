import 'package:woocommerce_kit/src/core/json_read.dart';

/// An attribute of one product, with the options it offers.
/// https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/src/StoreApi/Schemas/V1/ProductSchema.php
class AssignedAttribute {
  AssignedAttribute.fromJson(JsonMap json)
    : id = json.optInt('id') ?? 0,
      name = json.text('name'),
      taxonomy = json.optString('taxonomy'),
      hasVariations = json.flag('has_variations'),
      terms = json.list('terms', AssignedTerm.fromJson);

  /// Zero for an attribute of this product only, which has no [taxonomy].
  final int id;
  final String name;

  /// Such as `pa_color`.
  final String? taxonomy;

  /// True when the shopper has to choose a term to buy.
  final bool hasVariations;
  final List<AssignedTerm> terms;
}

class AssignedTerm {
  AssignedTerm.fromJson(JsonMap json)
    : id = json.optInt('id') ?? 0,
      name = json.text('name'),
      slug = json.string('slug'),
      isDefault = json.flag('default');

  final int id;
  final String name;

  /// What a variation and `addCartItem` refer to the term by.
  final String slug;
  final bool isDefault;
}
