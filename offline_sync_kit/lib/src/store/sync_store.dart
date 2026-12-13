import 'package:offline_sync_kit/src/store/completeness.dart';
import 'package:offline_sync_kit/src/store/scope_state.dart';

/// Everything the engine needs to remember between runs, keyed by dataset
/// `wire`. These 18 methods are the whole storage seam.
///
/// Rows live in the host's own tables behind a `DatasetHandler`. When they
/// share one executor with the store, [transaction] makes rows and cursor
/// atomic.
abstract interface class SyncStore {
  Future<String?> cursor(String wire);
  Future<void> setCursor(String wire, String? cursor);

  Future<ScopeState?> scope(String wire);
  Future<void> setScope(String wire, ScopeState? state);

  Future<String?> setting(String key);
  Future<void> setSetting(String key, String? value);

  Future<Completeness> completeness(String wire);

  /// When a pass of [wire] last finished (`markSynced*`); null if never. A
  /// failed, rejected or paused pass does not move it.
  Future<DateTime?> lastSyncedAt(String wire);

  Future<void> markStarted(String wire, DateTime at);
  Future<void> markSyncedComplete(String wire, DateTime at);
  Future<void> markSyncedIncomplete(String wire, DateTime at);
  Future<void> markError(String wire, DateTime at, String message);
  Future<void> markRejected(String wire, DateTime at, String message);
  Future<void> markPaused(String wire, DateTime at);
  Future<void> markFailed(String wire, DateTime at, String message);

  /// Datasets whose last mark is `started`: a pass that never finished.
  Future<Set<String>> interrupted();

  /// Forget that [wire] is replicated: cursor, scope and freshness to null,
  /// completeness partial.
  Future<void> invalidate(String wire, DateTime at);

  /// Runs [body] atomically: every write made through this store (and, for a
  /// database-backed store, through the host's tables) is kept if [body]
  /// returns and undone if it throws.
  Future<T> transaction<T>(Future<T> Function() body);
}
