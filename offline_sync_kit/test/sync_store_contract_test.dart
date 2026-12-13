import 'package:drift/native.dart';
import 'package:offline_sync_kit/drift.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/notes_database.dart';
import 'support/sync_store_contract.dart';

void main() {
  syncStoreContract('InMemorySyncStore', () async => InMemorySyncStore());
  syncStoreContract('DriftSyncStore', () async {
    final db = NotesDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return DriftSyncStore(db);
  });
}
