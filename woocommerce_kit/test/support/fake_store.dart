import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:woocommerce_kit/store.dart';

/// Records every request and answers with what was queued, or `{}`.
class FakeStore implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _answers = <ResponseBody Function()>[];

  RequestOptions get last => requests.last;

  /// The path under the Store API namespace of the last request.
  String get lastPath => last.uri.path.split('/wc/store/v1/').last;

  Object? get lastBody => last.data;

  void answer(
    Object? body, {
    int status = 200,
    Map<String, String> headers = const {},
  }) => _answers.add(
    () => ResponseBody.fromString(
      body is String ? body : jsonEncode(body),
      status,
      headers: {
        for (final MapEntry(:key, :value) in headers.entries) key: [value],
      },
    ),
  );

  void fail(DioExceptionType type) =>
      _answers.add(() => throw DioException(requestOptions: last, type: type));

  WooStoreClient client({
    String baseUrl = 'https://example.com',
    CartTokenStore? cartTokens,
    WooHeaders? headers,
  }) => WooStoreClient(
    baseUrl: baseUrl,
    cartTokens: cartTokens,
    headers: headers,
    dio: Dio()..httpClientAdapter = this,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _answers.isEmpty
        ? ResponseBody.fromString('{}', 200)
        : _answers.removeAt(0)();
  }

  @override
  void close({bool force = false}) {}
}
