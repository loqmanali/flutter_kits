// spec: WOO-12, WOO-15
import 'package:dio/dio.dart';
import 'package:woocommerce_kit/src/core/client.dart';
import 'package:woocommerce_kit/src/core/errors.dart';
import 'package:woocommerce_kit/src/core/response.dart';
import 'package:woocommerce_kit/src/core/transport.dart';
import 'package:woocommerce_kit/src/store/cart_token_store.dart';

/// Client of the Store API (`/wp-json/wc/store/v1`), which takes no keys.
///
/// The cart is identified by the `Cart-Token` header, so no cookie and no nonce
/// is needed:
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/cart-tokens.md
///
/// While there is no token yet, await one cart call before starting others, or
/// each of them opens its own cart.
class WooStoreClient extends WooClient {
  /// [baseUrl] is the site address, subdirectory included. Pass [dio] to use
  /// your own adapter, interceptors or timeouts; an interceptor that logs
  /// headers or URLs will log the cart token and order keys.
  WooStoreClient({
    required String baseUrl,
    CartTokenStore? cartTokens,
    this.headers,
    Dio? dio,
  }) : cartTokens = cartTokens ?? InMemoryCartTokenStore(),
       _transport = WooTransport(
         baseUrl: baseUrl,
         namespace: 'wp-json/wc/store/v1',
         dio: dio,
       );

  final CartTokenStore cartTokens;
  final WooHeaders? headers;
  final WooTransport _transport;

  @override
  Future<WooResponse> request(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    Future<WooResponse> send() =>
        _send(method, path, query: query, body: body, headers: headers);
    try {
      return await send();
    } on WooAuthException catch (error) {
      // A write without a valid token (the first call, or an expired one) is
      // refused before it runs, and the refusal carries a new token.
      if (error.code != 'woocommerce_rest_missing_nonce') rethrow;
      return send();
    }
  }

  Future<WooResponse> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final token = await cartTokens.read();
    return _transport.send(
      method,
      path,
      query: query,
      body: body,
      headers: {
        'Cart-Token': ?token,
        ...?await this.headers?.call(),
        ...?headers,
      },
      onHeaders: (received) async {
        final next = received['cart-token']?.firstOrNull;
        if (next != null && next.isNotEmpty && next != token) {
          await cartTokens.write(next);
        }
      },
    );
  }
}
