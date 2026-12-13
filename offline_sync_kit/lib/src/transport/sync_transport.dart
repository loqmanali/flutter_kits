import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';

/// What came back: the status and the decoded JSON (or null / text when the
/// body was not JSON). A 4xx is an answer, not an error.
final class SyncHttpResponse {
  const SyncHttpResponse(this.status, this.body);

  final int status;
  final Object? body;
}

/// The only door to the network. The implementation owns the Bearer token and
/// the `X-Sync-Contract` header; the kit sets no auth itself.
abstract interface class SyncTransport {
  /// GET [path] (relative to the sync base path) with [query].
  ///
  /// Never throws on a 4xx/5xx answer; throws [SyncOfflineException] when
  /// there was no answer at all.
  Future<SyncHttpResponse> get(
    String path, {
    Map<String, Object?> query = const {},
  });
}
