// spec: WOO-7, WOO-11
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/busy_button.dart';
import 'package:woocommerce_kit_example/shared/run_action.dart';
import 'package:woocommerce_kit_example/shop/money_format.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';

/// Price, stock and the add button of one thing that can be bought.
class BuyBox extends ConsumerWidget {
  const BuyBox({
    super.key,
    required this.store,
    required this.product,
    this.variation = const {},
  });

  final WooStoreClient store;

  /// A simple product, or the fetched variation.
  final Product product;
  final Map<String, String> variation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canBuy = product.isPurchasable && product.isInStock;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatPrice(product.prices),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(product.isInStock ? 'In stock' : 'Out of stock'),
        const SizedBox(height: 12),
        BusyButton(
          label: 'Add to cart',
          onPressed: canBuy
              ? () => runAction(context, () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await ref
                      .read(cartProvider(store).notifier)
                      .add(
                        product.id,
                        // Some products are only sold in fours, for example.
                        quantity: product.addToCartLimits?.minimum ?? 1,
                        variation: variation,
                      );
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Added to the cart')),
                  );
                })
              : null,
        ),
      ],
    );
  }
}
