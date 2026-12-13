// spec: WOO-13, WOO-6
import 'package:woocommerce_kit/src/store/models/order.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/order.md
extension OrderApi on WooStoreClient {
  /// Reads an order with its [key]. A guest order also needs [billingEmail].
  Future<Order> order(
    int orderId, {
    required String key,
    String? billingEmail,
  }) => fetch(
    'order/$orderId',
    Order.fromJson,
    query: {'key': key, 'billing_email': billingEmail},
  );
}
