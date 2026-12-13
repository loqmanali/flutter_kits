import 'package:offline_sync_kit/src/contract/json_read.dart';

/// `feature_flags` of the handshake. Only the kill switch is the kit's
/// business; every other key is a host flag and is ignored.
final class SyncFlags {
  const SyncFlags({this.offlineSyncEnabled = false});

  factory SyncFlags.fromJson(Object? raw) {
    if (raw == null) return const SyncFlags();
    final json = asObject(raw, 'feature_flags');
    return SyncFlags(
      offlineSyncEnabled:
          optional<bool>(json, 'offline_sync_enabled', 'feature_flags') ??
          false,
    );
  }

  /// Absent means off: a server that does not say it is on is treated as off.
  final bool offlineSyncEnabled;
}

/// `sync_config` of the handshake.
final class SyncConfig {
  const SyncConfig({
    this.batchSize = 100,
    this.pullBatchSize = 100,
    this.pullMinIntervalSeconds = 30,
    this.cursorTtlDays = 30,
  });

  factory SyncConfig.fromJson(Object? raw) {
    if (raw == null) return const SyncConfig();
    final json = asObject(raw, 'sync_config');
    const d = SyncConfig();
    int read(String key, int fallback) =>
        optional<int>(json, key, 'sync_config') ?? fallback;
    return SyncConfig(
      batchSize: read('batch_size', d.batchSize),
      pullBatchSize: read('pull_batch_size', d.pullBatchSize),
      pullMinIntervalSeconds: read(
        'pull_min_interval_seconds',
        d.pullMinIntervalSeconds,
      ),
      cursorTtlDays: read('cursor_ttl_days', d.cursorTtlDays),
    );
  }

  final int batchSize;
  final int pullBatchSize;
  final int pullMinIntervalSeconds;
  final int cursorTtlDays;
}
