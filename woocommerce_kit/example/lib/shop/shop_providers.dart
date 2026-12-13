// spec: WOO-7, WOO-10, WOO-11
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/paged_notifier.dart';

// Each provider is keyed by the client, so two stores never share data.

final productsProvider = AsyncNotifierProvider.autoDispose
    .family<PagedNotifier<Product>, Paged<Product>, WooStoreClient>(
      (store) => PagedNotifier(
        (page) => store.products(ProductQuery(page: page, perPage: 20)),
      ),
    );

/// A variation is a product of its own, with its price and stock.
final variationProvider = FutureProvider.autoDispose
    .family<Product, (WooStoreClient, int)>(
      (ref, key) => key.$1.product(key.$2),
    );

final cartProvider = AsyncNotifierProvider.autoDispose
    .family<CartNotifier, Cart, WooStoreClient>(CartNotifier.new);

/// The server owns the cart: every call answers with the whole new one.
class CartNotifier extends AsyncNotifier<Cart> {
  CartNotifier(this._store);

  final WooStoreClient _store;

  @override
  Future<Cart> build() => _store.cart();

  Future<void> add(
    int id, {
    required int quantity,
    Map<String, String> variation = const {},
  }) => _change(
    () => _store.addCartItem(id, quantity: quantity, variation: variation),
  );

  Future<void> setQuantity(String key, int quantity) =>
      _change(() => _store.updateCartItem(key, quantity: quantity));

  Future<void> remove(String key) => _change(() => _store.removeCartItem(key));

  Future<void> applyCoupon(String code) =>
      _change(() => _store.applyCoupon(code));

  Future<void> removeCoupon(String code) =>
      _change(() => _store.removeCoupon(code));

  /// Shows a cart received some other way, such as with a conflict.
  void show(Cart cart) => state = AsyncData(cart);

  /// A failed change throws and leaves the cart on screen as it was.
  Future<void> _change(Future<Cart> Function() call) async {
    if (state.hasError) ref.invalidateSelf();
    // The first cart call brings the token: without this wait, a second call
    // would open a second cart.
    await future;
    final cart = await call();
    if (ref.mounted) show(cart);
  }
}
