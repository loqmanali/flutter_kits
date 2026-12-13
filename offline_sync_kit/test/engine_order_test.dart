import 'package:drift/native.dart';
import 'package:offline_sync_kit/drift.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';
import 'support/golden_tokens.dart';
import 'support/notes_database.dart';
import 'support/notes_handler.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);

  test('requests go: handshake, revisions, pages, scope', () async {
    final t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.fixture('revisions'),
      Exchange.fixture('pull_first_page'),
      Exchange.fixture('pull_last_page_scoped'),
      Exchange.fixture('scope'),
    ]);
    await SyncEngine(
      client: SyncClient(t),
      store: InMemorySyncStore(),
      datasets: [DatasetSpec('notes', FakeScopedHandler())],
      env: SyncEnvironment(clock: () => now),
    ).sync();
    expect(t.drained, isTrue);
    expect(t.requests.map((r) => r.split(' ').first), [
      'bootstrap',
      'revisions',
      'pull',
      'pull',
      'scope',
    ]);
  });

  test(
    'the kill switch stops the run before schema tokens or revisions',
    () async {
      final store = InMemorySyncStore();
      final t = FixtureTransport([Exchange.handshake(enabled: false)]);
      await expectLater(
        SyncEngine(
          client: SyncClient(t),
          store: store,
          datasets: [DatasetSpec('notes', FakeHandler())],
        ).sync(),
        throwsA(isA<SyncDisabled>()),
      );
      expect(t.requests, hasLength(1));
      expect(await store.setting('dataset_schema.notes'), isNull);
    },
  );

  test('over a real Drift database: pull, reconcile, then skip', () async {
    final db = NotesDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = DriftSyncStore(db, clock: () => now);
    SyncEngine engine(FixtureTransport t) => SyncEngine(
      client: SyncClient(t),
      store: store,
      datasets: [DatasetSpec('notes', NotesTableHandler(db))],
      env: SyncEnvironment(clock: () => now),
    );

    final first = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.fixture('revisions'),
      Exchange.fixture('pull_first_page'),
      Exchange.fixture('pull_last_page_scoped'),
      Exchange.fixture('scope'),
    ]);
    await engine(first).sync();
    expect(first.drained, isTrue);
    expect(await db.allNotes(), hasLength(3));
    expect(await store.completeness('notes'), Completeness.complete);
    expect(await store.cursor('notes'), afterPage2);

    final second = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.fixture('revisions'),
    ]);
    final outcome = await engine(second).sync();
    expect(second.drained, isTrue);
    expect(outcome.skipped, ['notes']);
  });
}
