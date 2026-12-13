// The store: bounds, rings, per-entry secrets, notifications.
import 'dart:async';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime(2026, 12, 8, 14);

AppEvent event(
  int id, {
  DevEventKind kind = DevEventKind.info,
  String text = 'x',
}) => AppEvent(id: id, at: t0, kind: kind, message: text);

ApiCall call(int id, {String path = '/p'}) =>
    ApiCall(id: id, at: t0, method: 'GET', origin: 'https://a.b', path: path);

void main() {
  test('ids grow from 1 and the snapshot is oldest first', () {
    final store = DevLogStore();
    expect(store.add((id) => call(id)), 1);
    expect(store.add((id) => event(id)), 2);
    expect(store.snapshot().map((e) => e.id), [1, 2]);
    expect(store.lastId, 2);
    expect(store.last, isA<AppEvent>());
  });

  test('a full log lets the oldest go and counts them', () {
    final store = DevLogStore(maxEntries: 3);
    for (var i = 0; i < 5; i++) {
      store.add((id) => call(id));
    }
    expect(store.snapshot().map((e) => e.id), [3, 4, 5]);
    expect(store.dropped, 2);
  });

  test('an error storm cannot push the API history out', () {
    final store = DevLogStore(maxEntries: 5, maxErrorEntries: 3);
    for (var i = 0; i < 5; i++) {
      store.add((id) => call(id));
    }
    for (var i = 0; i < 500; i++) {
      store.add((id) => event(id, kind: DevEventKind.error, text: 'e$i'));
    }
    final all = store.snapshot();
    expect(all.whereType<ApiCall>().length, 5);
    expect(all.whereType<AppEvent>().length, 3);
    expect(all.whereType<AppEvent>().last.message, 'e499');
    expect(store.dropped, 497);
    // The snapshot stays in id order across both rings.
    final ids = all.map((e) => e.id).toList();
    expect(ids, [...ids]..sort());
  });

  test('a heavy log is cut by weight and the newest entry always stays', () {
    final store = DevLogStore(maxWeight: 600);
    store.add((id) => call(id, path: '/${'a' * 200}'));
    store.add((id) => call(id, path: '/${'b' * 200}'));
    final last = store.add((id) => call(id, path: '/${'c' * 5000}'));
    expect(store.snapshot().map((e) => e.id), [last]);
  });

  test('raw secrets are kept per entry, weighed, and leave with the entry', () {
    final store = DevLogStore(maxEntries: 2);
    final a = store.add((id) => call(id), secrets: {'«m1»': 'raw-one'});
    expect(store.secretsOf(a), {'«m1»': 'raw-one'});
    final before = store.weight;
    store.update(a, (e) => e, secrets: {'«m2»': 'raw-two'});
    expect(store.secretsOf(a), {'«m1»': 'raw-one', '«m2»': 'raw-two'});
    expect(store.weight, greaterThan(before));
    store.add((id) => call(id));
    store.add((id) => call(id));
    expect(store[a], isNull);
    expect(store.secretsOf(a), isEmpty);
    store.clear();
    expect(store.weight, 0);
  });

  test('a request link belongs to the store and dies with the entry', () {
    final a = DevLogStore(maxEntries: 1);
    final b = DevLogStore();
    final request = Object();
    final id = a.add((id) => call(id));
    a.link(request, id);
    expect(a.linkOf(request), id);
    expect(b.linkOf(request), isNull);
    a.add((id) => call(id));
    expect(a.linkOf(request), isNull);
  });

  test('an update of an entry that has left the log does nothing', () {
    final store = DevLogStore(maxEntries: 1);
    final a = store.add((id) => call(id));
    store.add((id) => call(id));
    store.update(a, (e) => fail('must not run'));
    expect(store.length, 1);
  });

  test(
    'writing never calls a listener at once; a burst is one event',
    () async {
      final store = DevLogStore();
      var fired = 0;
      store.changes.listen((_) => fired++);
      store.add((id) => call(id));
      store.add((id) => call(id));
      expect(fired, 0);
      await Future<void>.delayed(Duration.zero);
      expect(fired, 1);
    },
  );

  test('a quiet update still reaches listeners, once per delay', () async {
    final store = DevLogStore(quietDelay: const Duration(milliseconds: 30));
    final id = store.add((id) => event(id, kind: DevEventKind.error));
    await Future<void>.delayed(Duration.zero);
    var fired = 0;
    store.changes.listen((_) => fired++);
    for (var i = 0; i < 20; i++) {
      store.update(id, (e) => e is AppEvent ? e.repeated() : e, quiet: true);
    }
    await Future<void>.delayed(Duration.zero);
    expect(fired, 0, reason: 'not on every write');
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(fired, 1);
    expect((store[id]! as AppEvent).repeats, 21);
  });

  test('a store that was disposed can still be written to', () async {
    final store = DevLogStore()..dispose();
    store.add((id) => call(id));
    await Future<void>.delayed(Duration.zero);
    expect(store.length, 1);
  });

  test('settled waits for tracked work', () async {
    final store = DevLogStore();
    final gate = Completer<void>();
    store.track(gate.future);
    var done = false;
    unawaited(store.settled.then((_) => done = true));
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);
    gate.complete();
    await store.settled;
    expect(done, isTrue);
  });
}
