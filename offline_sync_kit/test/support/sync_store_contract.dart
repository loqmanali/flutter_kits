import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

final _t0 = DateTime.utc(2026, 12, 1, 10);
final _t1 = DateTime.utc(2026, 12, 1, 11);

Matcher _sameMoment(DateTime expected) => predicate<DateTime?>(
  (d) => d != null && d.isAtSameMomentAs(expected),
  'is $expected',
);

/// What every [SyncStore] must do, whatever it stores into. Run once per
/// implementation: InMemory and Drift must be indistinguishable here.
void syncStoreContract(String label, Future<SyncStore> Function() create) {
  group('SyncStore contract: $label', () {
    late SyncStore store;
    setUp(() async => store = await create());

    test('cursor round trips per wire and clears with null', () async {
      expect(await store.cursor('notes'), isNull);
      await store.setCursor('notes', 'c1');
      await store.setCursor('tags', 'c2');
      expect(await store.cursor('notes'), 'c1');
      await store.setCursor('notes', null);
      expect(await store.cursor('notes'), isNull);
      expect(await store.cursor('tags'), 'c2');
    });

    test('settings round trip and null deletes', () async {
      expect(await store.setting('dataset_schema.notes'), isNull);
      await store.setSetting('dataset_schema.notes', 'sha1:x');
      await store.setSetting('dataset_schema.notes', 'sha1:y');
      expect(await store.setting('dataset_schema.notes'), 'sha1:y');
      await store.setSetting('dataset_schema.notes', null);
      expect(await store.setting('dataset_schema.notes'), isNull);
    });

    test('scope keeps revision, time and the opaque extra', () async {
      expect(await store.scope('notes'), isNull);
      await store.setScope(
        'notes',
        ScopeState(
          revision: 'r1',
          checkedAt: _t0,
          extra: const {
            'since': '2026-01-01',
            'tag_ids': [1, 2],
          },
        ),
      );
      final back = (await store.scope('notes'))!;
      expect(back.revision, 'r1');
      expect(back.checkedAt, _sameMoment(_t0));
      expect(back.extra, {
        'since': '2026-01-01',
        'tag_ids': [1, 2],
      });
      await store.setScope('notes', ScopeState(revision: 'r2', checkedAt: _t1));
      expect((await store.scope('notes'))!.extra, isEmpty);
      await store.setScope('notes', null);
      expect(await store.scope('notes'), isNull);
    });

    test('marks drive completeness, lastSyncedAt and interrupted()', () async {
      expect(await store.completeness('notes'), Completeness.partial);
      expect(await store.lastSyncedAt('notes'), isNull);
      await store.markStarted('notes', _t0);
      expect(await store.interrupted(), {'notes'});
      await store.markSyncedComplete('notes', _t0);
      expect(await store.completeness('notes'), Completeness.complete);
      expect(await store.lastSyncedAt('notes'), _sameMoment(_t0));
      expect(await store.interrupted(), isEmpty);
      await store.markStarted('notes', _t1);
      await store.markError('notes', _t1, 'boom');
      expect(await store.interrupted(), isEmpty);
      expect(
        await store.completeness('notes'),
        Completeness.complete,
        reason: 'a failed pass does not take completeness away',
      );
      expect(
        await store.lastSyncedAt('notes'),
        _sameMoment(_t0),
        reason: 'only a finished pass moves the freshness clock',
      );
      await store.markSyncedIncomplete('notes', _t1);
      expect(await store.completeness('notes'), Completeness.partial);
      expect(await store.lastSyncedAt('notes'), _sameMoment(_t1));
      for (final mark in [
        () => store.markRejected('notes', _t1, 'no'),
        () => store.markPaused('notes', _t1),
        () => store.markFailed('notes', _t1, 'offline'),
      ]) {
        await store.markStarted('notes', _t1);
        await mark();
        expect(await store.interrupted(), isEmpty);
      }
    });

    test('invalidate forgets cursor, scope, completeness, freshness', () async {
      await store.setCursor('notes', 'c1');
      await store.setScope('notes', ScopeState(revision: 'r', checkedAt: _t0));
      await store.markSyncedComplete('notes', _t0);
      await store.setCursor('tags', 'keep');
      await store.invalidate('notes', _t1);
      expect(await store.cursor('notes'), isNull);
      expect(await store.scope('notes'), isNull);
      expect(await store.completeness('notes'), Completeness.partial);
      expect(await store.lastSyncedAt('notes'), isNull);
      expect(await store.cursor('tags'), 'keep');
    });

    test('transaction commits when the body returns', () async {
      final out = await store.transaction(() async {
        await store.setCursor('notes', 'c1');
        return 7;
      });
      expect(out, 7);
      expect(await store.cursor('notes'), 'c1');
    });

    test('transaction rolls back EVERY write when the body throws', () async {
      await store.setCursor('notes', 'old');
      await store.setSetting('k', 'old');
      await expectLater(
        store.transaction(() async {
          await store.setCursor('notes', 'new');
          await store.setSetting('k', 'new');
          await store.setScope(
            'notes',
            ScopeState(revision: 'r', checkedAt: _t0),
          );
          await store.markSyncedComplete('notes', _t0);
          throw StateError('apply failed');
        }),
        throwsStateError,
      );
      expect(await store.cursor('notes'), 'old');
      expect(await store.setting('k'), 'old');
      expect(await store.scope('notes'), isNull);
      expect(await store.completeness('notes'), Completeness.partial);
      expect(await store.lastSyncedAt('notes'), isNull);
    });

    test('a nested transaction joins the outer one', () async {
      await expectLater(
        store.transaction(() async {
          await store.transaction(() => store.setCursor('notes', 'inner'));
          throw StateError('outer failed');
        }),
        throwsStateError,
      );
      expect(await store.cursor('notes'), isNull);
    });
  });
}
