import 'dart:typed_data';

import 'package:api_kit/api_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers 401 unless the request carries `Bearer good`.
class _Server implements HttpClientAdapter {
  Future<void> Function(RequestOptions options)? onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await onFetch?.call(options);
    final ok = options.headers['Authorization'] == 'Bearer good';
    return ResponseBody.fromString('', ok ? 200 : 401);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late InMemoryAuthTokenStorage storage;
  late _Server server;
  late Dio dio;
  late int logouts;
  late int refreshes;

  setUp(() {
    ApiKitRuntime.resetForTesting();
    storage = InMemoryAuthTokenStorage();
    server = _Server();
    logouts = 0;
    refreshes = 0;
    ApiKitRuntime.use(
      tokenStorage: storage,
      onLogout: () async => logouts++,
    );
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = server;
    dio.interceptors.add(AuthInterceptor(dio: dio));
  });
  tearDown(ApiKitRuntime.resetForTesting);

  Future<void> signIn(String token) =>
      storage.saveTokens(accessToken: token, refreshToken: 'r-$token');

  void refreshReturns(String? token) {
    ApiKitRuntime.use(
      onRefreshToken: (_) async {
        refreshes++;
        // Long enough for a second 401 to queue behind this one.
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (token != null) await signIn(token);
        return token;
      },
    );
  }

  /// The request's error, or null on success. Fails instead of hanging.
  Future<DioException?> get(String path) => dio
      .get<dynamic>(path)
      .then<DioException?>((_) => null)
      .onError<DioException>((e, _) => e)
      .timeout(const Duration(seconds: 2));

  test('a 401 with no stored token does not fire logout', () async {
    expect((await get('/me'))?.response?.statusCode, 401);
    refreshReturns('good');
    expect((await get('/me'))?.response?.statusCode, 401);

    expect(logouts, 0);
    expect(refreshes, 0);
  });

  test('a late 401 from an older token keeps the new session', () async {
    await signIn('old');
    server.onFetch = (_) => signIn('new'); // signed in again meanwhile
    refreshReturns(null);

    expect((await get('/me'))?.response?.statusCode, 401);

    expect(logouts, 0);
    expect(refreshes, 0);
    expect(await storage.getAccessToken(), 'new');
  });

  test('a successful refresh retries every waiting request', () async {
    await signIn('old');
    refreshReturns('good');

    expect(await Future.wait([get('/a'), get('/b')]), [null, null]);
    expect(refreshes, 1);
    expect(logouts, 0);
  });

  test('queued requests are rejected with their own options', () async {
    await signIn('old');
    refreshReturns(null);

    final errors = await Future.wait([get('/a'), get('/b')]);

    expect(errors.map((e) => e?.requestOptions.path), ['/a', '/b']);
    expect(logouts, 1);
  });

  test('a throwing logout callback leaves no request hanging', () async {
    await signIn('old');
    refreshReturns(null);
    ApiKitRuntime.use(onLogout: () async => throw StateError('boom'));

    final errors = await Future.wait([get('/a'), get('/b')]);

    expect(errors.map((e) => e?.response?.statusCode), [401, 401]);
  });

  test('a throwing logout callback without refresh still completes', () async {
    await signIn('old');
    ApiKitRuntime.use(onLogout: () async => throw StateError('boom'));

    expect((await get('/a'))?.response?.statusCode, 401);
  });
}
