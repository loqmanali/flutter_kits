// spec: WOO-12
/// Where the `Cart-Token` lives between requests. Implement it with secure
/// storage to keep the cart across app starts.
abstract interface class CartTokenStore {
  Future<String?> read();

  /// Null forgets the cart, for example on sign-out.
  Future<void> write(String? token);
}

/// The default: the cart lasts as long as the object.
class InMemoryCartTokenStore implements CartTokenStore {
  InMemoryCartTokenStore([this._token]);

  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String? token) async => _token = token;
}
