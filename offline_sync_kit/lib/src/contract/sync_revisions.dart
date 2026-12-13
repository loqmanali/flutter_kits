import 'package:offline_sync_kit/src/contract/json_read.dart';

/// `GET revisions?data=1&entities=...`. All tokens are opaque.
final class SyncRevisions {
  const SyncRevisions({
    required this.revisions,
    required this.dataRevisions,
    required this.serverTime,
  });

  /// What a server without a `revisions` endpoint is taken to have said.
  SyncRevisions.none()
    : revisions = const {},
      dataRevisions = const {},
      serverTime = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  factory SyncRevisions.fromJson(Map<String, Object?> json) {
    const at = 'revisions';
    return SyncRevisions(
      revisions: stringMap(json, 'revisions', at),
      dataRevisions: stringMap(json, 'data_revisions', at),
      serverTime: requiredTime(json, 'server_time', at),
    );
  }

  /// Scope fingerprint per scoped dataset.
  final Map<String, String> revisions;

  /// Data fingerprint per dataset; empty when the server sends none.
  final Map<String, String> dataRevisions;
  final DateTime serverTime;
}
