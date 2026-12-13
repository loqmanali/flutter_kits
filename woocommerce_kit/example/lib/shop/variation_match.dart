// spec: WOO-7, WOO-10
import 'package:woocommerce_kit/store.dart';

/// The attributes the shopper has to choose before buying.
List<AssignedAttribute> choicesOf(Product product) => [
  for (final attribute in product.attributes)
    if (attribute.hasVariations) attribute,
];

/// The variation for [chosen] (attribute name to term slug), or null while the
/// choice is incomplete or the combination is not sold.
ProductVariation? matchVariation(Product product, Map<String, String> chosen) {
  if (choicesOf(product).any((a) => !chosen.containsKey(a.name))) return null;
  for (final variation in product.variations) {
    // A null value means "any term".
    final fits = variation.attributes.every(
      (v) => v.value == null || v.value == chosen[v.name],
    );
    if (fits) return variation;
  }
  return null;
}

/// What `addCartItem` wants: the taxonomy, or the name when there is none.
Map<String, String> cartVariation(
  Product product,
  Map<String, String> chosen,
) => {
  for (final attribute in choicesOf(product))
    attribute.taxonomy ?? attribute.name: chosen[attribute.name]!,
};
