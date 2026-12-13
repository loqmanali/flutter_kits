import 'package:offline_sync_kit/src/engine/pages_result.dart';
import 'package:offline_sync_kit/src/engine/sync_environment.dart';
import 'package:offline_sync_kit/src/registry/dataset_handler.dart';
import 'package:offline_sync_kit/src/registry/dataset_spec.dart';
import 'package:offline_sync_kit/src/store/scope_state.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';
import 'package:offline_sync_kit/src/transport/sync_client.dart';

/// How a scope reconcile ended.
final class ReconcileResult {
  const ReconcileResult({
    required this.whole,
    this.paused = false,
    this.rows = 0,
  });

  /// The replica holds exactly the authorised set.
  final bool whole;

  /// Cancelled during the re-baseline pass.
  final bool paused;

  /// Rows the re-baseline pass applied.
  final int rows;
}

/// The scope reconcile of one scoped dataset, after its pull pass:
///
/// fetch manifest, purge, reset the cursor if short, commit the revision, in
/// one transaction; then, if short, re-baseline once and check again. The kit
/// knows no entity names and no permission rules: the ids come from the
/// server and the handler does the deleting.
class ScopeReconcile {
  const ScopeReconcile({
    required this.spec,
    required this.client,
    required this.store,
    required this.env,
  });

  final DatasetSpec spec;
  final SyncClient client;
  final SyncStore store;
  final SyncEnvironment env;

  String get _wire => spec.wire;

  /// [lastPageRevision] is the `scope_revision` the last page carried;
  /// [wasWhole] whether the replica was complete before this pass;
  /// [repull] runs the page loop again (from the cursor reconcile reset).
  Future<ReconcileResult> run({
    required String? lastPageRevision,
    required bool wasWhole,
    required Future<PagesResult> Function() repull,
  }) async {
    final handler = spec.handler;
    if (handler is! ScopedDatasetHandler) {
      env.logger.warning('$_wire is scoped but its handler cannot purge');
      return const ReconcileResult(whole: false);
    }
    final stored = (await store.scope(_wire))?.revision;
    // The cheap path: an unmoved scope we already held whole needs no
    // manifest. An unmoved scope we were SHORT of does.
    if (wasWhole && stored != null && stored == lastPageRevision) {
      return const ReconcileResult(whole: true);
    }
    final manifest = await client.scope(_wire);
    if (wasWhole && stored == manifest.scopeRevision) {
      return const ReconcileResult(whole: true);
    }

    final ids = manifest.idSet(spec.idKind);
    final short = await store.transaction(() async {
      await handler.retainAuthorized(ids);
      final missing = await handler.missingFrom(ids);
      if (missing.isNotEmpty) {
        await store.setCursor(_wire, null);
        // A replica that was whole is not any more, and the re-baseline below
        // may never finish (offline, killed). `markPaused` is what takes
        // completeness away; `markStarted` keeps the pass on record.
        await store.markPaused(_wire, env.clock());
        await store.markStarted(_wire, env.clock());
      }
      // Last: the rows are right, so the revision may say so. It attests that
      // nothing unauthorised remains, not that everything arrived.
      await store.setScope(
        _wire,
        ScopeState(
          revision: manifest.scopeRevision,
          checkedAt: env.clock(),
          extra: manifest.extra,
        ),
      );
      return missing.isNotEmpty;
    });
    if (!short) return const ReconcileResult(whole: true);

    final pass = await repull();
    if (pass.paused) {
      return ReconcileResult(whole: false, paused: true, rows: pass.rows);
    }
    final stillMissing = await handler.missingFrom(ids);
    return ReconcileResult(whole: stillMissing.isEmpty, rows: pass.rows);
  }
}
