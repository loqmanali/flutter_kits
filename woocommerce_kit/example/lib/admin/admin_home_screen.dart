// spec: WOO-7, WOO-21
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/admin.dart';
import 'package:woocommerce_kit_example/admin/orders_tab.dart';
import 'package:woocommerce_kit_example/admin/owner_warning.dart';
import 'package:woocommerce_kit_example/admin/products_tab.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key, required this.admin});

  final WooAdminClient admin;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Store admin'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Orders'),
            Tab(text: 'Products'),
          ],
        ),
      ),
      body: Column(
        children: [
          const OwnerWarning(),
          Expanded(
            child: TabBarView(
              children: [
                OrdersTab(admin: admin),
                ProductsTab(admin: admin),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
