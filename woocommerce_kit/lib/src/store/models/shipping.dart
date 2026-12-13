import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';

/// One shipment of the cart and the rates offered for it. Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/cart.md
class ShippingPackage {
  ShippingPackage.fromJson(JsonMap json)
    : packageId = json.reqInt('package_id'),
      name = json.text('name'),
      destination = json.object('destination', WooAddress.fromJson),
      items = json.list('items', ShippingItem.fromJson),
      rates = json.list('shipping_rates', ShippingRate.fromJson);

  final int packageId;
  final String name;
  final WooAddress? destination;
  final List<ShippingItem> items;
  final List<ShippingRate> rates;
}

class ShippingItem {
  ShippingItem.fromJson(JsonMap json)
    : key = json.string('key'),
      name = json.text('name'),
      quantity = json.reqInt('quantity');

  final String key;
  final String name;
  final int quantity;
}

class ShippingRate {
  ShippingRate._(JsonMap json, Currency currency)
    : rateId = json.string('rate_id'),
      name = json.text('name'),
      description = json.text('description'),
      deliveryTime = json.text('delivery_time'),
      price = Money.read(json, 'price', currency),
      taxes = Money.read(json, 'taxes', currency),
      instanceId = json.optInt('instance_id') ?? 0,
      methodId = json.string('method_id'),
      metaData = {
        for (final entry in json.maps('meta_data'))
          entry.text('key'): entry.text('value'),
      },
      selected = json.flag('selected');

  factory ShippingRate.fromJson(JsonMap json) =>
      ShippingRate._(json, Currency.fromJson(json));

  final String rateId;
  final String name;
  final String description;
  final String deliveryTime;
  final Money? price;
  final Money? taxes;
  final int instanceId;
  final String methodId;
  final Map<String, String> metaData;
  final bool selected;
}
