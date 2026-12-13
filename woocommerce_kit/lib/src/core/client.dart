// spec: WOO-4, WOO-5
import 'dart:async';

import 'package:woocommerce_kit/src/core/errors.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/core/response.dart';

/// Headers the app adds to every request, asked for each time.
typedef WooHeaders = FutureOr<Map<String, String>> Function();

/// What every client offers. [request] is the generic call; [fetch] and
/// [fetchPage] parse its answer.
abstract class WooClient {
  /// Calls an endpoint the kit does not type. [path] is relative to the API
  /// namespace, for example `products/34`.
  Future<WooResponse> request(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  });

  Future<T> fetch<T>(
    String path,
    T Function(JsonMap json) parse, {
    String method = 'GET',
    Map<String, Object?>? query,
    Object? body,
  }) async {
    final response = await request(method, path, query: query, body: body);
    return _read(response, () => parse(asJsonMap(response.data)));
  }

  Future<WooPage<T>> fetchPage<T>(
    String path,
    T Function(JsonMap json) parse, {
    Map<String, Object?>? query,
  }) async {
    final response = await request('GET', path, query: query);
    return _read(response, () {
      final data = response.data;
      if (data is! List) throw const FormatException('expected a list');
      final items = [for (final item in data) parse(asJsonMap(item))];
      return WooPage.from(items, response);
    });
  }

  T _read<T>(WooResponse response, T Function() parse) {
    try {
      return parse();
    } on FormatException catch (error) {
      throw WooUnreadableResponseException(
        'Unreadable response: ${error.message}',
        statusCode: response.statusCode,
      );
    }
  }
}
