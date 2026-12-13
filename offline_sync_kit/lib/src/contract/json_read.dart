import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';

/// Strict readers for decoded wire JSON. Any wrong shape raises
/// [SyncProtocolException] naming the place, so a bad server answer is one
/// typed failure instead of a cast error somewhere downstream.

Map<String, Object?> asObject(Object? value, String at) {
  if (value is Map<String, Object?>) return value;
  throw SyncProtocolException('$at: expected an object');
}

T required<T extends Object>(Map<String, Object?> json, String key, String at) {
  final value = json[key];
  if (value is T) return value;
  throw SyncProtocolException('$at.$key: expected ${T.toString()}');
}

T? optional<T extends Object>(
  Map<String, Object?> json,
  String key,
  String at,
) {
  final value = json[key];
  if (value == null) return null;
  if (value is T) return value;
  throw SyncProtocolException('$at.$key: expected ${T.toString()} or null');
}

DateTime requiredTime(Map<String, Object?> json, String key, String at) =>
    parseTime(required<String>(json, key, at), '$at.$key');

DateTime parseTime(String text, String at) {
  final parsed = DateTime.tryParse(text);
  if (parsed == null) throw SyncProtocolException('$at: not a date');
  return parsed;
}

List<Object?> requiredList(Map<String, Object?> json, String key, String at) =>
    required<List<Object?>>(json, key, at);

/// `{"a": "x"}` -> `Map<String, String>`; absent -> empty.
Map<String, String> stringMap(
  Map<String, Object?> json,
  String key,
  String at,
) {
  final raw = optional<Map<String, Object?>>(json, key, at);
  if (raw == null) return const {};
  return {
    for (final e in raw.entries)
      e.key: e.value is String
          ? e.value! as String
          : throw SyncProtocolException('$at.$key.${e.key}: expected String'),
  };
}

/// A row id on the wire: an integer or a string (UUID).
Object idOf(Object? value, String at) {
  if (value is int || value is String) return value!;
  throw SyncProtocolException('$at: expected an int or string id');
}
