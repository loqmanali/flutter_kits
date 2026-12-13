/// A successful answer to a generic `request`.
class WooResponse {
  const WooResponse({
    required this.statusCode,
    required this.data,
    required this.headers,
  });

  final int statusCode;

  /// The decoded JSON, or null when the body is empty.
  final Object? data;

  /// Header names are lower-case.
  final Map<String, List<String>> headers;

  String? header(String name) => headers[name.toLowerCase()]?.firstOrNull;
}
