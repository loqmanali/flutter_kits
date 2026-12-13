import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';
import 'support/golden_tokens.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);
  late InMemorySyncStore store;
  late FakeHandler notes;

  setUp(() {
    store = InMemorySyncStore();
    notes = FakeHandler();
  });

  SyncEngine engineOver(FixtureTransport transport) => SyncEngine(
    client: SyncClient(transport),
    store: store,
    datasets: [DatasetSpec('notes', notes)],
    env: SyncEnvironment(clock: () => now),
  );

  /// A device that finished notes an hour ago at [revision].
  Future<void> syncedBefore({
    String revision = goldenDataRevision,
    Duration ago = const Duration(hours: 1),
    bool complete = true,
  }) async {
    await store.setSetting('dataset_schema.notes', goldenSchema);
    await store.setSetting('data_revision.notes', revision);
    await store.setCursor('notes', 'c1');
    final at = now.subtract(ago);
    complete
        ? await store.markSyncedComplete('notes', at)
        : await store.markSyncedIncomplete('notes', at);
  }

  Exchange revisions({Map<String, String>? data}) => Exchange.revisions([
    'notes',
  ], data: data ?? {'notes': goldenDataRevision});

  test('unchanged + complete + fresh: skipped, nothing pulled', () async {
    await syncedBefore();
    final t = FixtureTransport([Exchange.handshake(), revisions()]);
    final outcome = await engineOver(t).sync();
    expect(t.drained, isTrue);
    expect(outcome.skipped, ['notes']);
    expect(outcome.rowsApplied, isEmpty);
    expect(outcome.status, SyncRunStatus.completed);
  });

  test('a changed token pulls, and the observed token is remembered', () async {
    await syncedBefore(revision: 'v1:older');
    final t = FixtureTransport([
      Exchange.handshake(),
      revisions(),
      Exchange.page('notes', cursor: 'c1'),
    ]);
    final outcome = await engineOver(t).sync();
    expect(t.drained, isTrue);
    expect(outcome.skipped, isEmpty);
    expect(outcome.rowsApplied, {'notes': 0});
    expect(await store.setting('data_revision.notes'), goldenDataRevision);
  });

  test('stale (older than cursor_ttl_days) pulls although unchanged', () async {
    await syncedBefore(ago: const Duration(days: 31));
    final t = FixtureTransport([
      Exchange.handshake(),
      revisions(),
      Exchange.page('notes', cursor: 'c1'),
    ]);
    final outcome = await engineOver(t).sync();
    expect(t.drained, isTrue);
    expect(outcome.skipped, isEmpty);
  });

  test('an incomplete replica pulls although unchanged', () async {
    await syncedBefore(complete: false);
    final t = FixtureTransport([
      Exchange.handshake(),
      revisions(),
      Exchange.page('notes', cursor: 'c1'),
    ]);
    final outcome = await engineOver(t).sync();
    expect(t.drained, isTrue);
    expect(outcome.skipped, isEmpty);
    expect(
      await store.completeness('notes'),
      Completeness.complete,
      reason: 'the pass reached its end',
    );
  });

  test('no token for the dataset (or an empty one) always pulls', () async {
    for (final data in [
      <String, String>{},
      {'notes': ''},
    ]) {
      await syncedBefore();
      final t = FixtureTransport([
        Exchange.handshake(),
        revisions(data: data),
        Exchange.page('notes', cursor: 'c1'),
      ]);
      final outcome = await engineOver(t).sync();
      expect(t.drained, isTrue, reason: '$data');
      expect(outcome.skipped, isEmpty, reason: '$data');
    }
  });

  test('a token is compared as an opaque string, never parsed', () async {
    await syncedBefore(revision: 'anything goes: 🙂');
    final t = FixtureTransport([
      Exchange.handshake(),
      revisions(data: {'notes': 'anything goes: 🙂'}),
    ]);
    final outcome = await engineOver(t).sync();
    expect(outcome.skipped, ['notes']);
  });

  test('a server without the endpoint (404) pulls everything', () async {
    await syncedBefore();
    final t = FixtureTransport([
      Exchange.handshake(),
      Exchange.noRevisionsEndpoint(['notes']),
      Exchange.page('notes', cursor: 'c1'),
    ]);
    final outcome = await engineOver(t).sync();
    expect(t.drained, isTrue);
    expect(outcome.status, SyncRunStatus.completed);
    expect(outcome.skipped, isEmpty);
    expect(
      await store.setting('data_revision.notes'),
      goldenDataRevision,
      reason: 'no token observed, the old one stays',
    );
  });

  test(
    'a first run pulls and stores the token it saw before pulling',
    () async {
      final t = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('revisions'),
        Exchange.fixture('pull_first_page'),
        Exchange.fixture('pull_last_page_scoped'),
      ]);
      final outcome = await engineOver(t).sync();
      expect(t.drained, isTrue);
      expect(outcome.rowsApplied, {'notes': 3});
      expect(await store.setting('data_revision.notes'), goldenDataRevision);
    },
  );

  test('a failed pass does not remember the new token', () async {
    await syncedBefore(revision: 'v1:older');
    final t = FixtureTransport([
      Exchange.handshake(),
      revisions(),
      const Exchange(
        'pull',
        {'entity': 'notes', 'limit': '2', 'cursor': 'c1'},
        -1,
        null,
      ),
    ]);
    final outcome = await engineOver(t).sync();
    expect(outcome.status, SyncRunStatus.offline);
    expect(await store.setting('data_revision.notes'), 'v1:older');
  });

  test('a scoped dataset whose scope revision moved is not skipped', () async {
    await syncedBefore();
    await store.setScope(
      'notes',
      ScopeState(revision: 'r-old', checkedAt: now),
    );
    final handler = FakeScopedHandler()..rows[1] = {'id': 1};
    final t = FixtureTransport([
      Exchange.handshake(notesScoped: true),
      Exchange.revisions(
        ['notes'],
        data: {'notes': goldenDataRevision},
        scope: {'notes': goldenScopeRevision},
      ),
      Exchange.page('notes', cursor: 'c1', scopeRevision: goldenScopeRevision),
      Exchange.scope('notes', [1]),
    ]);
    final outcome = await SyncEngine(
      client: SyncClient(t),
      store: store,
      datasets: [DatasetSpec('notes', handler)],
      env: SyncEnvironment(clock: () => now),
    ).sync();
    expect(t.drained, isTrue);
    expect(outcome.skipped, isEmpty);
  });

  test(
    'a scoped dataset with matching data and scope tokens is skipped',
    () async {
      await syncedBefore();
      await store.setScope(
        'notes',
        ScopeState(revision: goldenScopeRevision, checkedAt: now),
      );
      final t = FixtureTransport([
        Exchange.handshake(notesScoped: true),
        Exchange.fixture('revisions'),
      ]);
      final outcome = await SyncEngine(
        client: SyncClient(t),
        store: store,
        datasets: [DatasetSpec('notes', FakeScopedHandler())],
        env: SyncEnvironment(clock: () => now),
      ).sync();
      expect(t.drained, isTrue);
      expect(outcome.skipped, ['notes']);
    },
  );
}
