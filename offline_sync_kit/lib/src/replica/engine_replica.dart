import 'package:offline_sync_kit/src/engine/sync_engine.dart';
import 'package:offline_sync_kit/src/engine/sync_outcome.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';
import 'package:offline_sync_kit/src/replica/replica_freshness.dart';
import 'package:offline_sync_kit/src/replica/replica_reader.dart';
import 'package:offline_sync_kit/src/replica/replica_snapshot.dart';

final _readers = Expando<ReplicaReader>('engine replica reader');

extension EngineReplica on SyncEngine {
  /// The engine's one [ReplicaReader] (created on first use; a refresh is
  /// `sync(only: {wire})`; no answer at all is an offline failure). Build a
  /// [ReplicaReader] yourself to refresh through a `PullQueue` or to set the
  /// freshness windows.
  ReplicaReader get replicaReader => _readers[this] ??= ReplicaReader(
    store: store,
    env: env,
    gate: gate,
    freshness: const ReplicaFreshness(),
    refresh: (wire) async {
      final outcome = await sync(only: {wire});
      if (outcome.status == SyncRunStatus.offline) {
        throw const SyncOfflineException('no answer');
      }
    },
  );

  /// Watches [wire]'s local rows, offline-first.
  Stream<ReplicaSnapshot<T>> replica<T extends Object>(
    String wire, {
    required Stream<T?> local,
    required bool Function(T) hasContent,
  }) => replicaReader.watch<T>(wire, local: local, hasContent: hasContent);
}
