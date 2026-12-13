@Tags(['integration'])
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:offline_sync_kit/drift.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import '../support/fixture_transport.dart';
import '../support/notes_database.dart';
import '../support/notes_handler.dart';

const afterPage2 = 'djI6MTc5NjExOTIwMjozOjA6MTc5NjExOTUwMA';
const afterEdit = 'djI6MTc5NjExOTgwMDoyOjA6MTc5NjExOTgwMA';
const afterTombstone = 'djI6MTc5NjExOTIwMjozOjE6MTc5NjExOTgwMA';
const afterScopeChange = 'c-scope-change';

void main() {
  late Directory dir;
  late File file;
  final opened = <NotesDatabase>[];

  setUp(() {
    dir = Directory.systemTemp.createTempSync('notes_replay_');
    file = File('${dir.path}/notes.sqlite');
  });
  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    dir.deleteSync(recursive: true);
  });

  /// A new engine over a new connection to the SAME file: what an app restart is.
  ({SyncEngine engine, NotesDatabase db, DriftSyncStore store}) boot(
    FixtureTransport transport,
  ) {
    final db = NotesDatabase(NativeDatabase(file));
    opened.add(db);
    final store = DriftSyncStore(db);
    final engine = SyncEngine(
      client: SyncClient(transport),
      store: store,
      datasets: [DatasetSpec('notes', NotesTableHandler(db))],
      env: SyncEnvironment(clock: () => DateTime.utc(2026, 12, 1, 10)),
    );
    return (engine: engine, db: db, store: store);
  }

  /// The golden tombstone page asked from [cursor] (its recorded request used
  /// the cursor of the first run; the engine now holds a later one).
  Exchange tombstoneFrom(String cursor) {
    final f = Fixture.load('pull_tombstone');
    return Exchange(
      f.path,
      {...f.query, 'cursor': cursor, 'limit': '2'},
      f.status,
      f.body,
    );
  }

  Future<Map<int, String>> titles(NotesDatabase db) async => {
    for (final n in await db.allNotes()) n.id: n.title,
  };

  test('bootstrap, two pages, edit, tombstone, scope change, restart', () async {
    // 1. Bootstrap + two pages + scope manifest.
    var t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.fixture('pull_first_page'),
      Exchange.fixture('pull_last_page_scoped'),
      Exchange.fixture('scope'),
    ], noRevisions: true);
    var rig = boot(t);
    var outcome = await rig.engine.sync();
    expect(t.drained, isTrue);
    expect(outcome.rowsApplied, {'notes': 3});
    expect(await titles(rig.db), {1: 'note 1', 2: 'note 2', 3: 'note 3'});
    expect(await rig.store.cursor('notes'), afterPage2);
    await rig.db.close();

    // 2. An edit: same id, new title; the unmoved scope needs no manifest.
    t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.fixture('pull_edit_row_version', limit: 2),
    ], noRevisions: true);
    rig = boot(t);
    await rig.engine.sync();
    expect(t.drained, isTrue);
    expect(await titles(rig.db), {
      1: 'note 1',
      2: 'note 2 edited',
      3: 'note 3',
    });
    expect(await rig.store.cursor('notes'), afterEdit);
    await rig.db.close();

    // 3. A tombstone: row 3 goes, the scope moved so the manifest is read.
    t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      tombstoneFrom(afterEdit),
      Exchange.scope(
        'notes',
        [1, 2],
        revision:
            '3d5e0e661cc881ea3eaa7e335582192ca67554194da936092d9f786cb9ab79fe',
      ),
    ], noRevisions: true);
    rig = boot(t);
    await rig.engine.sync();
    expect(t.drained, isTrue);
    expect(await titles(rig.db), {1: 'note 1', 2: 'note 2 edited'});
    expect(await rig.store.cursor('notes'), afterTombstone);
    await rig.db.close();

    // 4. Scope change: note 2 is no longer this user's; no tombstone, no row.
    t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.page(
        'notes',
        cursor: afterTombstone,
        next: afterScopeChange,
        scopeRevision: 'rev-4',
      ),
      Exchange.scope('notes', [1], revision: 'rev-4'),
    ], noRevisions: true);
    rig = boot(t);
    await rig.engine.sync();
    expect(t.drained, isTrue);
    expect(await titles(rig.db), {1: 'note 1'});
    expect((await rig.store.scope('notes'))!.revision, 'rev-4');
    await rig.db.close();

    // 5. A NEW engine on the SAME file resumes from the stored cursor: the
    //    only pull it may send carries that cursor, never page 1's request.
    t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.page('notes', cursor: afterScopeChange, scopeRevision: 'rev-4'),
    ], noRevisions: true);
    rig = boot(t);
    expect(await rig.store.cursor('notes'), afterScopeChange);
    expect(await titles(rig.db), {1: 'note 1'}, reason: 'rows persisted');
    outcome = await rig.engine.sync();
    expect(t.drained, isTrue);
    expect(outcome.rowsApplied['notes'], 0);
    expect(
      t.requests.where((r) => r.startsWith('pull')),
      hasLength(1),
      reason: 'no re-pull of page 1',
    );
    expect(await titles(rig.db), {1: 'note 1'});
  });
}
