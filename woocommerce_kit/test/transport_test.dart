// spec: WOO-3, WOO-4, WOO-5, WOO-12, WOO-15
import 'package:dio/dio.dart';
import 'package:test/test.dart';
import 'package:woocommerce_kit/store.dart';

import 'support/fake_store.dart';
import 'support/fixtures.dart';

void main() {
  test('a malformed baseUrl is refused without quoting it', () {
    expect(
      () => WooStoreClient(baseUrl: 'http://['),
      throwsA(
        isA<ArgumentError>().having((e) => '$e', 'text', isNot(contains('['))),
      ),
    );
  });

  late FakeStore server;
  setUp(() => server = FakeStore());

  group('base URL', () {
    for (final base in [
      'https://example.com/shop',
      'https://example.com/shop/',
    ]) {
      test('keeps the subdirectory of $base', () async {
        await server.client(baseUrl: base).request('GET', '/cart');

        expect(
          '${server.last.uri}',
          'https://example.com/shop/wp-json/wc/store/v1/cart',
        );
      });
    }

    test('refuses one that is not a plain http(s) URL', () {
      for (final base in [
        'example.com',
        'ftp://example.com',
        'https://x/?a=1',
      ]) {
        expect(() => server.client(baseUrl: base), throwsArgumentError);
      }
    });

    test('a path to another host is refused', () async {
      for (final path in ['https://other.example/x', '//other.example/x']) {
        await expectLater(
          server.client().request('GET', path),
          throwsArgumentError,
        );
      }
      expect(server.requests, isEmpty);
    });
  });

  group('Cart-Token', () {
    test('is kept from an answer and sent back', () async {
      final tokens = InMemoryCartTokenStore();
      server.answer(cart, headers: {'Cart-Token': 'first-token'});
      final store = server.client(cartTokens: tokens);

      await store.cart();
      expect(server.last.headers.containsKey('Cart-Token'), isFalse);
      await store.request('GET', 'cart');

      expect(server.last.headers['Cart-Token'], 'first-token');
      expect(await tokens.read(), 'first-token');
    });

    test('is kept from an error answer too, and replaced when new', () async {
      final tokens = InMemoryCartTokenStore('old-token');
      server.answer(
        {'code': 'x', 'message': 'No', 'data': null},
        status: 400,
        headers: {'cart-token': 'new-token'},
      );

      await expectLater(
        server.client(cartTokens: tokens).cart(),
        throwsA(isA<WooValidationException>()),
      );

      expect(await tokens.read(), 'new-token');
    });

    test('app headers are asked for on every request', () async {
      var calls = 0;
      final store = server.client(headers: () => {'X-Login': 'n${++calls}'});

      await store.request('GET', 'a');
      await store.request('GET', 'b', headers: {'X-Extra': '1'});

      expect(server.last.headers['X-Login'], 'n2');
      expect(server.last.headers['X-Extra'], '1');
    });
  });

  group('errors', () {
    Future<WooException> failure(Future<Object?> call) async {
      try {
        await call;
      } on WooException catch (error) {
        return error;
      }
      fail('nothing was thrown');
    }

    for (final (status, matcher) in [
      (401, isA<WooAuthException>()),
      (403, isA<WooAuthException>()),
      (404, isA<WooNotFoundException>()),
      (405, isA<WooRequestException>()),
      (409, isA<WooConflictException>()),
      (429, isA<WooRequestException>()),
      (500, isA<WooServerException>()),
      (503, isA<WooServerException>()),
    ]) {
      test('status $status', () async {
        server.answer({'code': 'c', 'message': 'm'}, status: status);

        final error = await failure(server.client().cart());

        expect(error, matcher);
        expect(
          (error.statusCode, error.code, error.message),
          (status, 'c', 'm'),
        );
      });
    }

    test('a validation error carries code, message and params', () async {
      server.answer({
        'code': 'rest_invalid_param',
        'message': 'Invalid &quot;email&quot;',
        'data': {
          'status': 400,
          'params': {'email': 'Not an address'},
        },
      }, status: 400);

      final error = await failure(server.client().cart());

      expect(error.message, 'Invalid "email"');
      expect((error as WooValidationException).params, {
        'email': 'Not an address',
      });
    });

    test('a conflict gives the current cart', () async {
      server.answer({
        'code': 'woocommerce_rest_cart_invalid_key',
        'message': 'Gone',
        'data': {'status': 409, 'cart': cart},
      }, status: 409);

      final error = await failure(server.client().removeCartItem('k'));

      expect((error as WooConflictException).cart!.itemsCount, 2);
    });

    test('a non-JSON error page is mapped by its status', () async {
      server.answer('<html>down</html>', status: 502);

      final error = await failure(server.client().cart());

      expect(error, isA<WooServerException>());
      expect(error.message, 'HTTP 502');
    });

    test('unreadable answers', () async {
      server
        ..answer('<html>captive portal</html>')
        ..answer({'items': 'nope'})
        ..answer({'name': 'no id'})
        ..answer({'not': 'a list'});
      final store = server.client();

      for (final call in [
        store.cart,
        store.cart,
        () => store.product(1),
        store.products,
      ]) {
        expect(await failure(call()), isA<WooUnreadableResponseException>());
      }
    });

    test('timeouts and lost connections', () async {
      server
        ..fail(DioExceptionType.receiveTimeout)
        ..fail(DioExceptionType.connectionError);
      final store = server.client();

      final timeout = await failure(store.cart());
      final offline = await failure(store.cart());

      expect((timeout as WooNetworkException).timedOut, isTrue);
      expect((offline as WooNetworkException).timedOut, isFalse);
    });

    test('no secret reaches the exception text', () async {
      const token = 'secret-cart-token';
      const fresh = 'fresh-cart-token';
      const orderKey = 'wc_order_SECRET';
      const password = 'hunter22-password';
      const login = 'login-header-value';
      const gateway = 'pm_secret_123';
      const echo = '$token $fresh $orderKey $password $login $gateway';
      final store = server.client(
        cartTokens: InMemoryCartTokenStore(token),
        headers: () => {'X-Login': login},
      );

      server.answer(
        {
          'code': orderKey,
          'message': echo,
          'data': {
            'params': {'key': echo},
          },
        },
        status: 400,
        headers: {'cart-token': fresh},
      );
      final rejected = await failure(
        store.request(
          'POST',
          'checkout/1',
          body: {
            'key': orderKey,
            'customer_password': password,
            'payment_data': [
              {'key': 'method', 'value': gateway},
            ],
          },
        ),
      );
      server.fail(DioExceptionType.connectionError);
      final offline = await failure(store.order(1, key: orderKey));

      final text =
          '$rejected ${rejected.message} ${rejected.code} '
          '${(rejected as WooValidationException).params} $offline';
      for (final secret in [token, fresh, orderKey, password, login, gateway]) {
        expect(text, isNot(contains(secret)));
      }
    });
  });

  group('paging', () {
    test('reads the totals from the headers', () async {
      server.answer(
        [product],
        headers: {'X-WP-Total': '41', 'X-WP-TotalPages': '5'},
      );

      final page = await server.client().products();

      expect((page.total, page.totalPages, page.items.length), (41, 5, 1));
    });

    test('without headers the answer is the whole collection', () async {
      server
        ..answer([attribute])
        ..answer(<Object?>[]);
      final store = server.client();

      final all = await store.attributes();
      final none = await store.attributes();

      expect((all.total, all.totalPages), (1, 1));
      expect((none.total, none.totalPages), (0, 0));
    });
  });
}
