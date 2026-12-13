import 'dart:async';

import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

/// A [ReplicaReader] over an in-memory store with a hand-driven local stream,
/// refresh and clock.
class ReplicaRig {
  ReplicaRig({this.online = true, FailureTally? tally, SyncStore? store})
    : store = store ?? InMemorySyncStore() {
    reader = ReplicaReader(
      store: this.store,
      env: SyncEnvironment(clock: () => now, isOnline: () => online),
      freshness: const ReplicaFreshness(
        config: SyncConfig(pullMinIntervalSeconds: 0),
      ),
      tally: tally,
      refresh: (wire) async {
        refreshed.add(wire);
        await refreshGate?.future;
        final error = refreshError;
        if (error != null) throw error;
        await this.store.markSyncedComplete(wire, now);
        onRefreshed?.call();
      },
    );
  }

  final SyncStore store;
  late final ReplicaReader reader;
  bool online;
  DateTime now = DateTime.utc(2026, 12, 12, 10);

  /// Every `refresh(wire)` call, in order.
  final refreshed = <String>[];

  /// Throws from the next refreshes when set.
  Object? refreshError;

  /// Holds every refresh until completed.
  Completer<void>? refreshGate;
  void Function()? onRefreshed;

  /// What a host's Drift `watch()` would push.
  final rows = StreamController<List<String>?>.broadcast();

  /// The current rows first, then every [push].
  Stream<List<String>?> local(List<String>? initial) async* {
    yield initial;
    yield* rows.stream;
  }

  Future<void> makeKnownFresh(String wire, {Duration age = Duration.zero}) =>
      store.markSyncedComplete(wire, now.subtract(age));

  /// Collects every snapshot; call `cancel` on the result to stop.
  ({
    List<ReplicaSnapshot<List<String>>> seen,
    List<Object> errors,
    Future<void> Function() cancel,
    Future<void> done,
  })
  watch(String wire, List<String>? initial, {Stream<List<String>?>? source}) {
    final seen = <ReplicaSnapshot<List<String>>>[];
    final errors = <Object>[];
    final finished = Completer<void>();
    final sub = reader
        .watch<List<String>>(
          wire,
          local: source ?? local(initial),
          hasContent: (v) => v.isNotEmpty,
        )
        .listen(seen.add, onError: errors.add, onDone: finished.complete);
    return (
      seen: seen,
      errors: errors,
      cancel: () async => sub.cancel(),
      done: finished.future,
    );
  }
}

Future<void> settle() async {
  for (var i = 0; i < 5; i++) {
    await pumpEventQueue();
  }
}
