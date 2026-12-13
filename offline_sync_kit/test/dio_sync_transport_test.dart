import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:offline_sync_kit/dio.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fixture_transport.dart';

/// A local server that answers a request with the golden fixture named by the
/// handler and records the headers it saw.
void main() {
  late HttpServer server;
  late String base;
  final seen = <HttpRequest>[];
  final headers = <String, String?>{};
  Future<void> Function(HttpRequest) respond = (r) async {};

  setUp(() async {
    seen.clear();
    headers.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://${server.address.host}:${server.port}/api/sync';
    server.listen((request) async {
      seen.add(request);
      headers
        ..['authorization'] = request.headers.value('authorization')
        ..['contract'] = request.headers.value('x-sync-contract');
      await respond(request);
      await request.response.close();
    });
  });
  tearDown(() => server.close(force: true));

  Future<void> serve(HttpRequest r, String fixture) async {
    final f = Fixture.load(fixture);
    r.response
      ..statusCode = f.status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(f.body));
  }

  DioSyncTransport transport({
    String? token = 'tok',
    int contract = 1,
    BaseOptions? options,
  }) => DioSyncTransport(
    Dio((options ?? BaseOptions())..baseUrl = base),
    token: () async => token,
    contract: contract,
  );

  test(
    'sends Bearer, X-Sync-Contract and the query; decodes the body',
    () async {
      respond = (r) => serve(r, 'pull_first_page');
      final answer = await transport().get(
        'pull',
        query: {'entity': 'notes', 'limit': 2},
      );

      expect(answer.status, 200);
      expect(
        (answer.body! as Map<String, Object?>)['data'],
        containsPair('entity', 'notes'),
      );
      expect(headers, {'authorization': 'Bearer tok', 'contract': '1'});
      expect(seen.single.uri.path, '/api/sync/pull');
      expect(seen.single.uri.queryParameters, {
        'entity': 'notes',
        'limit': '2',
      });
    },
  );

  test('no token: no Authorization header; contract is configurable', () async {
    respond = (r) => serve(r, 'bootstrap');
    await transport(token: null, contract: 99).get('bootstrap');
    expect(headers, {'authorization': null, 'contract': '99'});
  });

  for (final name in [
    'err_403',
    'err_409_reset',
    'err_422_expired',
    'err_423',
    'err_426',
  ]) {
    test('$name is returned, not thrown', () async {
      respond = (r) => serve(r, name);
      final answer = await transport().get('pull');
      final f = Fixture.load(name);
      expect(answer.status, f.status);
      expect(answer.body, f.body);
    });
  }

  test('a non-JSON 502 is an answer with the text as body', () async {
    respond = (r) async {
      r.response
        ..statusCode = 502
        ..headers.contentType = ContentType.html
        ..write('<html>bad gateway</html>');
    };
    final answer = await transport().get('pull');
    expect(answer.status, 502);
    expect(answer.body, '<html>bad gateway</html>');
  });

  test('an empty body is null', () async {
    respond = (r) async {
      r.response.statusCode = 204;
    };
    expect((await transport().get('pull')).body, isNull);
  });

  test('a baseUrl with a trailing slash gives the same path', () async {
    respond = (r) => serve(r, 'bootstrap');
    final t = DioSyncTransport(
      Dio(BaseOptions(baseUrl: '$base/')),
      token: () async => 't',
    );
    await t.get('bootstrap');
    expect(seen.single.uri.path, '/api/sync/bootstrap');
  });

  test('a refused connection is SyncOfflineException', () async {
    final port = server.port;
    await server.close(force: true);
    final t = DioSyncTransport(
      Dio(BaseOptions(baseUrl: 'http://127.0.0.1:$port')),
      token: () async => 't',
    );
    await expectLater(t.get('pull'), throwsA(isA<SyncOfflineException>()));
  });

  test('a receive timeout is SyncOfflineException', () async {
    final hold = Completer<void>();
    respond = (r) => hold.future;
    final t = transport(
      options: BaseOptions(receiveTimeout: const Duration(milliseconds: 150)),
    );
    await expectLater(t.get('pull'), throwsA(isA<SyncOfflineException>()));
    hold.complete();
  });

  test(
    'SyncClient over it maps the 426 fixture to its typed exception',
    () async {
      respond = (r) => serve(r, 'err_426');
      await expectLater(
        SyncClient(transport(contract: 99)).bootstrap(),
        throwsA(isA<SyncContractUnsupported>()),
      );
    },
  );
}
