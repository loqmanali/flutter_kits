import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:offline_sync_kit/drift.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/bare_database.dart';
import 'support/notes_database.dart';
import 'support/notes_handler.dart';

final _t0 = DateTime.utc(2026, 12, 1, 10);

void main() {
  late NotesDatabase db;
  late DriftSyncStore store;
  late NotesTableHandler handler;

  setUp(() {
    db = NotesDatabase(NativeDatabase.memory());
    store = DriftSyncStore(db);
    handler = NotesTableHandler(db);
  });
  tearDown(() => db.close());

  Future<int> noteCount() async => (await db.allNotes()).length;

  group('atomicity with the consumer tables', () {
    test('rows and cursor commit together', () async {
      await store.transaction(() async {
        await handler.applyChanges([
          {'id': 1, 'title': 'a'},
        ]);
        await store.setCursor('notes', 'c1');
      });
      expect(await noteCount(), 1);
      expect(await store.cursor('notes'), 'c1');
    });

    test('a throw after both writes undoes the row AND the cursor', () async {
      await store.setCursor('notes', 'old');
      await expectLater(
        store.transaction(() async {
          await handler.applyChanges([
            {'id': 1, 'title': 'a'},
          ]);
          await store.setCursor('notes', 'new');
          throw StateError('disk full');
        }),
        throwsStateError,
      );
      expect(await noteCount(), 0);
      expect(await store.cursor('notes'), 'old');
    });
  });

  group('SyncKitMigrations', () {
    // A host database that never declared the kit tables.
    Future<BareDatabase> bareDb() async {
      final bare = BareDatabase(NativeDatabase.memory());
      await bare.customSelect('select 1').get();
      return bare;
    }

    test(
      'schemaVersion is 1',
      () => expect(SyncKitMigrations.schemaVersion, 1),
    );

    test('create builds tables the store can use', () async {
      final bare = await bareDb();
      addTearDown(bare.close);
      await SyncKitMigrations.create(Migrator(bare));
      final s = DriftSyncStore(bare);
      await s.setCursor('notes', 'c');
      await s.setSetting('k', 'v');
      expect(await s.cursor('notes'), 'c');
      expect(await s.setting('k'), 'v');
    });

    test('is idempotent and upgrade from 0 equals create', () async {
      final bare = await bareDb();
      addTearDown(bare.close);
      await SyncKitMigrations.create(Migrator(bare));
      await SyncKitMigrations.create(Migrator(bare));
      await SyncKitMigrations.upgrade(Migrator(bare), 0, 1);
      await SyncKitMigrations.upgrade(Migrator(bare), 1, 1);
      final s = DriftSyncStore(bare);
      await s.setCursor('notes', 'c');
      expect(await s.cursor('notes'), 'c');
    });

    // Equality with the Drift declarations in `tables.dart` needs code
    // generation: `tool/check_drift_recipe.sh` checks it.
    test('the SQL tables have the pinned columns', () async {
      expect(await tableShape(db, 'sync_metadata'), [
        'entity_type:TEXT:1:1',
        'cursor:TEXT:0:0',
        'last_sync_started_at:INTEGER:0:0',
        'last_sync_completed_at:INTEGER:0:0',
        'last_sync_status:TEXT:0:0',
        'cache_completeness:TEXT:0:0',
        'scope_revision:TEXT:0:0',
        'scope_reconciled_at:INTEGER:0:0',
        'last_synced_at:INTEGER:0:0',
        'last_error:TEXT:0:0',
        'updated_at:INTEGER:1:0',
      ]);
      expect(await tableShape(db, 'sync_settings'), [
        'key:TEXT:1:1',
        'value:TEXT:1:0',
        'updated_at:INTEGER:1:0',
      ]);
    });
  });

  test('a store over the same file sees what another wrote', () async {
    await store.markSyncedComplete('notes', _t0);
    expect(
      await DriftSyncStore(db).completeness('notes'),
      Completeness.complete,
    );
  });
}

/// (name, type, notnull, pk) per column: what a reader of the table sees.
Future<List<String>> tableShape(GeneratedDatabase d, String table) async {
  final rows = await d.customSelect('PRAGMA table_info($table)').get();
  return [
    for (final r in rows)
      '${r.read<String>('name')}:${r.read<String>('type')}:'
          '${r.read<int>('notnull')}:${r.read<int>('pk')}',
  ];
}
