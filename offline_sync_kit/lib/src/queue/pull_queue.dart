import 'dart:async';

import 'package:offline_sync_kit/src/engine/sync_engine.dart';
import 'package:offline_sync_kit/src/engine/sync_outcome.dart';
import 'package:offline_sync_kit/src/queue/queue_state.dart';

/// One heavy sync pass at a time per engine (parallel passes starve the
/// UI isolate). Instance-based; two engines have two queues.
///
/// - Passes run strictly one after another; a user refresh goes ahead of every
///   waiting background request, never ahead of the running pass.
/// - A request for the same dataset set as one already waiting shares it; the
///   same set asked while it runs queues exactly one more pass (the data may
///   have changed since it started). A user request upgrades a waiting
///   background one.
/// - [cancel] stops the running pass between pages (it resumes from its cursor)
///   and drops everything waiting.
/// - Signals are plain streams, so the kit stays Flutter-free: feed
///   [foregroundChanges] from a `WidgetsBindingObserver`. Offline holds every
///   request; background holds the background ones. A pass already running is
///   left to finish.
class PullQueue {
  PullQueue(
    this.engine, {
    this._online = true,
    this._foreground = true,
    Stream<bool>? onlineChanges,
    Stream<bool>? foregroundChanges,
  }) {
    _subs = [
      ?onlineChanges?.listen((v) {
        _online = v;
        _changed();
      }),
      ?foregroundChanges?.listen((v) {
        _foreground = v;
        _changed();
      }),
    ];
  }

  final SyncEngine engine;
  final _waiting = <_Request>[];
  final _states = StreamController<QueueState>.broadcast();
  late final List<StreamSubscription<bool>> _subs;
  _Request? _running;
  bool _online;
  bool _foreground;
  var _closed = false;
  QueueState _last = const QueueState(QueuePhase.idle);

  /// Distinct states only, starting after the first change.
  Stream<QueueState> get states => _states.stream;
  QueueState get state => _last;

  /// A user refresh runs or waits: background fills give way to it.
  bool get userRefreshActive =>
      (_running?.user ?? false) || _waiting.any((r) => r.user);

  /// Runs `engine.sync(only: only)` when its turn comes. [only] null means
  /// every dataset. The future completes with the outcome, or with the typed
  /// error the engine threw; one failing pass never blocks the next.
  Future<SyncOutcome> request({
    Set<String>? only,
    bool user = false,
    void Function(SyncProgress)? onProgress,
  }) {
    if (_closed) throw StateError('PullQueue is closed');
    final key = _keyOf(only);
    for (final r in _waiting) {
      if (r.key == key) {
        if (user && !r.user) {
          r.user = true;
          _waiting
            ..remove(r)
            ..insert(_waiting.where((w) => w.user).length, r);
        }
        if (onProgress != null) r.listeners.add(onProgress);
        return r.completer.future;
      }
    }
    final r = _Request(key, only, user);
    if (onProgress != null) r.listeners.add(onProgress);
    if (user) {
      _waiting.insert(_waiting.where((w) => w.user).length, r);
    } else {
      _waiting.add(r);
    }
    _changed();
    return r.completer.future;
  }

  /// Stops the running pass at its next page boundary and completes every
  /// waiting request with a `cancelled` outcome.
  void cancel() {
    if (_running != null) engine.cancel();
    final dropped = [..._waiting];
    _waiting.clear();
    for (final r in dropped) {
      r.completer.complete(
        const SyncOutcome(
          status: SyncRunStatus.cancelled,
          rowsApplied: {},
          unregistered: [],
        ),
      );
    }
    _changed();
  }

  Future<void> close() async {
    if (_closed) return;
    cancel();
    _closed = true;
    for (final s in _subs) {
      await s.cancel();
    }
    await _states.close();
  }

  static String _keyOf(Set<String>? only) =>
      only == null ? '*' : (only.toList()..sort()).join(',');

  /// The first waiting request the signals allow to start, or null.
  _Request? get _startable {
    if (!_online) return null;
    for (final r in _waiting) {
      if (_foreground || r.user) return r;
    }
    return null;
  }

  void _changed() {
    if (_running == null && !_closed) {
      final next = _startable;
      if (next != null) {
        _waiting.remove(next);
        unawaited(_start(next));
      }
    }
    _emit();
  }

  Future<void> _start(_Request r) async {
    _running = r;
    _emit();
    try {
      r.completer.complete(
        await engine.sync(only: r.only, onProgress: r.progress),
      );
    } catch (error, stack) {
      r.completer.completeError(error, stack);
    } finally {
      _running = null;
      _changed();
    }
  }

  void _emit() {
    final QueueState next;
    if (_running != null) {
      next = QueueState(QueuePhase.running, waiting: _waiting.length);
    } else if (_waiting.isNotEmpty) {
      next = QueueState(
        QueuePhase.paused,
        reason: _online
            ? QueuePauseReason.background
            : QueuePauseReason.offline,
        waiting: _waiting.length,
      );
    } else {
      next = const QueueState(QueuePhase.idle);
    }
    if (next == _last || _states.isClosed) return;
    _last = next;
    _states.add(next);
  }
}

class _Request {
  _Request(this.key, this.only, this.user);

  final String key;
  final Set<String>? only;
  bool user;
  final completer = Completer<SyncOutcome>();
  final listeners = <void Function(SyncProgress)>[];

  void progress(SyncProgress p) {
    for (final l in listeners) {
      l(p);
    }
  }
}
