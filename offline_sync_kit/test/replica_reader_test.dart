import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/replica_rig.dart';

void main() {
  late ReplicaRig rig;
  setUp(() => rig = ReplicaRig());

  test(
    'emits the local value first with cachedAt, then the refreshed one',
    () async {
      await rig.makeKnownFresh('notes', age: const Duration(minutes: 10));
      rig.refreshGate = Completer<void>();
      final w = rig.watch('notes', ['a']);
      await settle();
      expect(w.seen, hasLength(1));
      expect(w.seen.first.value, ['a']);
      expect(
        w.seen.first.cachedAt,
        rig.now.subtract(const Duration(minutes: 10)),
      );
      expect(w.seen.first.refreshing, isTrue, reason: 'it was due');
      expect(w.seen.first.status, ReplicaStatus.ok);

      rig.onRefreshed = () => rig.rows.add(['a', 'b']);
      rig.refreshGate!.complete();
      await settle();
      expect(w.seen.last.value, ['a', 'b']);
      expect(w.seen.last.refreshing, isFalse);
      expect(w.seen.last.cachedAt, rig.now);
      expect(w.errors, isEmpty);
      await w.cancel();
    },
  );

  test('a fresh complete dataset starts no refresh', () async {
    await rig.makeKnownFresh('notes', age: const Duration(seconds: 30));
    final w = rig.watch('notes', ['a']);
    await settle();
    expect(rig.refreshed, isEmpty);
    expect(w.seen.single.refreshing, isFalse);
    await w.cancel();
  });

  test(
    'stale triggers exactly one refresh, however many values follow',
    () async {
      await rig.makeKnownFresh('notes', age: const Duration(hours: 1));
      final w = rig.watch('notes', ['a']);
      await settle();
      // The refresh did not move the store (as a failing pull would not), so
      // the dataset is still due: a refresh per emission would show here.
      await rig.store.markSyncedComplete(
        'notes',
        rig.now.subtract(const Duration(hours: 1)),
      );
      for (final v in [
        ['a', 'b'],
        ['a', 'b', 'c'],
        ['z'],
      ]) {
        rig.rows.add(v);
        await settle();
      }
      expect(rig.refreshed, ['notes']);
      expect(w.seen.last.value, ['z']);
      await w.cancel();
    },
  );

  test('two subscribers share one refresh and count one failure', () async {
    rig.refreshError = const SyncOfflineException('down');
    rig.refreshGate = Completer<void>();
    final a = rig.watch('notes', ['a']);
    final b = rig.watch('notes', ['a']);
    await settle();
    rig.refreshGate!.complete();
    await settle();
    expect(rig.refreshed, ['notes']);
    expect(a.seen.last.consecutiveRefreshFailures, 1);
    expect(b.seen.last.consecutiveRefreshFailures, 1);
    await a.cancel();
    await b.cancel();
  });

  test(
    'failure tally increments per failed refresh and resets on success',
    () async {
      rig.refreshError = TimeoutException('slow');
      Future<ReplicaSnapshot<List<String>>> openOnce() async {
        final w = rig.watch('notes', ['a']);
        await settle();
        final last = w.seen.last;
        await w.cancel();
        return last;
      }

      expect((await openOnce()).consecutiveRefreshFailures, 1);
      expect((await openOnce()).consecutiveRefreshFailures, 2);
      expect((await openOnce()).status, ReplicaStatus.stale);
      rig.refreshError = null;
      final ok = await openOnce();
      expect(ok.consecutiveRefreshFailures, 0);
      expect(ok.status, ReplicaStatus.ok);
      rig.refreshError = TimeoutException('slow');
      await rig.store.invalidate('notes', rig.now);
      expect(
        (await openOnce()).consecutiveRefreshFailures,
        1,
        reason: 'restart',
      );
    },
  );

  test('the tally is per dataset', () async {
    rig.refreshError = const SyncOfflineException('down');
    final a = rig.watch('notes', ['a']);
    await settle();
    rig.refreshError = null;
    final b = rig.watch('tags', ['t']);
    await settle();
    expect(a.seen.last.consecutiveRefreshFailures, 1);
    expect(b.seen.last.consecutiveRefreshFailures, 0);
    await a.cancel();
    await b.cancel();
  });

  test('offline: status offline, no refresh, saved data stays', () async {
    rig.online = false;
    await rig.makeKnownFresh('notes', age: const Duration(hours: 1));
    final w = rig.watch('notes', ['a']);
    await settle();
    expect(rig.refreshed, isEmpty);
    expect(w.seen.single.status, ReplicaStatus.offline);
    expect(w.seen.single.value, ['a']);
    await w.cancel();
  });

  test('empty + not complete + offline is never an empty ok', () async {
    rig.online = false;
    final w = rig.watch('notes', <String>[]);
    await settle();
    expect(w.seen.single.status, ReplicaStatus.notAvailableOffline);
    expect(w.seen.single.value, isNull);
    await w.cancel();
  });

  test('empty + complete is an empty ok', () async {
    await rig.makeKnownFresh('notes');
    final w = rig.watch('notes', <String>[]);
    await settle();
    expect(w.seen.single.status, ReplicaStatus.ok);
    expect(w.seen.single.value, isEmpty);
    expect(w.seen.single.hasContent, isFalse);
    await w.cancel();
  });

  test(
    'empty + partial + online: nothing shown until the server answered',
    () async {
      rig.refreshGate = Completer<void>();
      final w = rig.watch('notes', <String>[]);
      await settle();
      expect(w.seen.single.value, isNull);
      expect(w.seen.single.refreshing, isTrue);
      rig.onRefreshed = () => rig.rows.add(<String>[]);
      rig.refreshGate!.complete();
      await settle();
      expect(w.seen.last.value, isEmpty);
      expect(w.seen.last.status, ReplicaStatus.ok);
      await w.cancel();
    },
  );

  test('the first emission never waits for the network', () async {
    rig.refreshGate = Completer<void>(); // never completed
    final w = rig.watch('notes', ['a']);
    await settle();
    expect(w.seen.first.value, ['a']);
    expect(w.seen.first.refreshing, isTrue);
    await w.cancel();
  });

  test('a metadata read that hangs is bounded: rows still arrive', () {
    fakeAsync((fa) {
      final hung = _HangingStore();
      final r = ReplicaRig(store: hung);
      final w = r.watch('notes', ['a']);
      fa.elapse(const Duration(milliseconds: 499));
      expect(w.seen, isEmpty);
      fa.elapse(const Duration(milliseconds: 2));
      fa.flushMicrotasks();
      expect(w.seen.single.value, ['a']);
      expect(w.seen.single.cachedAt, isNull);
    });
  });

  group('failures become snapshots, never stream errors', () {
    final cases = <String, (Object, ReplicaStatus)>{
      'offline': (const SyncOfflineException('x'), ReplicaStatus.offline),
      'timeout': (TimeoutException('x'), ReplicaStatus.stale),
      'server error': (StateError('boom'), ReplicaStatus.serverUnavailable),
      'disabled': (const SyncDisabled('x'), ReplicaStatus.serverUnavailable),
      'protocol': (
        const SyncProtocolException('x'),
        ReplicaStatus.serverUnavailable,
      ),
    };
    for (final c in cases.entries) {
      test(c.key, () async {
        rig.refreshError = c.value.$1;
        final w = rig.watch('notes', ['a']);
        await settle();
        expect(w.errors, isEmpty);
        expect(w.seen.last.status, c.value.$2);
        expect(w.seen.last.value, ['a'], reason: 'saved data stays');
        expect(w.seen.last.error, same(c.value.$1));
        await w.cancel();
      });
    }

    test('401 / 403 withdraw the value and end the stream', () async {
      for (final e in [const SyncUnauthorized('x'), const SyncForbidden('x')]) {
        final r = ReplicaRig()..refreshError = e;
        final w = r.watch('notes', ['a']);
        await w.done.timeout(const Duration(seconds: 2));
        expect(w.seen.last.status, ReplicaStatus.blocked);
        expect(w.seen.last.value, isNull);
        expect(w.errors, isEmpty);
      }
    });

    test('a failing local stream says so in a snapshot', () async {
      final w = rig.watch(
        'notes',
        null,
        source: Stream<List<String>?>.error(StateError('bad row')),
      );
      await settle();
      expect(w.errors, isEmpty);
      expect(w.seen.single.status, ReplicaStatus.notAvailableOffline);
      expect(w.seen.single.error, isA<StateError>());
    });
  });

  group('a closed store ends the stream without an error', () {
    test('the local stream fails with a closed channel', () async {
      final w = rig.watch(
        'notes',
        null,
        source: Stream<List<String>?>.error(StateError('Channel was closed')),
      );
      await w.done.timeout(const Duration(seconds: 2));
      expect(w.errors, isEmpty);
      expect(w.seen, isEmpty);
    });

    test('the refresh finds the store closed', () async {
      rig.refreshError = StateError('The database connection was closed');
      final w = rig.watch('notes', ['a']);
      await w.done.timeout(const Duration(seconds: 2));
      expect(w.errors, isEmpty);
    });

    test('a metadata read finds the store closed', () async {
      final r = ReplicaRig(store: _ClosedStore());
      final w = r.watch('notes', ['a']);
      await w.done.timeout(const Duration(seconds: 2));
      expect(w.errors, isEmpty);
      expect(w.seen, isEmpty);
    });
  });

  test('cancelling stops emissions and releases the local stream', () async {
    final w = rig.watch('notes', ['a']);
    await settle();
    final before = w.seen.length;
    expect(rig.rows.hasListener, isTrue);
    await w.cancel();
    rig.rows.add(['x']);
    await settle();
    expect(w.seen, hasLength(before));
    expect(rig.rows.hasListener, isFalse);
  });

  test('two datasets do not block each other', () async {
    final gate = ReplicaEmissionGate();
    final held = gate.hold('notes'); // a pass is writing notes
    addTearDown(held);
    final reader = ReplicaReader(
      store: rig.store,
      gate: gate,
      env: SyncEnvironment(clock: () => rig.now),
      refresh: (wire) async {
        rig.refreshed.add(wire);
        if (wire == 'notes') await Completer<void>().future; // hangs
      },
    );
    final notes = <ReplicaSnapshot<List<String>>>[];
    final tags = <ReplicaSnapshot<List<String>>>[];
    final s1 = reader
        .watch<List<String>>(
          'notes',
          local: rig.local(['n']),
          hasContent: (v) => v.isNotEmpty,
        )
        .listen(notes.add);
    final s2 = reader
        .watch<List<String>>(
          'tags',
          local: rig.local(['t']),
          hasContent: (v) => v.isNotEmpty,
        )
        .listen(tags.add);
    await settle();
    expect(rig.refreshed, containsAll(['notes', 'tags']));
    expect(notes.last.refreshing, isTrue, reason: 'notes still refreshing');
    expect(tags.last.refreshing, isFalse, reason: 'tags finished, not blocked');
    expect(tags.last.value, ['t']);
    await s1.cancel();
    await s2.cancel();
  });

  test('ReplicaStatus wire round trip', () {
    for (final s in ReplicaStatus.values) {
      expect(ReplicaStatus.tryParse(s.wire), s);
    }
    expect(ReplicaStatus.tryParse('nope'), isNull);
    expect(ReplicaStatus.tryParse(null), isNull);
  });
}

/// A store whose metadata reads never answer.
class _HangingStore extends InMemorySyncStore {
  @override
  Future<Completeness> completeness(String wire) =>
      Completer<Completeness>().future;

  @override
  Future<DateTime?> lastSyncedAt(String wire) => Completer<DateTime?>().future;
}

class _ClosedStore extends InMemorySyncStore {
  @override
  Future<Completeness> completeness(String wire) =>
      Future.error(StateError('Channel was closed'));
}
