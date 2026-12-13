// spec: WOO-13, WOO-6
import 'package:woocommerce_kit/src/core/errors.dart';
import 'package:woocommerce_kit/src/store/api/payment_data.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/cart.dart';
import 'package:woocommerce_kit/src/store/models/checkout.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/checkout.md
extension CheckoutApi on WooStoreClient {
  /// The draft order made from the current cart.
  Future<Checkout> checkout() => fetch('checkout', Checkout.fromJson);

  /// Places the order and pays. [paymentData] is whatever the gateway expects.
  /// With [expectedTotal] (the cart's `totals.totalPrice`) a changed total is
  /// refused with a `WooConflictException`. WooCommerce 10.6.1 ignores the
  /// field, so the addresses are first sent to the cart and its total compared;
  /// a change between that call and the order is only caught by stores that
  /// check `expected_total` themselves.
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
  }) async {
    if (expectedTotal != null) {
      await _confirmTotal(billingAddress, shippingAddress, expectedTotal);
    }
    return fetch(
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

  Future<void> _confirmTotal(
    WooAddress billing,
    WooAddress shipping,
    Money expected,
  ) async {
    // The addresses decide tax and shipping, so the cart needs them first.
    final (json, total) = await fetch(
      'cart/update-customer',
      (json) => (json, Cart.fromJson(json).totals?.totalPrice?.minorUnits),
      method: 'POST',
      body: {
        'billing_address': billing.toJson(),
        'shipping_address': shipping.toJson(),
      },
    );
    if (total != expected.minorUnits) {
      throw WooConflictException(
        'The cart total changed',
        code: 'woocommerce_kit_total_changed',
        data: {'cart': json},
      );
    }
  }
}
