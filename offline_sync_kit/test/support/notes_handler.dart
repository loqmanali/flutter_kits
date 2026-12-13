import 'package:offline_sync_kit/offline_sync_kit.dart';

import 'notes_database.dart';

/// Rows in the consumer's `notes` table, in the SAME database (and executor)
/// as the store, so [SyncStore.transaction] covers them.
class NotesTableHandler implements ScopedDatasetHandler {
  NotesTableHandler(this.db);

  final NotesDatabase db;

  @override
  Future<void> applyChanges(List<WireRow> rows) async {
    for (final row in rows) {
      await db.customStatement(
        'INSERT OR REPLACE INTO notes (id, title, body, row_version) '
        'VALUES (?, ?, ?, ?)',
        [
          row['id']! as int,
          '${row['title']}',
          row['body'] as String?,
          int.tryParse('${row['row_version']}') ?? 0,
        ],
      );
    }
  }

  @override
  Future<int> applyDeletes(List<Object> ids) async {
    var removed = 0;
    for (final id in ids.cast<int>()) {
      removed += await db.customUpdate('DELETE FROM notes WHERE id = $id');
    }
    return removed;
  }

  @override
  Future<int> heldRowCount() async => (await db.allNotes()).length;

  @override
  Future<void> reset() => db.customStatement('DELETE FROM notes');

  @override
  Future<void> retainAuthorized(Set<Object> authorized) => db.customStatement(
    'DELETE FROM notes WHERE id NOT IN (${authorized.cast<int>().join(',')})',
  );

  @override
  Future<Set<Object>> missingFrom(Set<Object> authorized) async {
    final held = {for (final n in await db.allNotes()) n.id};
    return {
      for (final id in authorized)
        if (!held.contains(id)) id,
    };
  }
}
