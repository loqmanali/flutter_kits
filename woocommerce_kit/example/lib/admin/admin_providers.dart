// spec: WOO-7, WOO-21
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:woocommerce_kit/admin.dart';
import 'package:woocommerce_kit_example/shared/paged_notifier.dart';

// Keyed by the client and disposed with the screen: nothing outlives the keys.

final adminOrdersProvider = AsyncNotifierProvider.autoDispose
    .family<PagedNotifier<AdminOrder>, Paged<AdminOrder>, WooAdminClient>(
      (admin) => PagedNotifier(
        (page) => admin.orders(AdminOrderQuery(page: page, perPage: 20)),
      ),
    );

final adminProductsProvider = AsyncNotifierProvider.autoDispose
    .family<PagedNotifier<AdminProduct>, Paged<AdminProduct>, WooAdminClient>(
      (admin) => PagedNotifier(
        (page) => admin.products(AdminProductQuery(page: page, perPage: 20)),
      ),
    );
