// spec: WOO-7, WOO-10
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shop/variation_match.dart';

/// Attribute name to chosen term slug, starting from the store's defaults.
final chosenTermsProvider = NotifierProvider.autoDispose
    .family<ChosenTerms, Map<String, String>, Product>(ChosenTerms.new);

class ChosenTerms extends Notifier<Map<String, String>> {
  ChosenTerms(this._product);

  final Product _product;

  @override
  Map<String, String> build() => {
    for (final attribute in choicesOf(_product))
      for (final term in attribute.terms)
        if (term.isDefault) attribute.name: term.slug,
  };

  void choose(String attribute, String slug) =>
      state = {...state, attribute: slug};
}

class VariationPicker extends ConsumerWidget {
  const VariationPicker({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(chosenTermsProvider(product));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final attribute in choicesOf(product)) ...[
          Text(attribute.name),
          Wrap(
            spacing: 8,
            children: [
              for (final term in attribute.terms)
                ChoiceChip(
                  label: Text(term.name),
                  selected: chosen[attribute.name] == term.slug,
                  onSelected: (_) => ref
                      .read(chosenTermsProvider(product).notifier)
                      .choose(attribute.name, term.slug),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
