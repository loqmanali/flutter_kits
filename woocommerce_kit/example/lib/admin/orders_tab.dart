// spec: WOO-7, WOO-21
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/admin.dart';
import 'package:woocommerce_kit_example/admin/admin_providers.dart';
import 'package:woocommerce_kit_example/shared/paged_list.dart';
import 'package:woocommerce_kit_example/shared/run_action.dart';

/// `refunded` is left out: setting it does not send money back (`createRefund`
/// does).
const _statuses = [
  'pending',
  'processing',
  'on-hold',
  'completed',
  'cancelled',
  'failed',
];

class OrdersTab extends ConsumerWidget {
  const OrdersTab({super.key, required this.admin});

  final WooAdminClient admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PagedList<AdminOrder>(
    value: ref.watch(adminOrdersProvider(admin)),
    onRetry: () => ref.invalidate(adminOrdersProvider(admin)),
    onMore: () => ref.read(adminOrdersProvider(admin).notifier).loadMore(),
    emptyText: 'No orders',
    itemBuilder: (order) => ListTile(
      title: Text(
        '#${order.number} '
        '${order.billing?.firstName ?? ''} ${order.billing?.lastName ?? ''}',
      ),
      // Admin amounts are the store's decimal strings.
      subtitle: Text('${order.total} ${order.currency} · ${order.status}'),
      trailing: PopupMenuButton<String>(
        tooltip: 'Change status',
        onSelected: (status) => runAction(context, () async {
          final orders = ref.read(adminOrdersProvider(admin).notifier);
          // A draft sends only what it sets.
          final updated = await admin.updateOrder(
            order.id,
            AdminOrderDraft(status: status),
          );
          orders.replace((old) => old.id == updated.id, updated);
        }),
        itemBuilder: (_) => [
          for (final status in _statuses)
            PopupMenuItem(value: status, child: Text(status)),
        ],
      ),
    ),
  );
}
