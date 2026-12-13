import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../test/support/fake_store.dart';

/// The package's recording adapter, answering by path instead of in order:
/// screens load side by side. Nothing reaches the network.
class RouteStore extends FakeStore {
  /// `'METHOD path-under-the-namespace'` to the body, or to (status, body).
  final routes = <String, Object?>{};

  RequestOptions sent(String route) =>
      requests.lastWhere((r) => _routeOf(r) == route);

  bool wasSent(String route) => requests.any((r) => _routeOf(r) == route);

  String _routeOf(RequestOptions r) =>
      '${r.method} ${r.uri.path.split(RegExp('/wc/(store/v1|v3)/')).last}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final body = routes[_routeOf(options)];
    final (status, json) = switch (body) {
      null => (404, {'code': 'no_route', 'message': _routeOf(options)}),
      (final int status, final Object? json) => (status, json),
      _ => (200, body),
    };
    answer(json, status: status);
    return super.fetch(options, requestStream, cancelFuture);
  }
}
