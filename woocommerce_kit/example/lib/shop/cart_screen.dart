// spec: WOO-7, WOO-11
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/async_view.dart';
import 'package:woocommerce_kit_example/shared/fields_form.dart';
import 'package:woocommerce_kit_example/shared/run_action.dart';
import 'package:woocommerce_kit_example/shop/cart_line.dart';
import 'package:woocommerce_kit_example/shop/cart_totals.dart';
import 'package:woocommerce_kit_example/shop/checkout_screen.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key, required this.store});

  final WooStoreClient store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider(store).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: AsyncView(
        value: ref.watch(cartProvider(store)),
        onRetry: () => ref.invalidate(cartProvider(store)),
        builder: (cart) => cart.items.isEmpty
            ? const Center(child: Text('Your cart is empty'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in cart.items)
                      CartLine(
                        key: ValueKey(item.key),
                        store: store,
                        item: item,
                      ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final coupon in cart.coupons)
                          InputChip(
                            label: Text(coupon.code),
                            onDeleted: () => runAction(
                              context,
                              () => notifier.removeCoupon(coupon.code),
                            ),
                          ),
                      ],
                    ),
                    FieldsForm(
                      fields: const [Field('code', 'Coupon code')],
                      submitLabel: 'Apply coupon',
                      onSubmit: (values) => runAction(
                        context,
                        () => notifier.applyCoupon(values['code']!),
                      ),
                    ),
                    CartTotals(totals: cart.totals),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CheckoutScreen(store: store),
                        ),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
