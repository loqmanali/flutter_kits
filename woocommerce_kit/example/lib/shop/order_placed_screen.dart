// spec: WOO-7, WOO-13
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';

/// `checkout.orderKey` is a secret (it reads and pays a guest order): a real app
/// stores it securely to call `store.order` later, and never shows or logs it.
class OrderPlacedScreen extends StatelessWidget {
  const OrderPlacedScreen({super.key, required this.checkout});

  final Checkout checkout;

  @override
  Widget build(BuildContext context) {
    final redirect = checkout.paymentResult?.redirectUrl ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Order placed')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Order ${checkout.orderNumber ?? checkout.orderId}'),
            Text('Status: ${checkout.status}'),
            // Online gateways finish there; cash on delivery only confirms.
            if (redirect.isNotEmpty) SelectableText(redirect),
          ],
        ),
      ),
    );
  }
}
