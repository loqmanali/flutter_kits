// spec: WOO-11, WOO-6
import 'package:woocommerce_kit/src/core/errors.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/cart.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// Every call answers with the whole cart.
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/cart.md
extension CartApi on WooStoreClient {
  Future<Cart> cart() => fetch('cart', Cart.fromJson);

  /// [id] is a product or variation id. [variation] maps an attribute
  /// (`pa_color`, or the name of a product's own attribute) to its value.
  Future<Cart> addCartItem(
    int id, {
    int quantity = 1,
    Map<String, String> variation = const {},
  }) => _post('add-item', {
    'id': id,
    'quantity': quantity,
    'variation': [
      for (final MapEntry(:key, :value) in variation.entries)
        {'attribute': key, 'value': value},
    ],
  });

  Future<Cart> updateCartItem(String key, {required int quantity}) =>
      _post('update-item', {'key': key, 'quantity': quantity});

  Future<Cart> removeCartItem(String key) => _post('remove-item', {'key': key});

  Future<Cart> applyCoupon(String code) =>
      _post('apply-coupon', {'code': code});

  Future<Cart> removeCoupon(String code) =>
      _post('remove-coupon', {'code': code});

  /// Only the fields that are set are changed.
  Future<Cart> updateCustomer({
    WooAddress? billingAddress,
    WooAddress? shippingAddress,
  }) => _post('update-customer', {
    'billing_address': ?billingAddress?.toJson(),
    'shipping_address': ?shippingAddress?.toJson(),
  });

  Future<Cart> selectShippingRate({
    required int packageId,
    required String rateId,
  }) => _post('select-shipping-rate', {
    'package_id': packageId,
    'rate_id': rateId,
  });

  Future<Cart> _post(String action, Map<String, Object?> body) =>
      fetch('cart/$action', Cart.fromJson, method: 'POST', body: body);
}

/// The server's cart as sent with a 409.
extension ConflictCart on WooConflictException {
  /// Null when the error carries no readable cart.
  Cart? get cart {
    final json = data['cart'];
    if (json is! Map<String, Object?>) return null;
    try {
      return Cart.fromJson(json);
    } on FormatException {
      return null;
    }
  }
}
