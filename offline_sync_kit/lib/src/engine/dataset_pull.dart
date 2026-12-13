import 'package:offline_sync_kit/src/contract/pull_page.dart';
import 'package:offline_sync_kit/src/contract/sync_flags.dart';
import 'package:offline_sync_kit/src/engine/pages_result.dart';
import 'package:offline_sync_kit/src/engine/scope_reconcile.dart';
import 'package:offline_sync_kit/src/engine/sync_environment.dart';
import 'package:offline_sync_kit/src/engine/sync_outcome.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';
import 'package:offline_sync_kit/src/registry/dataset_spec.dart';
import 'package:offline_sync_kit/src/replica/emission_gate.dart';
import 'package:offline_sync_kit/src/store/completeness.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';
import 'package:offline_sync_kit/src/transport/sync_client.dart';

/// How one dataset's pass ended (errors are thrown instead).
final class DatasetPullResult {
  const DatasetPullResult(
    this.rows, {
    required this.paused,
    this.complete = false,
  });

  final int rows;
  final bool paused;

  /// The replica now holds the whole authorised set.
  final bool complete;
}

/// One dataset's pass: the page loop (by `next_cursor` until `has_more` is
/// false, each page's rows, tombstones and new cursor in one transaction),
/// then, for a scoped dataset, the scope reconcile, then the final mark.
class DatasetPull {
  DatasetPull({
    required this.spec,
    required this.scoped,
    required this.client,
    required this.store,
    required this.config,
    required this.env,
    required this.isCancelled,
    this.gate,
    this.onProgress,
  });

  final DatasetSpec spec;

  /// From the handshake: the dataset has a scope to reconcile.
  final bool scoped;
  final SyncClient client;
  final SyncStore store;
  final SyncConfig config;
  final SyncEnvironment env;
  final bool Function() isCancelled;
  final ReplicaEmissionGate? gate;
  final void Function(SyncProgress)? onProgress;

  String get _wire => spec.wire;

  /// The whole pass runs with the dataset's replica emissions held; released
  /// when it ends, whether it finished or threw.
  Future<DatasetPullResult> run() {
    final g = gate;
    return g == null ? _run() : g.guard(_wire, _run);
  }

  Future<DatasetPullResult> _run() async {
    await store.markStarted(_wire, env.clock());
    try {
      return await _pass();
    } catch (e) {
      final at = env.clock();
      switch (e) {
        case SyncOfflineException():
          await store.markFailed(_wire, at, '$e');
        case SyncForbidden():
          await store.markRejected(_wire, at, '$e');
        case SyncDisabled() || SyncUnauthorized() || SyncContractUnsupported():
          break; // the whole run stops; nothing is wrong with this dataset
        default:
          await store.markError(_wire, at, '$e');
          env.logger.error('pull $_wire failed', e);
      }
      rethrow;
    }
  }

  Future<DatasetPullResult> _pass() async {
    final wasWhole = await store.completeness(_wire) == Completeness.complete;
    final pages = await _pages();
    if (pages.paused) return DatasetPullResult(pages.rows, paused: true);
    var applied = pages.rows;
    var whole = true;
    if (scoped) {
      onProgress?.call(
        SyncProgress(_wire, applied, phase: SyncPhase.reconciling),
      );
      final reconciled =
          await ScopeReconcile(
            spec: spec,
            client: client,
            store: store,
            env: env,
          ).run(
            lastPageRevision: pages.scopeRevision,
            wasWhole: wasWhole,
            repull: _pages,
          );
      applied += reconciled.rows;
      if (reconciled.paused) return DatasetPullResult(applied, paused: true);
      whole = reconciled.whole;
    }
    final at = env.clock();
    whole
        ? await store.markSyncedComplete(_wire, at)
        : await store.markSyncedIncomplete(_wire, at);
    return DatasetPullResult(applied, paused: false, complete: whole);
  }

  Future<PagesResult> _pages() async {
    final handler = spec.handler;
    var cursor = await store.cursor(_wire);
    final held = await handler.heldRowCount();
    var applied = 0;
    var resetDone = false;
    var expiredDone = false;
    String? scopeRevision;

    while (true) {
      if (isCancelled()) {
        await store.markPaused(_wire, env.clock());
        return PagesResult(applied, paused: true);
      }
      final PullPage page;
      try {
        page = await client.pull(
          _wire,
          cursor: cursor,
          limit: config.pullBatchSize,
        );
      } on SyncCursorReset {
        // The server wiped the dataset: rows that vanished in the rebuild can
        // never arrive as tombstones, so drop the replica, then baseline.
        if (resetDone) rethrow;
        resetDone = true;
        await store.transaction(() async {
          await handler.reset();
          await store.invalidate(_wire, env.clock());
        });
        cursor = null;
        continue;
      } on SyncCursorExpired {
        // Rows are kept: a baseline re-pull upserts them and brings every
        // tombstone still inside retention.
        if (expiredDone || cursor == null) rethrow;
        expiredDone = true;
        await store.setCursor(_wire, null);
        cursor = null;
        continue;
      }

      // Rows, tombstones and the cursor move together or not at all.
      await store.transaction(() async {
        if (page.changes.isNotEmpty) await handler.applyChanges(page.changes);
        if (page.deleted.isNotEmpty) {
          await handler.applyDeletes(page.deletedIds);
        }
        final next = page.nextCursor;
        if (next != null) await store.setCursor(_wire, next);
      });

      applied += page.changes.length;
      scopeRevision = page.scopeRevision ?? scopeRevision;
      onProgress?.call(SyncProgress(_wire, held + applied));
      if (!page.hasMore) break;
      if (page.nextCursor == null || page.nextCursor == cursor) {
        throw SyncProtocolException('$_wire: has_more without a new cursor');
      }
      cursor = page.nextCursor;
    }

    return PagesResult(applied, paused: false, scopeRevision: scopeRevision);
  }
}
