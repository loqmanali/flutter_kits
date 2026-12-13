// spec: WOO-7, WOO-13
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/async_view.dart';
import 'package:woocommerce_kit_example/shared/fields_form.dart';
import 'package:woocommerce_kit_example/shared/run_action.dart';
import 'package:woocommerce_kit_example/shop/cart_totals.dart';
import 'package:woocommerce_kit_example/shop/order_placed_screen.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';

/// Cash on delivery: the only method that needs nothing from a gateway.
class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key, required this.store});

  final WooStoreClient store;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Checkout')),
    body: AsyncView(
      value: ref.watch(cartProvider(store)),
      onRetry: () => ref.invalidate(cartProvider(store)),
      builder: (cart) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CartTotals(totals: cart.totals),
            if (cart.paymentMethods.contains('cod'))
              FieldsForm(
                fields: const [
                  Field('first', 'First name'),
                  Field('last', 'Last name'),
                  Field('email', 'Email', keyboard: TextInputType.emailAddress),
                  Field('phone', 'Phone', keyboard: TextInputType.phone),
                  Field('address', 'Address'),
                  Field('city', 'City'),
                  Field('state', 'State code', optional: true),
                  Field('postcode', 'Postcode', optional: true),
                  Field('country', 'Country code, such as US'),
                ],
                submitLabel: 'Place order (cash on delivery)',
                onSubmit: (values) => runAction(
                  context,
                  () => _place(context, ref, cart, values),
                ),
              )
            else
              const Text('This store does not offer cash on delivery here.'),
          ],
        ),
      ),
    ),
  );

  Future<void> _place(
    BuildContext context,
    WidgetRef ref,
    Cart cart,
    Map<String, String> values,
  ) async {
    WooAddress address({String? email}) => WooAddress(
      firstName: values['first'],
      lastName: values['last'],
      address1: values['address'],
      city: values['city'],
      state: values['state'],
      postcode: values['postcode'],
      country: values['country']!.toUpperCase(),
      phone: values['phone'],
      email: email,
    );
    final navigator = Navigator.of(context);
    final container = ProviderScope.containerOf(context);
    try {
      final placed = await store.placeOrder(
        billingAddress: address(email: values['email']),
        shippingAddress: address(),
        paymentMethod: 'cod',
        // The total the shopper saw: a different one is not charged.
        expectedTotal: cart.totals?.totalPrice,
      );
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderPlacedScreen(checkout: placed),
        ),
      );
      // The store has emptied the cart.
      container.invalidate(cartProvider(store));
    } on WooConflictException catch (error) {
      // The answer holds the new cart, so the new total is shown at once.
      final fresh = error.cart;
      if (fresh == null) {
        container.invalidate(cartProvider(store));
      } else {
        container.read(cartProvider(store).notifier).show(fresh);
      }
      rethrow;
    }
  }
}
