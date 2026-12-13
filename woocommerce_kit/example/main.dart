import 'package:woocommerce_kit/store.dart';

/// `dart run example/main.dart https://your-store.example`: lists products and
/// shows the cart. Nothing is ordered.
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    print('Usage: dart run example/main.dart <store url>');
    return;
  }
  final store = WooStoreClient(baseUrl: args.first);
  try {
    final page = await store.products(const ProductQuery(perPage: 5));
    print('${page.total} products');
    for (final product in page.items) {
      print('  ${product.id} ${product.name} ${product.prices?.price ?? ''}');
    }
    final cart = await store.cart();
    print('Cart: ${cart.itemsCount} items');
  } on WooException catch (error) {
    print(error);
  }
}
