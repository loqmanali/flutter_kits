// spec: WOO-13, WOO-6
import 'package:woocommerce_kit/src/store/api/payment_data.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/checkout.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/checkout-order.md
extension CheckoutOrderApi on WooStoreClient {
  /// Pays for an existing order. A guest also gives [billingEmail].
  Future<Checkout> payForOrder(
    int orderId, {
    required String key,
    required WooAddress billingAddress,
    required WooAddress shippingAddress,
    required String paymentMethod,
    String? billingEmail,
    Map<String, Object> paymentData = const {},
  }) => fetch(
    'checkout/$orderId',
    Checkout.fromJson,
    method: 'POST',
    body: {
      'key': key,
      'billing_email': ?billingEmail,
      'billing_address': billingAddress.toJson(),
      'shipping_address': shippingAddress.toJson(),
      'payment_method': paymentMethod,
      'payment_data': paymentDataJson(paymentData),
    },
  );
}
