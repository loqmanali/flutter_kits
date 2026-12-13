import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';

/// Two ways a scope reconcile could lose rows without saying so.
void main() {
  final now = DateTime.utc(2026, 12, 1, 10);
  late InMemorySyncStore store;
  late FakeScopedHandler notes;

  setUp(() {
    store = InMemorySyncStore();
    notes = FakeScopedHandler();
  });

  SyncEngine engineOver(FixtureTransport transport) => SyncEngine(
    client: SyncClient(transport),
    store: store,
    datasets: [DatasetSpec('notes', notes)],
    env: SyncEnvironment(clock: () => now),
  );

  FixtureTransport scoped(List<Exchange> script) => FixtureTransport([
    Exchange.handshake(notesScoped: true),
    ...script,
  ], noRevisions: true);

  test('a manifest shorter than its own count purges nothing', () async {
    for (final id in [1, 2, 3]) {
      notes.rows[id] = {'id': id};
    }
    final t = scoped([
      Exchange.page('notes'),
      Exchange.scope('notes', [1], extra: {'count': 3}),
    ]);

    await expectLater(
      engineOver(t).sync(),
      throwsA(isA<SyncProtocolException>()),
    );
    expect(notes.rows.keys, [1, 2, 3]);
    expect(await store.scope('notes'), isNull);
  });

  test(
    'a re-baseline that never finished leaves the replica partial',
    () async {
      notes.rows[1] = {'id': 1};
      await store.markSyncedComplete('notes', now);
      await store.setScope('notes', ScopeState(revision: 'r0', checkedAt: now));
      final t = scoped([
        Exchange.page('notes', scopeRevision: 'r1'),
        Exchange.scope('notes', [1, 2], revision: 'r1'),
        Exchange.offline, // the re-baseline never gets an answer
      ]);

      final outcome = await engineOver(t).sync();

      expect(outcome.status, SyncRunStatus.offline);
      expect(notes.rows.keys, [1], reason: 'note 2 never arrived');
      expect(await store.completeness('notes'), Completeness.partial);
    },
  );
}
