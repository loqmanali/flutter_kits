// spec: WOO-13, WOO-6
import 'package:woocommerce_kit/src/store/api/payment_data.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/checkout.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/checkout.md
extension CheckoutApi on WooStoreClient {
  /// The draft order made from the current cart.
  Future<Checkout> checkout() => fetch('checkout', Checkout.fromJson);

  /// Places the order and pays. [paymentData] is whatever the gateway expects.
  /// With [expectedTotal] (the cart's `totals.totalPrice`) a changed total is
  /// refused with a `WooConflictException`.
  Future<Checkout> placeOrder({
    required WooAddress billingAddress,
    required WooAddress shippingAddress,
    required String paymentMethod,
    Map<String, Object> paymentData = const {},
    String? customerNote,
    String? customerPassword,
    bool? createAccount,
    Money? expectedTotal,
    Map<String, Object?>? extensions,
  }) => fetch(
    'checkout',
    Checkout.fromJson,
    method: 'POST',
    body: {
      'billing_address': billingAddress.toJson(),
      'shipping_address': shippingAddress.toJson(),
      'payment_method': paymentMethod,
      'payment_data': paymentDataJson(paymentData),
      'customer_note': ?customerNote,
      'customer_password': ?customerPassword,
      'create_account': ?createAccount,
      if (expectedTotal != null)
        'expected_total': '${expectedTotal.minorUnits}',
      'extensions': ?extensions,
    },
  );
}
