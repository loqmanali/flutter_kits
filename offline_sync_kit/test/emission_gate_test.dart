import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 12);

  /// A gate on the fake clock of [fa].
  ReplicaEmissionGate gateOn(FakeAsync fa) =>
      ReplicaEmissionGate(now: () => fa.getClock(t0).now());

  void elapse(FakeAsync fa, int ms) {
    fa.elapse(Duration(milliseconds: ms));
    fa.flushMicrotasks();
  }

  test('idle gate: every raw emission is mapped, in order', () {
    fakeAsync((fa) {
      final gate = gateOn(fa);
      final source = StreamController<int>();
      final out = <int>[];
      gate.coalesce<int, int>('notes', source.stream, (v) => v).listen(out.add);
      for (var i = 1; i <= 20; i++) {
        source.add(i);
      }
      fa.flushMicrotasks();
      expect(out, List.generate(20, (i) => i + 1));
    });
  });

  test('busy: first at once, a burst thins out, the last always lands', () {
    fakeAsync((fa) {
      final gate = gateOn(fa);
      final source = StreamController<int>();
      final out = <int>[];
      gate.coalesce<int, int>('notes', source.stream, (v) => v).listen(out.add);
      final release = gate.hold('notes');
      source.add(1);
      fa.flushMicrotasks();
      expect(out, [1]);
      for (var i = 2; i <= 30; i++) {
        source.add(i);
      }
      fa.flushMicrotasks();
      expect(out, [1], reason: 'inside the floor nothing more is mapped');
      elapse(fa, 499);
      expect(out, [1]);
      elapse(fa, 2);
      expect(out, [1, 30], reason: 'only the latest value of the burst');
      release();
    });
  });

  test('release maps the pending latest value immediately', () {
    fakeAsync((fa) {
      final gate = gateOn(fa);
      final source = StreamController<int>();
      final out = <int>[];
      gate.coalesce<int, int>('notes', source.stream, (v) => v).listen(out.add);
      final release = gate.hold('notes');
      source.add(1);
      fa.flushMicrotasks();
      source.add(2);
      source.add(3);
      fa.flushMicrotasks();
      expect(out, [1]);
      release();
      fa.flushMicrotasks();
      expect(out, [1, 3]);
    });
  });

  test('a busy dataset never thins another dataset', () {
    fakeAsync((fa) {
      final gate = gateOn(fa);
      final tags = StreamController<int>();
      final out = <int>[];
      gate.coalesce<int, int>('tags', tags.stream, (v) => v).listen(out.add);
      final release = gate.hold('notes');
      for (var i = 1; i <= 5; i++) {
        tags.add(i);
      }
      fa.flushMicrotasks();
      expect(out, [1, 2, 3, 4, 5]);
      expect(gate.isBusy('notes'), isTrue);
      expect(gate.isBusy('tags'), isFalse);
      release();
    });
  });

  test('holds are ref-counted and release is idempotent', () {
    final gate = ReplicaEmissionGate();
    final a = gate.hold('notes');
    final b = gate.hold('notes');
    expect(gate.isBusy('notes'), isTrue);
    a();
    a();
    expect(gate.isBusy('notes'), isTrue, reason: 'b still holds');
    b();
    expect(gate.isBusy('notes'), isFalse);
  });

  test('guard holds while the body runs and releases on commit', () async {
    final gate = ReplicaEmissionGate();
    final during = <bool>[];
    final result = await gate.guard('notes', () async {
      await Future<void>.delayed(Duration.zero);
      during.add(gate.isBusy('notes'));
      return 7;
    });
    expect(result, 7);
    expect(during, [true]);
    expect(gate.isBusy('notes'), isFalse);
  });

  test('guard releases on rollback and rethrows', () async {
    final gate = ReplicaEmissionGate();
    await expectLater(
      gate.guard<void>('notes', () async {
        expect(gate.isBusy('notes'), isTrue);
        throw StateError('rolled back');
      }),
      throwsStateError,
    );
    expect(gate.isBusy('notes'), isFalse);
  });

  test('errors keep their place in the order', () {
    fakeAsync((fa) {
      final gate = gateOn(fa);
      final events = <String>[];
      gate
          .coalesce<int, int>(
            'notes',
            Stream<int>.multi((c) {
              c
                ..add(1)
                ..addError('boom')
                ..add(2)
                ..close();
            }),
            (v) => v,
          )
          .listen(
            (v) => events.add('v$v'),
            onError: (Object e) => events.add('e'),
          );
      fa.flushMicrotasks();
      expect(events, ['v1', 'e', 'v2']);
    });
  });

  test('cancel leaves no timer and no emission', () async {
    // Real async: cancelling a broadcast subscription finishes outside the
    // fake zone's microtask queue.
    final gate = ReplicaEmissionGate(floor: const Duration(milliseconds: 20));
    final source = StreamController<int>();
    final out = <int>[];
    final sub = gate
        .coalesce<int, int>('notes', source.stream, (v) => v)
        .listen(out.add);
    final release = gate.hold('notes');
    source.add(1);
    await pumpEventQueue();
    source.add(2); // waits for the floor
    await pumpEventQueue();
    await sub.cancel();
    release();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(out, [1]);
    expect(source.hasListener, isFalse);
  });
}
