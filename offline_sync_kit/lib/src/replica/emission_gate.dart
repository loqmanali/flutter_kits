import 'dart:async';
import 'dart:collection';

/// Busy, per dataset wire, exactly while a pull pass is writing that dataset.
///
/// A host's `watch()` re-runs its query on every committed page; a pass writes
/// pages quickly, so a list decoding its whole window per page starves the UI.
/// While a wire is busy, [coalesce] thins the stream of that wire only: the
/// first value goes out at once, then only the latest, no sooner than
/// `max(floor, 3 x the last mapping)` later, flushed the moment the hold is
/// released. The gate decides WHEN a mapping runs, never what it emits. Other
/// datasets are never slowed down.
///
/// Instance-based: one per engine, handed to the engine and the reader.
final class ReplicaEmissionGate {
  ReplicaEmissionGate({
    this.floor = const Duration(milliseconds: 500),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration floor;
  final DateTime Function() _now;
  final _holds = <String, int>{};
  final _released = <String, StreamController<void>>{};

  bool isBusy(String wire) => (_holds[wire] ?? 0) > 0;

  /// Fires when the last hold of [wire] is released.
  Stream<void> released(String wire) => _controller(wire).stream;

  StreamController<void> _controller(String wire) =>
      _released.putIfAbsent(wire, StreamController<void>.broadcast);

  /// Marks [wire] busy until the returned callback runs. Ref-counted; the
  /// callback is idempotent.
  void Function() hold(String wire) {
    _holds[wire] = (_holds[wire] ?? 0) + 1;
    var done = false;
    return () {
      if (done) return;
      done = true;
      final left = _holds[wire]! - 1;
      if (left > 0) {
        _holds[wire] = left;
        return;
      }
      _holds.remove(wire);
      _controller(wire).add(null);
    };
  }

  /// Runs [body] with [wire] held; released when it returns (commit) or
  /// throws (rollback), after the body's own writes are over.
  Future<T> guard<T>(String wire, Future<T> Function() body) async {
    final release = hold(wire);
    try {
      return await body();
    } finally {
      release();
    }
  }

  /// `source.asyncMap(onLocal)` that thins itself while [wire] is busy.
  /// Idle: every value is mapped, in order. Errors keep their place.
  /// Cancelling cancels the timer and the source; nothing is emitted after.
  Stream<R> coalesce<T, R>(
    String wire,
    Stream<T> source,
    FutureOr<R> Function(T value) onLocal,
  ) {
    final start = _now();
    Duration elapsed() => _now().difference(start);
    final queue = Queue<_Event<T>>();
    late final StreamController<R> out;
    StreamSubscription<T>? sub;
    StreamSubscription<void>? releaseSub;
    Timer? timer;
    var processing = false;
    var cancelled = false;
    var sourceDone = false;
    Duration? lastFinish;
    var lastCost = Duration.zero;

    void pump() {
      if (cancelled) return;
      if (isBusy(wire)) {
        while (queue.length > 1 &&
            queue.first is _Value<T> &&
            queue.elementAt(1) is _Value<T>) {
          queue.removeFirst();
        }
      }
      if (processing || timer != null) return;
      if (queue.isEmpty) {
        if (sourceDone) unawaited(out.close());
        return;
      }
      final head = queue.first;
      if (head is _Failure<T>) {
        queue.removeFirst();
        out.addError(head.error, head.stack);
        pump();
        return;
      }
      if (isBusy(wire) && lastFinish != null) {
        final spacing = lastCost * 3 > floor ? lastCost * 3 : floor;
        final wait = lastFinish! + spacing - elapsed();
        if (wait > Duration.zero) {
          timer = Timer(wait, () {
            timer = null;
            pump();
          });
          return;
        }
      }
      queue.removeFirst();
      processing = true;
      final started = elapsed();
      unawaited(() async {
        try {
          final result = await onLocal((head as _Value<T>).value);
          if (!cancelled) out.add(result);
        } catch (error, stack) {
          if (!cancelled) out.addError(error, stack);
        } finally {
          processing = false;
          lastCost = elapsed() - started;
          lastFinish = elapsed();
          pump();
        }
      }());
    }

    out = StreamController<R>(
      onListen: () {
        sub = source.listen(
          (value) {
            queue.add(_Value<T>(value));
            pump();
          },
          onError: (Object error, StackTrace stack) {
            queue.add(_Failure<T>(error, stack));
            pump();
          },
          onDone: () {
            sourceDone = true;
            pump();
          },
        );
        releaseSub = released(wire).listen((_) {
          timer?.cancel();
          timer = null;
          pump();
        });
      },
      onPause: () => sub?.pause(),
      onResume: () => sub?.resume(),
      onCancel: () async {
        cancelled = true;
        timer?.cancel();
        timer = null;
        queue.clear();
        await releaseSub?.cancel();
        await sub?.cancel();
      },
    );
    return out.stream;
  }
}

sealed class _Event<T> {
  const _Event();
}

final class _Value<T> extends _Event<T> {
  const _Value(this.value);
  final T value;
}

final class _Failure<T> extends _Event<T> {
  const _Failure(this.error, this.stack);
  final Object error;
  final StackTrace stack;
}
