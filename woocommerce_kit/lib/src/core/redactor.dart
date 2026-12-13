// spec: WOO-3
/// Removes the secrets of one request from any text the server sends back.
class Redactor {
  Redactor({
    required Iterable<String> headerValues,
    Object? query,
    Object? body,
  }) {
    headerValues.forEach(_add);
    _collect(query);
    _collect(body);
  }

  static const _secretNames = {
    'key',
    'order_key',
    'password',
    'customer_password',
  };

  final _secrets = <String>{};

  void _add(Object? value) {
    // Shorter strings are not credentials and would mangle ordinary words.
    if (value is String && value.length >= 6) _secrets.add(value);
  }

  void _collect(Object? node) {
    if (node is List) node.forEach(_collect);
    if (node is! Map) return;
    for (final MapEntry(:key, :value) in node.entries) {
      if (key == 'payment_data' && value is List) {
        for (final entry in value) {
          if (entry is Map) _add(entry['value']);
        }
      } else if (_secretNames.contains(key)) {
        _add(value);
      } else {
        _collect(value);
      }
    }
  }

  String clean(String text) =>
      _secrets.fold(text, (result, secret) => result.replaceAll(secret, '***'));
}
