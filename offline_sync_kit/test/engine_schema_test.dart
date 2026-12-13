import 'dart:math';

import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:offline_sync_kit/src/engine/schema_tokens.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';
import 'support/golden_tokens.dart';

void main() {
  late InMemorySyncStore store;
  late FakeHandler notes;
  late FakeHandler tags;

  setUp(() {
    store = InMemorySyncStore();
    notes = FakeHandler();
    tags = FakeHandler();
  });

  SyncEngine engineOver(FixtureTransport transport) => SyncEngine(
    client: SyncClient(transport),
    store: store,
    datasets: [DatasetSpec('notes', notes), DatasetSpec('tags', tags)],
    env: SyncEnvironment(clock: () => DateTime.utc(2026, 12, 1, 10)),
  );

  FixtureTransport transport(List<Exchange> script, {String? notesSchema}) =>
      FixtureTransport([
        Exchange.handshake(extra: ['tags'], notesSchema: notesSchema),
        ...script,
      ], noRevisions: true);

  test('first sight stores the token and touches nothing else', () async {
    await store.setCursor('notes', 'c0');
    final t = transport([
      Exchange.page('notes', cursor: 'c0'),
      Exchange.page('tags'),
    ]);
    await engineOver(t).sync();
    expect(t.drained, isTrue, reason: 'notes resumed from c0, no reset');
    expect(await store.setting('dataset_schema.notes'), goldenSchema);
    expect(await store.setting('dataset_schema.tags'), 'sha1:tags');
    expect(await store.setting('dataset_schema_started.notes'), isNull);
  });

  // Property: over N generated datasets, a changed token resets exactly the
  // cursor of the dataset it changed for. No dataset name is written in the
  // engine, so the test generates the names too.
  group('a changed token resets ONLY that dataset (property)', () {
    for (final seed in List.generate(12, (i) => i)) {
      test('seed $seed', () async {
        final random = Random(seed);
        final extra = [
          for (var i = 0; i < 1 + random.nextInt(7); i++) 'ds_${seed}_$i',
        ];
        final wires = ['notes', ...extra];
        final changed = wires[random.nextInt(wires.length)];
        final handlers = {for (final w in wires) w: FakeHandler()};
        final tokens = {
          'notes': goldenSchema,
          for (final w in extra) w: 'sha1:$w',
        };
        for (final w in wires) {
          await store.setSetting(
            'dataset_schema.$w',
            w == changed ? 'sha1:old' : tokens[w],
          );
          await store.setCursor(w, 'c-$w');
        }
        handlers[changed]!.rows[9] = {'id': 9, 'title': 'kept until replaced'};
        final t = FixtureTransport([
          Exchange.handshake(extra: extra),
          for (final w in wires)
            // only the changed dataset was reset to a baseline
            Exchange.page(w, cursor: w == changed ? null : 'c-$w'),
        ], noRevisions: true);
        await SyncEngine(
          client: SyncClient(t),
          store: store,
          datasets: [for (final w in wires) DatasetSpec(w, handlers[w]!)],
          env: SyncEnvironment(clock: () => DateTime.utc(2026, 12, 1, 10)),
        ).sync();
        expect(t.drained, isTrue);
        expect(handlers[changed]!.rows.keys, [9], reason: 'rows stay');
        for (final w in wires) {
          expect(await store.setting('dataset_schema.$w'), tokens[w]);
        }
      });
    }

    test('a wire that is not registered is refused', () {
      final tokens = SchemaTokens(store, ['notes']);
      expect(() => tokens.check('tags', 'sha1:x'), throwsArgumentError);
      expect(() => tokens.finish('tags', 'sha1:x'), throwsArgumentError);
    });
  });

  test('the new token is stored only once the pass finished; a crash '
      're-detects the change and resumes instead of restarting', () async {
    await store.setSetting('dataset_schema.notes', 'sha1:old');
    await store.setSetting('dataset_schema.tags', 'sha1:tags');
    await store.setCursor('notes', 'c-notes');

    // Run 1: page 1 lands, page 2 gets no answer.
    final first = transport([
      Exchange.page(
        'notes',
        changes: [
          {'id': 1, 'title': 'a'},
          {'id': 2, 'title': 'b'},
        ],
        next: afterPage1,
        hasMore: true,
      ),
      const Exchange(
        'pull',
        {'entity': 'notes', 'limit': '2', 'cursor': afterPage1},
        -1,
        null,
      ),
    ]);
    final outcome = await engineOver(first).sync();
    expect(outcome.status, SyncRunStatus.offline);
    expect(
      await store.setting('dataset_schema.notes'),
      'sha1:old',
      reason: 'the pass did not finish',
    );
    expect(await store.setting('dataset_schema_started.notes'), goldenSchema);
    expect(await store.cursor('notes'), afterPage1);

    // Run 2: the change is still seen, the cursor is NOT reset again.
    final second = transport([
      Exchange.page('notes', cursor: afterPage1),
      Exchange.page('tags'),
    ]);
    await engineOver(second).sync();
    expect(second.drained, isTrue);
    expect(await store.setting('dataset_schema.notes'), goldenSchema);
  });

  test('a token that comes back changed again re-baselines again', () async {
    await store.setSetting('dataset_schema.notes', 'sha1:v1');
    await store.setSetting('dataset_schema_started.notes', 'sha1:v2');
    await store.setSetting('dataset_schema.tags', 'sha1:tags');
    await store.setCursor('notes', 'c-notes');
    final t = transport([Exchange.page('notes'), Exchange.page('tags')]);
    await engineOver(t).sync();
    expect(t.drained, isTrue, reason: 'v3 differs from the started marker');
  });

  test('a dataset the server sends no token for is left alone', () async {
    await store.setCursor('notes', 'c0');
    final t = FixtureTransport([
      // an empty token is the same as none (DatasetContract)
      Exchange.handshake(notesSchema: ''),
      Exchange.page('notes', cursor: 'c0'),
    ], noRevisions: true);
    await engineOver(t).sync(only: {'notes'});
    expect(t.drained, isTrue);
    expect(await store.setting('dataset_schema.notes'), isNull);
  });
}
