import 'package:offline_sync_kit/src/contract/sync_flags.dart';
import 'package:offline_sync_kit/src/store/completeness.dart';

/// When a replica read refreshes in the background.
///
/// Due when the replica is not known to be whole (an empty result is no
/// answer then), or when the last finished pass is older than the dataset's
/// fresh window. Never due again inside the server's `pull_min_interval`
/// after a refresh was attempted.
final class ReplicaFreshness {
  const ReplicaFreshness({
    this.fresh = const Duration(minutes: 2),
    this.perDataset = const {},
    this.config = const SyncConfig(),
  });

  /// How long a finished pass counts as current, unless [perDataset] says.
  final Duration fresh;

  /// Fresh windows by dataset wire (a reference list ages slower than a feed).
  final Map<String, Duration> perDataset;

  /// The handshake's `sync_config`; its `pull_min_interval_seconds` is the
  /// pacing floor.
  final SyncConfig config;

  Duration freshFor(String wire) => perDataset[wire] ?? fresh;

  Duration get minInterval => Duration(seconds: config.pullMinIntervalSeconds);

  bool isDue(
    String wire, {
    required Completeness completeness,
    required DateTime? cachedAt,
    required DateTime now,
    required DateTime? lastAttempt,
  }) {
    if (lastAttempt != null && now.difference(lastAttempt) < minInterval) {
      return false;
    }
    if (completeness != Completeness.complete || cachedAt == null) return true;
    return now.difference(cachedAt) > freshFor(wire);
  }
}
