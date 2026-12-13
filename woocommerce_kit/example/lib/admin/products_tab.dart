// spec: WOO-7, WOO-21
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/admin.dart';
import 'package:woocommerce_kit_example/admin/admin_providers.dart';
import 'package:woocommerce_kit_example/shared/paged_list.dart';

class ProductsTab extends ConsumerWidget {
  const ProductsTab({super.key, required this.admin});

  final WooAdminClient admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PagedList<AdminProduct>(
    value: ref.watch(adminProductsProvider(admin)),
    onRetry: () => ref.invalidate(adminProductsProvider(admin)),
    onMore: () => ref.read(adminProductsProvider(admin).notifier).loadMore(),
    emptyText: 'No products',
    itemBuilder: (product) => ListTile(
      title: Text(product.name),
      subtitle: Text(
        [
          product.status ?? '',
          product.price,
          product.stockStatus ?? '',
        ].where((part) => part.isNotEmpty).join(' · '),
      ),
    ),
  );
}
