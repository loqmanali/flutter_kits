// spec: WOO-4, WOO-20
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:woocommerce_kit/src/core/client.dart';
import 'package:woocommerce_kit/src/core/response.dart';
import 'package:woocommerce_kit/src/core/transport.dart';

/// Client of the admin REST API (`/wp-json/wc/v3`):
/// https://woocommerce.github.io/woocommerce-rest-api-docs/#authentication
///
/// The keys can read and change the whole store: keep them on a server or in
/// the store owner's own app, never in a shopper app.
class WooAdminClient extends WooClient {
  /// [baseUrl] is the site address, subdirectory included. A plain `http` one
  /// is refused unless [allowInsecure], which is for local development only:
  /// the keys then travel unencrypted. WooCommerce documents OAuth 1.0a, not
  /// Basic, over plain http, so such a store may still answer 401.
  ///
  /// An interceptor on [dio] that logs headers will log the keys.
  WooAdminClient({
    required String baseUrl,
    required String consumerKey,
    required String consumerSecret,
    bool allowInsecure = false,
    this.headers,
    Dio? dio,
  }) : _credentials = base64Encode(utf8.encode('$consumerKey:$consumerSecret')),
       _secrets = [consumerKey, consumerSecret],
       _transport = WooTransport(
         baseUrl: _checked(baseUrl, allowInsecure),
         namespace: 'wp-json/wc/v3',
         dio: dio,
       );

  /// Extra headers, asked for on every request.
  final WooHeaders? headers;
  final String _credentials;
  final List<String> _secrets;
  final WooTransport _transport;

  static String _checked(String baseUrl, bool allowInsecure) {
    // The value is left out of every error: it may hold credentials.
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || uri.userInfo.isNotEmpty) {
      throw ArgumentError('baseUrl must be a URL without credentials');
    }
    if (uri.isScheme('http') && !allowInsecure) {
      throw ArgumentError(
        'baseUrl must use https; allowInsecure is for local development',
      );
    }
    return baseUrl;
  }

  @override
  Future<WooResponse> request(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) async => _transport.send(
    method,
    path,
    query: query,
    body: body,
    headers: {
      'Authorization': 'Basic $_credentials',
      ...?await this.headers?.call(),
      ...?headers,
    },
    secrets: [..._secrets, _credentials],
  );
}
