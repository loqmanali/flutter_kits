import 'package:offline_sync_kit/src/contract/json_read.dart';
import 'package:offline_sync_kit/src/contract/pull_page.dart';
import 'package:offline_sync_kit/src/contract/scope_manifest.dart';
import 'package:offline_sync_kit/src/contract/sync_handshake.dart';
import 'package:offline_sync_kit/src/contract/sync_revisions.dart';
import 'package:offline_sync_kit/src/errors/error_mapping.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';
import 'package:offline_sync_kit/src/transport/sync_transport.dart';

/// The read endpoints over a [SyncTransport]. Builds the requests exactly as
/// the golden fixtures' `request` blocks do and sets no auth itself.
class SyncClient {
  SyncClient(this._transport, {this.handshakePath = 'bootstrap'});

  final SyncTransport _transport;

  /// The handshake path is a setting; the default is `bootstrap`.
  final String handshakePath;

  Future<SyncHandshake> bootstrap() async =>
      SyncHandshake.fromJson(await _data(handshakePath));

  Future<PullPage> pull(
    String entity, {
    String? cursor,
    int? limit,
    bool withTotal = false,
  }) async => PullPage.fromJson(
    await _data('pull', {
      'entity': entity,
      'limit': ?limit,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      if (withTotal) 'with_total': 1,
    }),
  );

  /// A 404 means the server has no `revisions` endpoint: the answer is
  /// [SyncRevisions.none], so the caller pulls everything.
  Future<SyncRevisions> revisions(Iterable<String> entities) async {
    final response = await _transport.get(
      'revisions',
      query: {'data': 1, 'entities': entities.join(',')},
    );
    if (response.status == 404) return SyncRevisions.none();
    return SyncRevisions.fromJson(_unwrap('revisions', response));
  }

  Future<ScopeManifest> scope(String entity) async =>
      ScopeManifest.fromJson(await _data('scope', {'entity': entity}));

  /// The `data` object of a success answer; a typed exception otherwise.
  Future<Map<String, Object?>> _data(
    String path, [
    Map<String, Object?> query = const {},
  ]) async => _unwrap(path, await _transport.get(path, query: query));

  Map<String, Object?> _unwrap(String path, SyncHttpResponse response) {
    final body = response.body;
    final ok = response.status >= 200 && response.status < 300;
    if (!ok) throw mapSyncError(response);
    if (body is! Map<String, Object?> || body['success'] != true) {
      throw SyncProtocolException('$path: answer is not a success envelope');
    }
    return asObject(body['data'], '$path.data');
  }
}
