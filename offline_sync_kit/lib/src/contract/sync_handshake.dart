import 'package:offline_sync_kit/src/contract/dataset_contract.dart';
import 'package:offline_sync_kit/src/contract/json_read.dart';
import 'package:offline_sync_kit/src/contract/sync_flags.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';

/// The handshake answer (`data` of `GET bootstrap`).
final class SyncHandshake {
  const SyncHandshake({
    required this.contractVersion,
    required this.serverTime,
    required this.datasets,
    required this.flags,
    required this.config,
    required this.enabledModules,
    required this.cursors,
  });

  factory SyncHandshake.fromJson(Map<String, Object?> json) {
    const at = 'handshake';
    final datasets = asObject(json['datasets'], '$at.datasets');
    final modules = optional<List<Object?>>(json, 'enabled_modules', at);
    return SyncHandshake(
      contractVersion: required<int>(json, 'contract_version', at),
      serverTime: requiredTime(json, 'server_time', at),
      datasets: {
        for (final e in datasets.entries)
          e.key: DatasetContract.fromJson(e.value, '$at.datasets.${e.key}'),
      },
      flags: SyncFlags.fromJson(json['feature_flags']),
      config: SyncConfig.fromJson(json['sync_config']),
      enabledModules: [
        for (final m in modules ?? const <Object?>[])
          m is String
              ? m
              : throw const SyncProtocolException('handshake.enabled_modules'),
      ],
      cursors: stringMap(json, 'cursors', at),
    );
  }

  final int contractVersion;
  final DateTime serverTime;
  final Map<String, DatasetContract> datasets;
  final SyncFlags flags;
  final SyncConfig config;
  final List<String> enabledModules;

  /// Baseline cursor per readable dataset (opaque).
  final Map<String, String> cursors;
}
