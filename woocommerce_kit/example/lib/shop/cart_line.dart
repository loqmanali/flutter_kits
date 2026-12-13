// spec: WOO-7, WOO-11
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/run_action.dart';
import 'package:woocommerce_kit_example/shop/money_format.dart';
import 'package:woocommerce_kit_example/shop/shop_providers.dart';

class CartLine extends ConsumerWidget {
  const CartLine({super.key, required this.store, required this.item});

  final WooStoreClient store;
  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider(store).notifier);
    final limits = item.quantityLimits;
    final step = limits?.multipleOf ?? 1;
    final editable = limits?.editable ?? true;
    final less = item.quantity - step;
    final more = item.quantity + step;
    VoidCallback? change(bool allowed, int quantity) => editable && allowed
        ? () => runAction(context, () => cart.setQuantity(item.key, quantity))
        : null;

    return ListTile(
      title: Text(item.name),
      subtitle: Text(
        [
          for (final choice in item.variation)
            '${choice.attribute}: ${choice.value}',
          formatMoney(item.totals?.total),
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Less',
            icon: const Icon(Icons.remove),
            onPressed: change(less >= (limits?.minimum ?? 1), less),
          ),
          Text('${item.quantity}'),
          IconButton(
            tooltip: 'More',
            icon: const Icon(Icons.add),
            onPressed: change(more <= (limits?.maximum ?? more), more),
          ),
          IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.delete),
            onPressed: () => runAction(context, () => cart.remove(item.key)),
          ),
        ],
      ),
    );
  }
}
