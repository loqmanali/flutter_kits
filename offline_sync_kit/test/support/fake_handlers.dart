import 'package:offline_sync_kit/offline_sync_kit.dart';

/// Rows in a map, upserted by id like a real handler must.
class FakeHandler implements DatasetHandler {
  final rows = <Object, WireRow>{};
  var applyCalls = 0;
  var resets = 0;

  /// Runs inside every `applyChanges`, before the rows are written.
  void Function()? onApply;

  @override
  Future<void> applyChanges(List<WireRow> incoming) async {
    applyCalls++;
    onApply?.call();
    for (final row in incoming) {
      rows[row['id']!] = row;
    }
  }

  @override
  Future<int> applyDeletes(List<Object> ids) async {
    var removed = 0;
    for (final id in ids) {
      if (rows.remove(id) != null) removed++;
    }
    return removed;
  }

  @override
  Future<int> heldRowCount() async => rows.length;

  @override
  Future<void> reset() async {
    resets++;
    rows.clear();
  }
}

/// A [FakeHandler] for a scoped dataset; ids may be integers or strings.
class FakeScopedHandler extends FakeHandler implements ScopedDatasetHandler {
  /// Every id set `retainAuthorized` was called with.
  final retained = <Set<Object>>[];

  /// Makes `retainAuthorized` throw (to prove nothing else is committed).
  bool failRetain = false;

  @override
  Future<void> retainAuthorized(Set<Object> authorized) async {
    retained.add(authorized);
    if (failRetain) throw StateError('purge failed');
    rows.removeWhere((id, _) => !authorized.contains(id));
  }

  @override
  Future<Set<Object>> missingFrom(Set<Object> authorized) async => {
    for (final id in authorized)
      if (!rows.containsKey(id)) id,
  };
}

/// Keeps its rows INSIDE the [SyncStore] (as settings `row:<id>`), the way a
/// database-backed handler shares an executor with the store, so a rolled-back
/// transaction takes the rows with it. Fails after writing when [failAfterWrite].
class StoreBackedHandler implements DatasetHandler {
  StoreBackedHandler(this.store, {this.failAfterWrite = false});

  final SyncStore store;
  bool failAfterWrite;

  @override
  Future<void> applyChanges(List<WireRow> rows) async {
    for (final row in rows) {
      await store.setSetting('row:${row['id']}', '${row['title']}');
    }
    if (failAfterWrite) throw StateError('disk full');
  }

  @override
  Future<int> applyDeletes(List<Object> ids) async => 0;

  @override
  Future<int> heldRowCount() async => 0;

  @override
  Future<void> reset() async {}
}
