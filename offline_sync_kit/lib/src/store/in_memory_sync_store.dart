import 'package:offline_sync_kit/src/store/completeness.dart';
import 'package:offline_sync_kit/src/store/scope_state.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';

/// A [SyncStore] in memory, for tests and for hosts that keep nothing on disk.
/// Its [transaction] is real: a throwing body leaves every write undone.
class InMemorySyncStore implements SyncStore {
  final _cursors = <String, String>{};
  final _scopes = <String, ScopeState>{};
  final _settings = <String, String>{};
  final _completeness = <String, Completeness>{};
  final _syncedAt = <String, DateTime>{};
  final _marks = <String, SyncMark>{};
  final _messages = <String, String>{};
  var _depth = 0;

  /// The last mark written for [wire], null if none.
  SyncMark? lastMark(String wire) => _marks[wire];

  /// The message of the last `error`/`rejected`/`failed` mark for [wire].
  String? lastMessage(String wire) => _messages[wire];

  @override
  Future<String?> cursor(String wire) async => _cursors[wire];

  @override
  Future<void> setCursor(String wire, String? cursor) async =>
      _put(_cursors, wire, cursor);

  @override
  Future<ScopeState?> scope(String wire) async => _scopes[wire];

  @override
  Future<void> setScope(String wire, ScopeState? state) async =>
      _put(_scopes, wire, state);

  @override
  Future<String?> setting(String key) async => _settings[key];

  @override
  Future<void> setSetting(String key, String? value) async =>
      _put(_settings, key, value);

  @override
  Future<Completeness> completeness(String wire) async =>
      _completeness[wire] ?? Completeness.partial;

  @override
  Future<DateTime?> lastSyncedAt(String wire) async => _syncedAt[wire];

  @override
  Future<void> markStarted(String wire, DateTime at) async =>
      _mark(wire, SyncMark.started);

  @override
  Future<void> markSyncedComplete(String wire, DateTime at) async {
    _completeness[wire] = Completeness.complete;
    _syncedAt[wire] = at;
    _mark(wire, SyncMark.synced);
  }

  @override
  Future<void> markSyncedIncomplete(String wire, DateTime at) async {
    _completeness[wire] = Completeness.partial;
    _syncedAt[wire] = at;
    _mark(wire, SyncMark.synced);
  }

  @override
  Future<void> markError(String wire, DateTime at, String message) async =>
      _mark(wire, SyncMark.error, message);

  @override
  Future<void> markRejected(String wire, DateTime at, String message) async =>
      _mark(wire, SyncMark.rejected, message);

  @override
  Future<void> markPaused(String wire, DateTime at) async {
    _completeness[wire] = Completeness.partial;
    _mark(wire, SyncMark.paused);
  }

  @override
  Future<void> markFailed(String wire, DateTime at, String message) async =>
      _mark(wire, SyncMark.failed, message);

  @override
  Future<Set<String>> interrupted() async => {
    for (final e in _marks.entries)
      if (e.value == SyncMark.started) e.key,
  };

  @override
  Future<void> invalidate(String wire, DateTime at) async {
    _cursors.remove(wire);
    _scopes.remove(wire);
    _syncedAt.remove(wire);
    _completeness[wire] = Completeness.partial;
  }

  /// A nested call joins the outer transaction (one atomic unit).
  // ponytail: no serialisation of overlapping transactions; the engine never
  // overlaps them. A database-backed store gets that from its executor.
  @override
  Future<T> transaction<T>(Future<T> Function() body) async {
    if (_depth > 0) return body();
    final undo = [
      _restorer(_cursors),
      _restorer(_scopes),
      _restorer(_settings),
      _restorer(_completeness),
      _restorer(_syncedAt),
      _restorer(_marks),
      _restorer(_messages),
    ];
    _depth++;
    try {
      return await body();
    } catch (_) {
      for (final restore in undo) {
        restore();
      }
      rethrow;
    } finally {
      _depth--;
    }
  }

  static void Function() _restorer<V>(Map<String, V> map) {
    final copy = {...map};
    return () => map
      ..clear()
      ..addAll(copy);
  }

  void _mark(String wire, SyncMark mark, [String? message]) {
    _marks[wire] = mark;
    _put(_messages, wire, message);
  }

  static void _put<V>(Map<String, V> map, String key, V? value) {
    if (value == null) {
      map.remove(key);
    } else {
      map[key] = value;
    }
  }
}
