// spec: WOO-7, WOO-12
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:woocommerce_kit/store.dart';

/// Stands in for the device's storage: it is gone when the app closes.
final savedTokensProvider = Provider((_) => <String, String>{});

/// Keeps one `Cart-Token` per store, so one store never gets another's.
///
/// In a real app, replace the map with secure storage (for example the
/// `flutter_secure_storage` package) to keep the cart across app starts, and
/// call `write(null)` when the user signs out.
class ExampleCartTokenStore implements CartTokenStore {
  ExampleCartTokenStore(this._saved, this._storeUrl);

  final Map<String, String> _saved;
  final String _storeUrl;

  @override
  Future<String?> read() async => _saved[_storeUrl];

  @override
  Future<void> write(String? token) async =>
      token == null ? _saved.remove(_storeUrl) : _saved[_storeUrl] = token;
}
