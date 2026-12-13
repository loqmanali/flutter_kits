import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';

/// The draft or placed order returned by checkout. Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/checkout.md
class Checkout {
  Checkout.fromJson(JsonMap json)
    : orderId = json.reqInt('order_id'),
      status = json.string('status'),
      orderKey = json.string('order_key'),
      orderNumber = json.optString('order_number'),
      customerNote = json.string('customer_note'),
      customerId = json.optInt('customer_id') ?? 0,
      billingAddress = json.object('billing_address', WooAddress.fromJson),
      shippingAddress = json.object('shipping_address', WooAddress.fromJson),
      paymentMethod = json.string('payment_method'),
      paymentResult = json.object('payment_result', PaymentResult.fromJson),
      additionalFields = json.mapOrEmpty('additional_fields'),
      extensions = json.mapOrEmpty('extensions');

  final int orderId;
  final String status;

  /// A secret: with it anyone can read and pay a guest order.
  final String orderKey;
  final String? orderNumber;
  final String customerNote;
  final int customerId;
  final WooAddress? billingAddress;
  final WooAddress? shippingAddress;
  final String paymentMethod;
  final PaymentResult? paymentResult;
  final Map<String, Object?> additionalFields;
  final Map<String, Object?> extensions;
}

class PaymentResult {
  PaymentResult.fromJson(JsonMap json)
    : status = json.string('payment_status'),
      details = json.maps('payment_details'),
      redirectUrl = json.string('redirect_url');

  /// Empty on a draft.
  final String status;
  final List<Map<String, Object?>> details;

  /// Open it when not empty: the gateway finishes the payment there.
  final String redirectUrl;
}
