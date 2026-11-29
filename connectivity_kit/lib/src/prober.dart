import 'package:http/http.dart' as http;

/// Sends one probe request. Returns the HTTP status code, or null when there
/// was no response (timeout, socket, DNS or TLS error). Never throws.
abstract class Prober {
  Future<int?> probe(Uri url, Duration timeout);

  /// Releases resources. Called by the kit only for a prober it created.
  void close();
}

/// Default prober: a HEAD request through `package:http`.
class HttpProber implements Prober {
  HttpProber({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<int?> probe(Uri url, Duration timeout) async {
    try {
      final response = await _client.head(url).timeout(timeout);
      return response.statusCode;
    } catch (_) {
      return null;
    }
  }

  @override
  void close() => _client.close();
}
