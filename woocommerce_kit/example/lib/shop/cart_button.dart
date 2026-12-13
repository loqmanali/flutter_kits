// spec: WOO-7, WOO-11
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shop/cart_screen.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';

class CartButton extends ConsumerWidget {
  const CartButton({super.key, required this.store});

  final WooStoreClient store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      cartProvider(store).select((cart) => cart.value?.itemsCount ?? 0),
    );
    return IconButton(
      tooltip: 'Cart',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart),
      ),
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => CartScreen(store: store))),
    );
  }
}
