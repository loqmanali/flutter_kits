import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dio/dio.dart';

final redactor = Redactor(salt: 'test-salt', apiHost: 'api.example.com');

/// A JWT with [payload] and a made-up signature.
String jwt(Map<String, Object?> payload) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${part({'alg': 'RS256', 'typ': 'JWT'})}.${part(payload)}.c2lnbmF0dXJlLXZhbHVl';
}

typedef Answer = FutureOr<ResponseBody> Function(
  RequestOptions options,
  Future<void>? cancel,
);

/// The adapter under the recorder: answers what the test tells it to.
class Scripted implements HttpClientAdapter {
  Scripted(this.answer);
  final Answer answer;
  final List<RequestOptions> seen = [];
  bool? closedWith;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return answer(options, cancelFuture);
  }

  @override
  void close({bool force = false}) => closedWith = force;
}

const jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

ResponseBody jsonBody(Object? body, {int status = 200}) => ResponseBody(
  Stream.value(utf8.encode(jsonEncode(body))),
  status,
  headers: jsonHeaders,
);

RequestOptions req({
  String method = 'GET',
  String path = '/profile',
  Object? data,
  Map<String, dynamic>? headers,
  Map<String, dynamic>? query,
  Map<String, dynamic>? extra,
}) => RequestOptions(
  baseUrl: 'https://api.example.com/v1',
  path: path,
  method: method,
  data: data,
  headers: headers,
  queryParameters: query,
  extra: extra,
);

Future<Uint8List> drain(ResponseBody body) async {
  final all = BytesBuilder();
  await body.stream.forEach(all.add);
  return all.takeBytes();
}

/// A recorder over [inner] with its store, ready to send requests.
class Rig {
  Rig(
    HttpClientAdapter inner, {
    int maxParseBytes = 1024 * 1024,
    int maxBodyChars = 128 * 1024,
    Duration unlistened = const Duration(seconds: 30),
    DateTime Function()? clock,
  }) : log = InAppDevLog(
         redactor: redactor,
         maxParseBytes: maxParseBytes,
         maxBodyChars: maxBodyChars,
         unlistenedBodyTimeout: unlistened,
         clock: clock,
       ) {
    adapter = log.record(inner);
  }

  final InAppDevLog log;
  late final HttpClientAdapter adapter;

  DevLogStore get store => log.store;
  List<ApiCall> get calls => store.snapshot().whereType<ApiCall>().toList();
  ApiCall get call => calls.single;
  List<AppEvent> get events => store.snapshot().whereType<AppEvent>().toList();

  /// Sends [options] and reads the whole answer, as Dio would; then waits for
  /// the log's own background work.
  Future<Uint8List> send(RequestOptions options) async {
    final bytes = await drain(await adapter.fetch(options, null, null));
    await store.settled;
    return bytes;
  }
}
