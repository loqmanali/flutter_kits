import 'dart:async';

import 'package:offline_sync_kit/src/engine/sync_environment.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';
import 'package:offline_sync_kit/src/replica/closed_store_signal.dart';
import 'package:offline_sync_kit/src/replica/emission_gate.dart';
import 'package:offline_sync_kit/src/replica/failure_tally.dart';
import 'package:offline_sync_kit/src/replica/replica_freshness.dart';
import 'package:offline_sync_kit/src/replica/replica_snapshot.dart';
import 'package:offline_sync_kit/src/replica/replica_status.dart';
import 'package:offline_sync_kit/src/store/completeness.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';

/// The longest a metadata read (completeness, last sync) may hold an emission.
/// Reason: a busy executor must not keep rows off the screen. Past it the
/// conservative answer is used: completeness unknown, no age.
const Duration kReplicaMetadataWait = Duration(milliseconds: 500);

/// Offline-first reads. A screen watches a dataset's local rows; the reader
/// emits them at once, refreshes in the background when they are due, and
/// reports what is known about them. Instance-based: the failure tally and
/// the single in-flight refresh per dataset live here, shared by every watch
/// of this reader.
///
/// The stream never throws: a failure becomes the snapshot's [ReplicaStatus]
/// (and `error`). It completes when the consumer cancels, when the local
/// stream ends, on a terminal [ReplicaStatus.blocked], or when the store is
/// closed ([ClosedStoreSignal]).
class ReplicaReader {
  ReplicaReader({
    required this.store,
    required this.refresh,
    this.env = const SyncEnvironment(),
    this.freshness = const ReplicaFreshness(),
    this.gate,
    FailureTally? tally,
  }) : tally = tally ?? FailureTally();

  final SyncStore store;

  /// Pulls [wire] into the local store (typically `engine.sync(only: {wire})`
  /// through a `PullQueue`). Throws the typed `SyncException` on failure.
  final Future<void> Function(String wire) refresh;
  final SyncEnvironment env;
  final ReplicaFreshness freshness;
  final ReplicaEmissionGate? gate;
  final FailureTally tally;

  final _inFlight = <String, Future<Object?>>{};
  final _lastAttempt = <String, DateTime>{};

  /// [local] is the host's `watch()` of the dataset's rows. [hasContent] says
  /// whether a value holds anything (an empty value is an answer only when the
  /// replica is known to be whole, or after the server answered).
  Stream<ReplicaSnapshot<T>> watch<T extends Object>(
    String wire, {
    required Stream<T?> local,
    required bool Function(T) hasContent,
  }) {
    late final StreamController<ReplicaSnapshot<T>> out;
    StreamSubscription<void>? sub;
    var closed = false;
    var refreshing = false;
    var answered = false;
    ReplicaStatus? failure;
    Object? failureError;
    T? current;
    var hasCurrent = false;
    var whole = Completeness.partial;
    DateTime? cachedAt;

    Future<void> close() async {
      if (closed) return;
      closed = true;
      await sub?.cancel();
      if (!out.isClosed) await out.close();
    }

    void emit({bool terminal = false}) {
      if (closed || !hasCurrent && !terminal) return;
      final has = current != null && hasContent(current as T);
      final usable =
          current != null &&
          (has || whole == Completeness.complete || answered);
      var status = failure ?? ReplicaStatus.ok;
      if (!usable &&
          (status == ReplicaStatus.offline || status == ReplicaStatus.stale)) {
        status = ReplicaStatus.notAvailableOffline;
      }
      out.add(
        ReplicaSnapshot<T>(
          value: terminal ? null : (usable ? current : null),
          cachedAt: cachedAt,
          status: status,
          refreshing: refreshing,
          hasContent: !terminal && usable && has,
          consecutiveRefreshFailures: tally.count(wire),
          error: failureError,
        ),
      );
      if (terminal) unawaited(close());
    }

    /// Applies a failed refresh to the snapshot state; true when terminal.
    bool onFailure(Object error) {
      failureError = error;
      switch (error) {
        case SyncOfflineException():
          failure = ReplicaStatus.offline;
        case TimeoutException():
          failure = ReplicaStatus.stale;
        case SyncUnauthorized() || SyncForbidden():
          failure = ReplicaStatus.blocked;
          return true;
        default:
          failure = ReplicaStatus.serverUnavailable;
      }
      return false;
    }

    Future<void> runRefresh() async {
      final error = await _shared(wire);
      if (closed) return;
      refreshing = false;
      if (error == null) {
        answered = true;
        failure = null;
        failureError = null;
      } else if (ClosedStoreSignal.matches(error)) {
        return close();
      } else if (onFailure(error)) {
        return emit(terminal: true);
      }
      try {
        cachedAt = await _bounded(store.lastSyncedAt(wire), null);
      } catch (e) {
        if (ClosedStoreSignal.matches(e)) return close();
      }
      emit();
    }

    bool isDue() => freshness.isDue(
      wire,
      completeness: whole,
      cachedAt: cachedAt,
      now: env.clock(),
      lastAttempt: _lastAttempt[wire],
    );

    var opened = false;
    Future<void> onLocal(T? value) async {
      if (closed) return;
      try {
        // Both reads at once: the bound is one wait, not two.
        final cf = _bounded(store.completeness(wire), Completeness.partial);
        final af = _bounded<DateTime?>(store.lastSyncedAt(wire), null);
        await Future.wait<Object?>([cf, af]);
        final c = await cf;
        final at = await af;
        if (closed) return;
        current = value;
        hasCurrent = true;
        whole = c;
        cachedAt = at;
      } catch (e) {
        if (ClosedStoreSignal.matches(e)) return close();
        rethrow;
      }
      if (!opened) {
        opened = true;
        // The local value goes out first; a refresh never delays it. Offline
        // is said at once and nothing is requested.
        final online = env.isOnline();
        if (!online) failure = ReplicaStatus.offline;
        refreshing = online && isDue();
        emit();
        if (refreshing) unawaited(runRefresh());
        return;
      }
      emit();
    }

    void onError(Object error, StackTrace stack) {
      if (closed) return;
      if (ClosedStoreSignal.matches(error)) {
        unawaited(close());
        return;
      }
      failureError = error;
      current = null;
      hasCurrent = true;
      failure = ReplicaStatus.notAvailableOffline;
      emit();
    }

    out = StreamController<ReplicaSnapshot<T>>(
      onListen: () {
        final source = gate == null
            ? local.asyncMap(onLocal)
            : gate!.coalesce<T?, void>(wire, local, onLocal);
        sub = source.listen(
          null,
          onError: onError,
          onDone: () => unawaited(close()),
        );
      },
      onCancel: () async {
        closed = true;
        await sub?.cancel();
      },
    );
    return out.stream;
  }

  /// One refresh per dataset at a time; a second caller awaits the first. The
  /// outcome (null on success) is recorded in the tally exactly once.
  Future<Object?> _shared(String wire) => _inFlight[wire] ??= () async {
    _lastAttempt[wire] = env.clock();
    try {
      await refresh(wire);
      tally.succeeded(wire);
      return null;
    } catch (error) {
      tally.failed(wire);
      return error;
    } finally {
      unawaited(_inFlight.remove(wire));
    }
  }();

  /// [read] or [fallback] once [kReplicaMetadataWait] has passed.
  static Future<R> _bounded<R>(Future<R> read, R fallback) =>
      read.timeout(kReplicaMetadataWait, onTimeout: () => fallback);
}
