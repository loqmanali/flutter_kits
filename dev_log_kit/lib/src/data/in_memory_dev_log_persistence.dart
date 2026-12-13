import 'dev_log_persistence.dart';

/// The default [DevLogPersistence]: settings last until the app is closed.
final class InMemoryDevLogPersistence implements DevLogPersistence {
  /// Creates an empty one.
  InMemoryDevLogPersistence();

  final Map<String, String> _values = {};

  @override
  String? get(String key) => _values[key];

  @override
  Future<void> set(String key, String value) async => _values[key] = value;
}
