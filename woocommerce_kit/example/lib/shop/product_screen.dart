// spec: WOO-7, WOO-10, WOO-11
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/async_view.dart';
import 'package:woocommerce_kit_example/shop/buy_box.dart';
import 'package:woocommerce_kit_example/shop/cart_button.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';
import 'package:woocommerce_kit_example/shop/variation_match.dart';
import 'package:woocommerce_kit_example/shop/variation_picker.dart';

/// `description` is HTML: a real app renders it with an HTML widget, so it is
/// left out here.
class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.store, required this.product});

  final WooStoreClient store;
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(chosenTermsProvider(product));
    final variation = matchVariation(product, chosen);
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [CartButton(store: store)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          VariationPicker(product: product),
          if (product.type != 'variable')
            BuyBox(store: store, product: product)
          else if (variation != null)
            AsyncView(
              value: ref.watch(variationProvider((store, variation.id))),
              onRetry: () =>
                  ref.invalidate(variationProvider((store, variation.id))),
              builder: (sold) => BuyBox(
                store: store,
                product: sold,
                variation: cartVariation(product, chosen),
              ),
            )
          else
            Text(
              chosen.length < choicesOf(product).length
                  ? 'Choose the options'
                  : 'This combination is not sold',
            ),
        ],
      ),
    );
  }
}
