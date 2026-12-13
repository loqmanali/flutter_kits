import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 1);
  late InMemorySyncStore store;
  setUp(() => store = InMemorySyncStore());

  test('cursor, setting and scope round trip per wire', () async {
    expect(await store.cursor('notes'), isNull);
    await store.setCursor('notes', 'c1');
    await store.setCursor('tags', 'c2');
    expect(await store.cursor('notes'), 'c1');
    await store.setCursor('notes', null);
    expect(await store.cursor('notes'), isNull);
    expect(await store.cursor('tags'), 'c2');

    await store.setSetting('dataset_schema.notes', 'sha1:x');
    expect(await store.setting('dataset_schema.notes'), 'sha1:x');
    await store.setScope('notes', ScopeState(revision: 'r1', checkedAt: t0));
    expect((await store.scope('notes'))!.revision, 'r1');
  });

  test('marks drive completeness, last mark and interrupted()', () async {
    expect(await store.completeness('notes'), Completeness.partial);
    await store.markStarted('notes', t0);
    expect(await store.interrupted(), {'notes'});
    await store.markSyncedComplete('notes', t0);
    expect(await store.completeness('notes'), Completeness.complete);
    expect(store.lastMark('notes'), SyncMark.synced);
    expect(await store.interrupted(), isEmpty);
    await store.markSyncedIncomplete('notes', t0);
    expect(await store.completeness('notes'), Completeness.partial);
    await store.markError('notes', t0, 'boom');
    expect(store.lastMark('notes'), SyncMark.error);
    expect(store.lastMessage('notes'), 'boom');
    await store.markStarted('notes', t0);
    await store.invalidate('notes', t0);
    expect(await store.cursor('notes'), isNull);
    expect(await store.completeness('notes'), Completeness.partial);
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
        await store.setScope('notes', ScopeState(revision: 'r', checkedAt: t0));
        await store.markSyncedComplete('notes', t0);
        throw StateError('apply failed');
      }),
      throwsStateError,
    );
    expect(await store.cursor('notes'), 'old');
    expect(await store.setting('k'), 'old');
    expect(await store.scope('notes'), isNull);
    expect(await store.completeness('notes'), Completeness.partial);
    expect(store.lastMark('notes'), isNull);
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
}
