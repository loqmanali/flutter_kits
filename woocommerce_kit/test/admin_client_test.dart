// spec: WOO-3, WOO-4, WOO-5, WOO-20
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:test/test.dart';
import 'package:woocommerce_kit/admin.dart';

import 'support/fake_admin.dart';

final _basic = base64Encode(utf8.encode('$consumerKey:$consumerSecret'));

void main() {
  late FakeAdmin server;
  setUp(() => server = FakeAdmin());

  test('keys go as HTTP Basic and never into the URL', () async {
    await server
        .admin(baseUrl: 'https://example.com/shop')
        .request('GET', 'orders');

    expect(server.last.headers['Authorization'], 'Basic $_basic');
    expect(
      '${server.last.uri}',
      'https://example.com/shop/wp-json/wc/v3/orders',
    );
  });

  test('a plain http baseUrl is refused unless allowed', () async {
    for (final base in ['http://example.com', 'HTTP://example.com']) {
      expect(() => server.admin(baseUrl: base), throwsArgumentError);
    }

    await server
        .admin(baseUrl: 'http://localhost:8080', allowInsecure: true)
        .request('GET', 'orders');

    expect(server.last.uri.scheme, 'http');
  });

  test('a baseUrl with credentials is refused without quoting it', () {
    for (final base in [
      'https://user:hunter2@example.com',
      'https://user:hunter2@exa mple.com:x',
      'https://example.com?consumer_secret=hunter2',
    ]) {
      expect(
        () => server.admin(baseUrl: base),
        throwsA(
          isA<ArgumentError>().having(
            (e) => '$e',
            'text',
            isNot(contains('hunter2')),
          ),
        ),
      );
    }
  });

  test('no key or password reaches an error text', () async {
    server.answer({
      'code': 'x_$consumerKey',
      'message': '$consumerKey $consumerSecret $_basic hunter2hunter2',
      'data': {
        'params': {'key': 'got $consumerSecret'},
      },
    }, status: 400);

    final error = await server
        .admin()
        .createCustomer(const AdminCustomerDraft(password: 'hunter2hunter2'))
        .then<Object>((_) => 'no error', onError: (Object e) => e);

    final validation = error as WooValidationException;
    final text = '$validation ${validation.code} ${validation.params}';
    for (final secret in [
      consumerKey,
      consumerSecret,
      _basic,
      'hunter2hunter2',
    ]) {
      expect(text, isNot(contains(secret)));
    }
    expect('${server.admin()}', isNot(contains(consumerKey)));
  });

  test('401 and a dead connection are typed and hold no key', () async {
    server.answer({'code': 'no', 'message': 'Denied'}, status: 401);
    await expectLater(
      server.admin().order(1),
      throwsA(isA<WooAuthException>()),
    );

    server.fail(DioExceptionType.connectionTimeout);
    await expectLater(
      server.admin().order(1),
      throwsA(
        isA<WooNetworkException>()
            .having((e) => e.timedOut, 'timedOut', isTrue)
            .having((e) => '$e', 'text', isNot(contains(consumerKey))),
      ),
    );
  });

  test('lists carry the totals', () async {
    server.answer(
      [
        {'id': 1},
      ],
      headers: {'X-WP-Total': '41', 'X-WP-TotalPages': '3'},
    );

    final page = await server.admin().products();

    expect((page.items.single.id, page.total, page.totalPages), (1, 41, 3));
  });
}
