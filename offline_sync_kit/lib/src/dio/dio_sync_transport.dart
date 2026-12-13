import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';

/// [SyncTransport] over Dio. Sets `Authorization: Bearer <token>` (when the
/// callback gives one) and `X-Sync-Contract` on every request.
///
/// Paths are relative to `dio.options.baseUrl` (the sync base path, e.g.
/// `https://host/api/sync`; a missing trailing slash is added). A 4xx/5xx is
/// an answer and is returned; a connection error or a timeout is no answer
/// and throws [SyncOfflineException].
class DioSyncTransport implements SyncTransport {
  DioSyncTransport(this._dio, {required this.token, this.contract = 1});

  final Dio _dio;

  /// Read before every request, so a refreshed token is picked up at once.
  final Future<String?> Function() token;

  /// The contract version sent as `X-Sync-Contract`.
  final int contract;

  @override
  Future<SyncHttpResponse> get(
    String path, {
    Map<String, Object?> query = const {},
  }) async {
    final bearer = await token();
    final base = _dio.options.baseUrl;
    final url = base.isEmpty || path.startsWith('http')
        ? path
        : '${base.endsWith('/') ? base : '$base/'}$path';
    try {
      final response = await _dio.get<String>(
        url,
        queryParameters: query,
        options: Options(
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
          headers: {
            'Accept': 'application/json',
            'X-Sync-Contract': '$contract',
            if (bearer != null && bearer.isNotEmpty)
              'Authorization': 'Bearer $bearer',
          },
        ),
      );
      return SyncHttpResponse(response.statusCode ?? 0, _decode(response.data));
    } on DioException catch (e) {
      // ponytail: every Dio failure is "no answer"; with validateStatus open
      // and a plain body there is no badResponse or decode failure left.
      throw SyncOfflineException('${e.type.name}: ${e.message ?? e.error}');
    }
  }

  /// The JSON value, or the raw text when the body is not JSON (an HTML 502).
  static Object? _decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return raw;
    }
  }
}
