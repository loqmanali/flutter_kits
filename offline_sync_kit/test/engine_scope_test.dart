import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';
import 'support/golden_tokens.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);
  late InMemorySyncStore store;
  late FakeScopedHandler notes;

  setUp(() {
    store = InMemorySyncStore();
    notes = FakeScopedHandler();
  });

  SyncEngine engineOver(
    FixtureTransport transport, {
    DatasetHandler? handler,
    List<DatasetSpec> more = const [],
  }) => SyncEngine(
    client: SyncClient(transport),
    store: store,
    datasets: [DatasetSpec('notes', handler ?? notes), ...more],
    env: SyncEnvironment(clock: () => now),
  );

  FixtureTransport scoped(
    List<Exchange> script, {
    List<String> more = const [],
  }) => FixtureTransport([
    Exchange.handshake(notesScoped: true, scopedExtra: more),
    ...script,
  ], noRevisions: true);

  final twoPages = [
    Exchange.fixture('pull_first_page'),
    Exchange.fixture('pull_last_page_scoped'),
  ];

  test('purges what is no longer authorised, stores the revision, '
      'then marks complete', () async {
    notes.rows[99] = {'id': 99, 'title': 'someone else'};
    final t = scoped([...twoPages, Exchange.fixture('scope')]);
    await engineOver(t).sync();
    expect(t.drained, isTrue);
    expect(notes.retained, [
      {1, 2, 3},
    ]);
    expect(notes.rows.keys.toSet(), {1, 2, 3});
    final state = (await store.scope('notes'))!;
    expect(state.revision, goldenScopeRevision);
    expect(state.checkedAt, now);
    expect(await store.completeness('notes'), Completeness.complete);
  });

  test('a scope reconcile is reported as progress', () async {
    final phases = <SyncPhase>[];
    await engineOver(scoped([...twoPages, Exchange.fixture('scope')]))
        .sync(onProgress: (p) => phases.add(p.phase));
    expect(phases, [
      SyncPhase.pulling,
      SyncPhase.pulling,
      SyncPhase.reconciling,
    ]);
  });

  test(
    'ids the device lacks: cursor rebaselined, repulled, then whole',
    () async {
      final t = scoped([
        ...twoPages,
        Exchange.scope('notes', [1, 2, 3, 4]),
        // the re-baseline pass starts from a null cursor
        Exchange.page(
          'notes',
          changes: [
            {'id': 4, 'title': 'note 4'},
          ],
          next: 'c-after-4',
        ),
      ]);
      final outcome = await engineOver(t).sync();
      expect(t.drained, isTrue);
      expect(notes.rows.keys.toSet(), {1, 2, 3, 4});
      expect(await store.cursor('notes'), 'c-after-4');
      expect(await store.completeness('notes'), Completeness.complete);
      expect(outcome.rowsApplied, {'notes': 4});
      expect((await store.scope('notes'))!.revision, isNotNull);
    },
  );

  test(
    'still short after the re-baseline: the dataset stays incomplete',
    () async {
      final t = scoped([
        ...twoPages,
        Exchange.scope('notes', [1, 2, 3, 4]),
        Exchange.page('notes', next: 'c-x'),
      ]);
      await engineOver(t).sync();
      expect(t.drained, isTrue);
      expect(await store.completeness('notes'), Completeness.partial);
      expect(store.lastMark('notes'), SyncMark.synced);
    },
  );

  test('a string-id dataset reconciles on string ids', () async {
    final docs = FakeScopedHandler()
      ..rows['a1'] = {'id': 'a1'}
      ..rows['zz'] = {'id': 'zz'};
    final t = FixtureTransport([
      Exchange.handshake(notesReadable: false, scopedExtra: ['docs']),
      Exchange.page('docs'),
      Exchange.scope('docs', ['a1', 'b2'], revision: 'rd1'),
      Exchange.page(
        'docs',
        changes: [
          {'id': 'b2'},
        ],
        next: 'c-b2',
      ),
    ], noRevisions: true);
    await engineOver(
      t,
      more: [DatasetSpec('docs', docs, idKind: SyncIdKind.string)],
    ).sync(only: {'docs'});
    expect(t.drained, isTrue);
    expect(docs.retained, [
      {'a1', 'b2'},
    ]);
    expect(docs.rows.keys.toSet(), {'a1', 'b2'});
    expect(await store.completeness('docs'), Completeness.complete);
  });

  test('an id of the wrong kind is a protocol error, nothing purged', () async {
    notes.rows[1] = {'id': 1};
    final t = scoped([
      ...twoPages,
      Exchange.scope('notes', [1, 'x']),
    ]);
    await expectLater(
      engineOver(t).sync(),
      throwsA(isA<SyncProtocolException>()),
    );
    expect(notes.retained, isEmpty);
    expect(await store.scope('notes'), isNull);
  });

  test('the host keys of the manifest are kept opaque in ScopeState', () async {
    final t = scoped([
      ...twoPages,
      Exchange.scope(
        'notes',
        [1, 2, 3],
        extra: {
          'since': '2026-01-01',
          'tag_ids': [1, 2],
          'folder_ids': <Object?>[],
        },
      ),
    ]);
    await engineOver(t).sync();
    expect((await store.scope('notes'))!.extra, {
      'since': '2026-01-01',
      'tag_ids': [1, 2],
      'folder_ids': <Object?>[],
    });
  });

  group('scope unchanged', () {
    Future<void> reconciledBefore({bool whole = true}) async {
      await store.setCursor('notes', afterPage1);
      await store.setScope(
        'notes',
        ScopeState(revision: goldenScopeRevision, checkedAt: now),
      );
      whole
          ? await store.markSyncedComplete('notes', now)
          : await store.markSyncedIncomplete('notes', now);
    }

    test('whole replica + same revision on the last page: no manifest, '
        'no purge', () async {
      await reconciledBefore();
      notes.rows[99] = {'id': 99};
      final t = scoped([Exchange.fixture('pull_last_page_scoped')]);
      await engineOver(t).sync();
      expect(t.drained, isTrue, reason: 'no scope request was scripted');
      expect(notes.retained, isEmpty);
      expect(notes.rows.containsKey(99), isTrue);
      expect(await store.completeness('notes'), Completeness.complete);
    });

    test(
      'same revision but the replica was short: reconciles anyway',
      () async {
        await reconciledBefore(whole: false);
        final t = scoped([
          Exchange.fixture('pull_last_page_scoped'),
          Exchange.fixture('scope'),
          // ids 1 and 2 are missing locally: re-baseline pass
          Exchange.page(
            'notes',
            changes: [
              {'id': 1},
              {'id': 2},
            ],
            next: 'c-12',
          ),
        ]);
        await engineOver(t).sync();
        expect(t.drained, isTrue);
        expect(notes.retained, hasLength(1));
        expect(await store.completeness('notes'), Completeness.complete);
      },
    );
  });

  test(
    'purge and revision commit together: a failing purge stores nothing',
    () async {
      notes.failRetain = true;
      final t = scoped([...twoPages, Exchange.fixture('scope')]);
      await expectLater(engineOver(t).sync(), throwsStateError);
      expect(await store.scope('notes'), isNull);
      expect(await store.completeness('notes'), Completeness.partial);
      expect(store.lastMark('notes'), SyncMark.error);
    },
  );

  test(
    'a scoped dataset whose handler cannot purge is not claimed whole',
    () async {
      final plain = FakeHandler();
      final t = scoped(twoPages);
      await engineOver(t, handler: plain).sync();
      expect(t.drained, isTrue);
      expect(await store.completeness('notes'), Completeness.partial);
    },
  );

  test(
    'cancelled during the re-baseline pass: paused, revision kept',
    () async {
      late SyncEngine engine;
      final t = scoped([
        ...twoPages,
        Exchange.scope('notes', [1, 2, 3, 4]),
      ]);
      engine = engineOver(t);
      final outcome = await engine.sync(
        onProgress: (p) {
          if (p.phase == SyncPhase.reconciling) engine.cancel();
        },
      );
      expect(outcome.status, SyncRunStatus.cancelled);
      expect(await store.completeness('notes'), Completeness.partial);
      expect(store.lastMark('notes'), SyncMark.paused);
    },
  );
}
