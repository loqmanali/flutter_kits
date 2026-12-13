// spec: WOO-7, WOO-14
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shop/money_format.dart';

/// The store computes every amount: the app only shows them.
class CartTotals extends StatelessWidget {
  const CartTotals({super.key, required this.totals});

  final Totals? totals;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      children: [
        for (final (label, amount) in [
          ('Items', totals?.totalItems),
          ('Discount', totals?.totalDiscount),
          ('Shipping', totals?.totalShipping),
          ('Tax', totals?.totalTax),
          ('Total', totals?.totalPrice),
        ])
          // Null until the store has calculated it.
          if (amount != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(label), Text(formatMoney(amount))],
            ),
      ],
    ),
  );
}
