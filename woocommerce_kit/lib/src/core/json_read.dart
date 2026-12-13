import 'package:woocommerce_kit/src/core/html_entities.dart';

typedef JsonMap = Map<String, Object?>;

/// [value] as a JSON object, or a [FormatException] that names [what] and never
/// quotes the value.
JsonMap asJsonMap(Object? value, [String what = 'the body']) =>
    value is JsonMap ? value : throw FormatException('$what is not an object');

/// Tolerant reads of WooCommerce JSON: a missing or null value gives an empty
/// one, and PHP's `[]` stands for an empty object.
extension JsonRead on JsonMap {
  int? optInt(String key) => switch (this[key]) {
    null || '' => null,
    final int value => value,
    final String value when int.tryParse(value) != null => int.parse(value),
    _ => throw FormatException('"$key" is not an integer'),
  };

  int reqInt(String key) =>
      optInt(key) ?? (throw FormatException('"$key" is missing'));

  String? optString(String key) => switch (this[key]) {
    null => null,
    final String value => value,
    final num value => '$value',
    _ => throw FormatException('"$key" is not a string'),
  };

  String string(String key) => optString(key) ?? '';

  /// A plain-text value that may hold HTML entities.
  String text(String key) => unescapeHtml(string(key));

  String? optText(String key) => this[key] == null ? null : text(key);

  bool flag(String key) => this[key] == true;

  JsonMap? optMap(String key) => switch (this[key]) {
    null => null,
    List(isEmpty: true) => null,
    final value => asJsonMap(value, '"$key"'),
  };

  JsonMap mapOrEmpty(String key) => optMap(key) ?? const {};

  T? object<T>(String key, T Function(JsonMap json) parse) {
    final value = optMap(key);
    return value == null ? null : parse(value);
  }

  List<Object?> values(String key) => switch (this[key]) {
    null => const [],
    final List<Object?> value => value,
    _ => throw FormatException('"$key" is not a list'),
  };

  List<T> list<T>(String key, T Function(JsonMap json) parse) => [
    for (final item in values(key)) parse(asJsonMap(item, 'an item of "$key"')),
  ];

  List<JsonMap> maps(String key) => list(key, (json) => json);

  List<String> strings(String key) => [for (final item in values(key)) '$item'];
}
