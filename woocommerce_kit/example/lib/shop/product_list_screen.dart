// spec: WOO-7, WOO-10
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/paged_list.dart';
import 'package:woocommerce_kit_example/shop/cart_button.dart';
import 'package:woocommerce_kit_example/shop/money_format.dart';
import 'package:woocommerce_kit_example/shop/product_screen.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key, required this.store});

  final WooStoreClient store;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Products'),
      actions: [CartButton(store: store)],
    ),
    body: PagedList<Product>(
      value: ref.watch(productsProvider(store)),
      onRetry: () => ref.invalidate(productsProvider(store)),
      onMore: () => ref.read(productsProvider(store).notifier).loadMore(),
      emptyText: 'No products',
      itemBuilder: (product) => ListTile(
        leading: product.images.isEmpty
            ? const Icon(Icons.image_not_supported)
            : Image.network(
                product.images.first.thumbnail,
                width: 56,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
              ),
        title: Text(product.name),
        subtitle: Text(formatPrice(product.prices)),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductScreen(store: store, product: product),
          ),
        ),
      ),
    ),
  );
}
