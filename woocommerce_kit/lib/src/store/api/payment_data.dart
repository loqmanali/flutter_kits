// spec: WOO-13, WOO-6
/// The `payment_data` list of checkout and checkout order.
List<Map<String, Object>> paymentDataJson(Map<String, Object> data) => [
  for (final MapEntry(:key, :value) in data.entries)
    {'key': key, 'value': value},
];
