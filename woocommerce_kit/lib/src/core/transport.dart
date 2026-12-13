// spec: WOO-3, WOO-4
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:woocommerce_kit/src/core/error_mapper.dart';
import 'package:woocommerce_kit/src/core/errors.dart';
import 'package:woocommerce_kit/src/core/redactor.dart';
import 'package:woocommerce_kit/src/core/response.dart';

/// HTTP for one API namespace of one store. Knows nothing about keys or carts.
class WooTransport {
  WooTransport({required String baseUrl, required String namespace, Dio? dio})
    : _root = _rootOf(baseUrl, namespace),
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 30),
            ),
          );

  final String _root;
  final Dio _dio;

  static String _rootOf(String baseUrl, String namespace) {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      // The value is left out: it may hold credentials.
      throw ArgumentError('baseUrl must be an http(s) URL without a query');
    }
    // A subdirectory install (https://example.com/shop) keeps its path.
    final base = '$uri'.replaceFirst(RegExp(r'/+$'), '');
    return '$base/$namespace/';
  }

  /// Sends one request. [onHeaders] sees every answer, errors included.
  /// [secrets] are cleaned from error texts along with the header values.
  Future<WooResponse> send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String> headers = const {},
    List<String> secrets = const [],
    Future<void> Function(Map<String, List<String>> headers)? onHeaders,
  }) async {
    final relative = Uri.parse(path);
    if (relative.hasScheme || relative.hasAuthority) {
      // Another host must never receive this store's headers.
      throw ArgumentError('path must be relative to the API namespace');
    }
    final Response<String> response;
    try {
      response = await _dio.request<String>(
        '$_root${path.replaceFirst(RegExp(r'^/+'), '')}',
        data: body,
        queryParameters: {
          // PHP keeps only the last of repeated keys; WordPress splits commas.
          for (final MapEntry(:key, :value) in (query ?? const {}).entries)
            if (value != null)
              key: value is Iterable ? value.join(',') : '$value',
        },
        options: Options(
          method: method,
          headers: headers,
          contentType: body == null ? null : Headers.jsonContentType,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (error) {
      // The DioException is dropped: it holds the URL and the headers.
      throw WooNetworkException(
        'Could not reach the store (${error.type.name})',
        timedOut: error.type.name.endsWith('Timeout'),
      );
    }

    final status = response.statusCode ?? 0;
    final received = response.headers.map;
    await onHeaders?.call(received);

    Object? data;
    var readable = true;
    final text = response.data ?? '';
    if (text.isNotEmpty) {
      try {
        data = jsonDecode(text);
      } on FormatException {
        readable = false;
      }
    }
    if (status < 200 || status >= 300) {
      final redactor = Redactor(
        headerValues: [
          ...headers.values,
          ...?received['cart-token'],
          ...secrets,
        ],
        query: query,
        body: body,
      );
      throw mapError(status, data, redactor);
    }
    if (!readable) {
      throw WooUnreadableResponseException(
        'The response is not JSON',
        statusCode: status,
      );
    }
    return WooResponse(statusCode: status, data: data, headers: received);
  }
}
