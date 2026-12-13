import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';

void main() {
  late InMemorySyncStore store;
  late ReplicaEmissionGate gate;
  late FakeHandler notes;
  late FakeHandler tags;
  late List<String> log;

  setUp(() {
    store = InMemorySyncStore();
    gate = ReplicaEmissionGate();
    log = [];
    notes = FakeHandler()
      ..onApply = () => log.add(
        'notes applying: notes=${gate.isBusy('notes')} tags=${gate.isBusy('tags')}',
      );
    tags = FakeHandler()
      ..onApply = () => log.add(
        'tags applying: notes=${gate.isBusy('notes')} tags=${gate.isBusy('tags')}',
      );
  });

  SyncEngine engineOver(FixtureTransport t, {DatasetHandler? notesHandler}) =>
      SyncEngine(
        client: SyncClient(t),
        store: store,
        gate: gate,
        datasets: [
          DatasetSpec('notes', notesHandler ?? notes),
          DatasetSpec('tags', tags),
        ],
        env: SyncEnvironment(clock: () => DateTime.utc(2026, 12, 1, 10)),
      );

  FixtureTransport transport(List<Exchange> script) => FixtureTransport([
    Exchange.handshake(extra: ['tags']),
    ...script,
  ], noRevisions: true);

  final row = [
    {'id': 1, 'title': 'a'},
  ];

  test('held while its pages are written, per dataset, and released after '
      'the commit', () async {
    final t = transport([
      Exchange.page('notes', changes: row, next: 'c1', hasMore: true),
      Exchange.page(
        'notes',
        cursor: 'c1',
        changes: [
          {'id': 2, 'title': 'b'},
        ],
      ),
      Exchange.page(
        'tags',
        changes: [
          {'id': 7, 'title': 't'},
        ],
      ),
    ]);
    await engineOver(t).sync();
    expect(log, [
      'notes applying: notes=true tags=false',
      'notes applying: notes=true tags=false',
      'tags applying: notes=false tags=true',
    ]);
    expect(gate.isBusy('notes'), isFalse);
    expect(gate.isBusy('tags'), isFalse);
  });

  test('released when the pass fails (rollback)', () async {
    final failing = StoreBackedHandler(store, failAfterWrite: true);
    final t = transport([Exchange.page('notes', changes: row)]);
    await expectLater(
      engineOver(t, notesHandler: failing).sync(),
      throwsStateError,
    );
    expect(gate.isBusy('notes'), isFalse);
    expect(await store.setting('row:1'), isNull, reason: 'rolled back');
  });

  test('released when the run is cancelled between pages', () async {
    late final SyncEngine engine;
    notes.onApply = () => engine.cancel();
    final t = transport([
      Exchange.page('notes', changes: row, next: 'c1', hasMore: true),
    ]);
    engine = engineOver(t);
    final outcome = await engine.sync();
    expect(outcome.status, SyncRunStatus.cancelled);
    expect(gate.isBusy('notes'), isFalse);
  });

  test('released when the transport has no answer', () async {
    final t = transport([Exchange.offline]);
    final outcome = await engineOver(t).sync();
    expect(outcome.status, SyncRunStatus.offline);
    expect(gate.isBusy('notes'), isFalse);
  });
}
