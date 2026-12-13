import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';

const afterPage2 = 'djI6MTc5NjExOTIwMjozOjA6MTc5NjExOTUwMA';
final t0 = DateTime.utc(2026, 12, 1, 10);

void main() {
  late InMemorySyncStore store;
  late FakeHandler notes;

  setUp(() {
    store = InMemorySyncStore();
    notes = FakeHandler();
  });

  SyncEngine engineOver(
    FixtureTransport transport, {
    DatasetHandler? handler,
  }) => SyncEngine(
    client: SyncClient(transport),
    store: store,
    datasets: [DatasetSpec('notes', handler ?? notes)],
    env: SyncEnvironment(clock: () => t0),
  );

  test('two pages: rows applied, cursor stored, progress reported', () async {
    final transport = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.fixture('pull_first_page'),
      Exchange.fixture('pull_last_page_scoped'),
      Exchange.scope('notes', [1, 2, 3]),
    ], noRevisions: true);
    final scoped = FakeScopedHandler();
    final progress = <int>[];
    final outcome = await engineOver(transport, handler: scoped).sync(
      onProgress: (p) {
        if (p.phase == SyncPhase.pulling) progress.add(p.rows);
      },
    );

    expect(transport.drained, isTrue);
    expect(outcome.status, SyncRunStatus.completed);
    expect(outcome.rowsApplied, {'notes': 3});
    expect(scoped.rows.keys, [1, 2, 3]);
    expect(await store.cursor('notes'), afterPage2);
    expect(progress, [2, 3]);
    // The scope reconcile ran and found the replica whole.
    expect(await store.completeness('notes'), Completeness.complete);
    expect(store.lastMark('notes'), SyncMark.synced);
  });

  test('an unscoped dataset ends complete', () async {
    final tags = FakeHandler();
    final transport = FixtureTransport([
      Exchange.handshake(notesReadable: false, extra: ['tags']),
      const Exchange(
        'pull',
        {'entity': 'tags', 'limit': '2'},
        200,
        {
          'success': true,
          'data': {
            'entity': 'tags',
            'changes': [
              {'id': 1, 'title': 't'},
            ],
            'deleted': <Object?>[],
            'next_cursor': 'c1',
            'has_more': false,
            'server_time': '2026-12-01T10:05:00.000000Z',
          },
        },
      ),
    ], noRevisions: true);
    final engine = SyncEngine(
      client: SyncClient(transport),
      store: store,
      datasets: [DatasetSpec('tags', tags)],
    );
    await engine.sync();
    expect(await store.completeness('tags'), Completeness.complete);
    expect(tags.rows.keys, [1]);
  });

  test(
    'a later run resumes from the stored cursor and applies a tombstone',
    () async {
      await store.setCursor('notes', afterPage2);
      notes.rows[3] = {'id': 3, 'title': 'note 3'};
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('pull_tombstone', limit: 2),
      ], noRevisions: true);
      await engineOver(transport).sync();
      expect(notes.rows, isEmpty);
      expect(
        await store.cursor('notes'),
        'djI6MTc5NjExOTIwMjozOjE6MTc5NjExOTgwMA',
      );
    },
  );

  test('an edited row comes back as an upsert, not a duplicate', () async {
    await store.setCursor('notes', 'djI6MTc5NjExOTIwMjozOjA6MTc5NjExOTUwMA');
    notes.rows[2] = {'id': 2, 'title': 'note 2'};
    final transport = FixtureTransport([
      Exchange.handshake(),
      Exchange.fixture('pull_edit_row_version', limit: 2),
    ], noRevisions: true);
    await engineOver(transport).sync();
    expect(notes.rows.keys, [2]);
    expect(notes.rows[2]!['title'], 'note 2 edited');
  });

  test('settle-window re-send: the same row twice leaves one row', () async {
    const cursor = 'djI6MTc5NjExOTExMDowOjA6MTc5NjExOTIzMA';
    await store.setCursor('notes', cursor);
    final transport = FixtureTransport([
      Exchange.handshake(),
      Exchange.fixture('pull_settle_resend', limit: 2),
      Exchange.handshake(),
      Exchange.fixture('pull_settle_resend', limit: 2),
    ], noRevisions: true);
    final engine = engineOver(transport);
    await engine.sync();
    await engine.sync();
    expect(notes.applyCalls, 2);
    expect(notes.rows, hasLength(1));
    expect(notes.rows[1]!['title'], 'fresh');
    expect(await store.cursor('notes'), cursor);
    expect(transport.drained, isTrue);
  });

  test('a failing handler rolls back rows and cursor together', () async {
    await store.setCursor('notes', 'before');
    final handler = StoreBackedHandler(store, failAfterWrite: true);
    final scripted = FixtureTransport([
      Exchange.handshake(),
      Exchange(
        'pull',
        const {'entity': 'notes', 'limit': '2', 'cursor': 'before'},
        200,
        Fixture.load('pull_first_page').body,
      ),
    ], noRevisions: true);
    await expectLater(
      engineOver(scripted, handler: handler).sync(),
      throwsStateError,
    );
    expect(await store.cursor('notes'), 'before');
    expect(await store.setting('row:1'), isNull);
    expect(await store.setting('row:2'), isNull);
    expect(store.lastMark('notes'), SyncMark.error);
    expect(store.lastMessage('notes'), contains('disk full'));
  });

  test(
    'a page that makes no progress while has_more is a protocol error',
    () async {
      await store.setCursor('notes', 'same');
      final stuck =
          Fixture.load('pull_first_page').body! as Map<String, Object?>;
      (stuck['data']! as Map<String, Object?>)['next_cursor'] = 'same';
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange(
          'pull',
          const {'entity': 'notes', 'limit': '2', 'cursor': 'same'},
          200,
          stuck,
        ),
      ], noRevisions: true);
      await expectLater(
        engineOver(transport).sync(),
        throwsA(isA<SyncProtocolException>()),
      );
    },
  );
}
