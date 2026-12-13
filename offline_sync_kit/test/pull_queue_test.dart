import 'dart:async';

import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_engine.dart';

void main() {
  late FakeEngine engine;
  late PullQueue queue;
  setUp(() {
    engine = FakeEngine();
    queue = PullQueue(engine);
  });
  tearDown(() => queue.close());

  test(
    'one pass at a time; a user refresh goes ahead of waiting background',
    () async {
      final a = queue.request(only: {'a'});
      final b = queue.request(only: {'b'});
      final c = queue.request(only: {'c'});
      final fg = queue.request(only: {'fg'}, user: true);
      await pumpEventQueue();
      expect(engine.started, [
        {'a'},
      ]);
      for (var i = 0; i < 4; i++) {
        engine.finish(i);
        await pumpEventQueue();
      }
      await Future.wait([a, b, c, fg]);
      expect(engine.started.map((s) => s!.single), ['a', 'fg', 'b', 'c']);
      expect(engine.maxActive, 1);
    },
  );

  test('user refreshes keep their own order, after the running pass', () async {
    unawaited(queue.request(only: {'run'}));
    unawaited(queue.request(only: {'bg'}));
    unawaited(queue.request(only: {'u1'}, user: true));
    unawaited(queue.request(only: {'u2'}, user: true));
    for (var i = 0; i < 4; i++) {
      await pumpEventQueue();
      engine.finish(i);
    }
    await pumpEventQueue();
    expect(engine.started.map((s) => s!.single), ['run', 'u1', 'u2', 'bg']);
  });

  test('a failing pass does not block the queue', () async {
    final bad = queue.request(only: {'a'});
    final good = queue.request(only: {'b'});
    await pumpEventQueue();
    engine.fail(0, const SyncUnauthorized('x'));
    await expectLater(bad, throwsA(isA<SyncUnauthorized>()));
    await pumpEventQueue();
    engine.finish(1);
    expect((await good).status, SyncRunStatus.completed);
  });

  test('userRefreshActive sees a running or waiting user refresh', () async {
    expect(queue.userRefreshActive, isFalse);
    final bg = queue.request(only: {'a'});
    expect(queue.userRefreshActive, isFalse);
    final fg = queue.request(only: {'b'}, user: true);
    expect(queue.userRefreshActive, isTrue);
    await pumpEventQueue();
    engine.finish(0);
    await pumpEventQueue();
    expect(queue.userRefreshActive, isTrue, reason: 'now running');
    engine.finish(1);
    await Future.wait([bg, fg]);
    expect(queue.userRefreshActive, isFalse);
  });

  group('coalescing', () {
    test('the same set waiting shares one pass and one future', () async {
      unawaited(queue.request(only: {'x'}));
      final a = queue.request(only: {'a', 'b'});
      final b = queue.request(only: {'b', 'a'});
      expect(identical(a, b), isTrue);
      await pumpEventQueue();
      engine.finish(0);
      await pumpEventQueue();
      engine.finish(1);
      await a;
      expect(engine.started, hasLength(2));
    });

    test(
      'the same set asked while it runs queues exactly one more pass',
      () async {
        final first = queue.request(only: {'a'});
        await pumpEventQueue();
        final again1 = queue.request(only: {'a'});
        final again2 = queue.request(only: {'a'});
        final again3 = queue.request(only: {'a'});
        expect(identical(again1, again2) && identical(again2, again3), isTrue);
        expect(identical(first, again1), isFalse);
        engine.finish(0);
        await pumpEventQueue();
        engine.finish(1);
        await pumpEventQueue();
        await Future.wait([first, again1]);
        expect(engine.started, hasLength(2));
      },
    );

    test('different sets are not merged; null means everything', () async {
      unawaited(queue.request());
      unawaited(queue.request(only: {'a'}));
      unawaited(queue.request(only: {'b'}));
      final all2 = queue.request();
      await pumpEventQueue();
      expect(queue.state.waiting, 3, reason: 'a, b and one more full pass');
      engine.finish(0);
      await pumpEventQueue();
      expect(engine.started, [
        null,
        {'a'},
      ]);
      await queue.close();
      await all2;
    });

    test('a user request upgrades the waiting background one', () async {
      unawaited(queue.request(only: {'run'}));
      unawaited(queue.request(only: {'x'}));
      unawaited(queue.request(only: {'y'}));
      final up = queue.request(only: {'y'}, user: true);
      await pumpEventQueue();
      engine.finish(0);
      await pumpEventQueue();
      expect(engine.started.last, {'y'}, reason: 'y jumped ahead of x');
      engine.finish(1);
      await pumpEventQueue();
      await up;
    });

    test('every caller of a shared pass sees its progress', () async {
      final seen = <String>[];
      unawaited(queue.request(only: {'run'}));
      unawaited(
        queue.request(only: {'a'}, onProgress: (p) => seen.add('1:${p.rows}')),
      );
      unawaited(
        queue.request(only: {'a'}, onProgress: (p) => seen.add('2:${p.rows}')),
      );
      await pumpEventQueue();
      engine.finish(0);
      await pumpEventQueue();
      engine.progress[1]!(const SyncProgress('a', 3));
      expect(seen, ['1:3', '2:3']);
    });
  });

  group('pause and resume', () {
    test('offline holds everything until the signal returns', () async {
      final online = StreamController<bool>();
      final q = PullQueue(engine, online: false, onlineChanges: online.stream);
      final f = q.request(only: {'a'}, user: true);
      await pumpEventQueue();
      expect(engine.started, isEmpty);
      expect(q.state.phase, QueuePhase.paused);
      expect(q.state.reason, QueuePauseReason.offline);
      online.add(true);
      await pumpEventQueue();
      expect(engine.started, hasLength(1));
      expect(q.state.phase, QueuePhase.running);
      engine.finish(0);
      await f;
      await pumpEventQueue();
      expect(q.state, const QueueState(QueuePhase.idle));
      await q.close();
      await online.close();
    });

    test(
      'background holds background passes, a user refresh still runs',
      () async {
        final fg = StreamController<bool>();
        final q = PullQueue(
          engine,
          foreground: false,
          foregroundChanges: fg.stream,
        );
        final bg = q.request(only: {'bg'});
        await pumpEventQueue();
        expect(engine.started, isEmpty);
        expect(q.state.reason, QueuePauseReason.background);
        final user = q.request(only: {'u'}, user: true);
        await pumpEventQueue();
        expect(engine.started.single, {'u'});
        engine.finish(0);
        await user;
        await pumpEventQueue();
        expect(engine.started, hasLength(1), reason: 'bg still waits');
        fg.add(true);
        await pumpEventQueue();
        expect(engine.started.last, {'bg'});
        engine.finish(1);
        await bg;
        await q.close();
        await fg.close();
      },
    );
  });

  group('cancel', () {
    test(
      'stops the running pass through the engine and drops the waiting',
      () async {
        final run = queue.request(only: {'a'});
        final waiting = queue.request(only: {'b'});
        await pumpEventQueue();
        queue.cancel();
        expect(engine.cancels, 1);
        expect((await waiting).status, SyncRunStatus.cancelled);
        engine.finish(0, SyncRunStatus.cancelled);
        expect((await run).status, SyncRunStatus.cancelled);
        // The queue is usable afterwards.
        final next = queue.request(only: {'c'});
        await pumpEventQueue();
        engine.finish(1);
        expect((await next).status, SyncRunStatus.completed);
      },
    );

    test('with nothing running the engine is not told', () async {
      queue.cancel();
      expect(engine.cancels, 0);
    });
  });

  test('states: idle, running, idle', () async {
    final seen = <QueueState>[];
    final sub = queue.states.listen(seen.add);
    final f = queue.request(only: {'a'});
    await pumpEventQueue();
    engine.finish(0);
    await f;
    await pumpEventQueue();
    expect(seen, [
      const QueueState(QueuePhase.running),
      const QueueState(QueuePhase.idle),
    ]);
    await sub.cancel();
  });

  test('queues are per instance: two engines run side by side', () async {
    final other = FakeEngine();
    final q2 = PullQueue(other);
    unawaited(queue.request(only: {'a'}));
    unawaited(q2.request(only: {'a'}));
    await pumpEventQueue();
    expect(engine.started, hasLength(1));
    expect(other.started, hasLength(1));
    await q2.close();
  });
}
