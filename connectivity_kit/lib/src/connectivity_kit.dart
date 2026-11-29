import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'prober.dart';
import 'radio_source.dart';
import 'status.dart';

/// One instance per app, created and disposed by the app (never dispose a
/// singleton you did not create). Call [start] once after construction.
///
/// Rules: no radio = offline at once; a radio coming back or a reported
/// request failure = uncertain + a probe; only a probe can say online or
/// offline. Probes hit [apiHealthUrl] first; public [fallbackUrls] are asked
/// only when ours fails, to tell `serverUnreachable` from `probeFailed`.
class ConnectivityKit {
  ConnectivityKit({
    required this.apiHealthUrl,
    this.fallbackUrls = const [],
    this.probeTimeout = const Duration(seconds: 5),
    this.checkInterval = const Duration(seconds: 30),
    this.debounce = const Duration(milliseconds: 500),
    RadioSource? radio,
    Prober? prober,
    this.observeLifecycle = true,
  }) : _radio = radio ?? ConnectivityPlusRadio(),
       _prober = prober ?? HttpProber(),
       _ownsProber = prober == null;

  /// Optional public hosts; they only matter when [apiHealthUrl] fails.
  static final defaultPublicFallbacks = [
    Uri.parse('https://one.one.one.one'),
    Uri.parse('https://captive.apple.com/hotspot-detect.html'),
  ];

  /// Our own server's health endpoint. Always probed first.
  final Uri apiHealthUrl;
  final List<Uri> fallbackUrls;
  final Duration probeTimeout;

  /// Re-probe period while not online and a radio is up. [Duration.zero] = off.
  final Duration checkInterval;

  /// Radio "up" events within this window collapse into one probe.
  final Duration debounce;
  final bool observeLifecycle;

  final RadioSource _radio;
  final Prober _prober;
  final bool _ownsProber;

  final _value = ValueNotifier<ConnectivityStatus>(ConnectivityStatus.unknown);
  final _controller = StreamController<ConnectivityStatus>.broadcast();

  StreamSubscription<bool>? _radioSub;
  AppLifecycleListener? _lifecycle;
  Timer? _debounceTimer;
  Timer? _intervalTimer;
  Future<bool>? _inFlight;
  int _generation = 0;
  bool _radioUp = true;
  bool _started = false;
  bool _paused = false;
  bool _disposed = false;

  ConnectivityStatus get status => _value.value;
  Stream<ConnectivityStatus> get stream => _controller.stream;
  ValueListenable<ConnectivityStatus> get listenable => _value;

  bool get _active => !_disposed && !_paused;

  /// Reads the radio, listens for changes, runs the first check.
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    if (observeLifecycle) {
      _lifecycle = AppLifecycleListener(onStateChange: handleLifecycle);
    }
    await _begin();
  }

  /// Pauses on `paused`, resumes (one check) on `resumed`. Wired to
  /// [AppLifecycleListener] automatically when [observeLifecycle] is true.
  void handleLifecycle(AppLifecycleState state) {
    if (!_started || _disposed) return;
    if (state == AppLifecycleState.paused && !_paused) {
      _paused = true;
      _cancelWork();
    } else if (state == AppLifecycleState.resumed && _paused) {
      _paused = false;
      _begin();
    }
  }

  /// Feed real request results from your HTTP client. One failure only makes
  /// the status uncertain and triggers an immediate probe.
  void reportRequestOutcome(RequestOutcome outcome) {
    if (!_active || !_started) return;
    if (outcome == RequestOutcome.ok) {
      _radioUp = true;
      _set(ConnectivityState.online, ConnectivityReason.probeOk);
      _schedule();
      return;
    }
    if (!_radioUp) return;
    if (status.isOnline || status.state == ConnectivityState.unknown) {
      _set(ConnectivityState.uncertain, ConnectivityReason.requestFailed);
    }
    _check();
  }

  /// One-shot check for right before a submit. True when our server answered.
  Future<bool> ensureReachable({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (_disposed || !_radioUp) return false;
    return _check().timeout(timeout, onTimeout: () => false);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _cancelWork();
    _lifecycle?.dispose();
    if (_ownsProber) _prober.close();
    _controller.close();
    _value.dispose();
  }

  Future<void> _begin() async {
    _radioSub = _radio.changes.listen(_onRadio);
    bool up;
    try {
      up = await _radio.current();
    } catch (_) {
      up = true;
    }
    if (!_active) return;
    _radioUp = up;
    if (!up) {
      _set(ConnectivityState.offline, ConnectivityReason.radioNone);
      return;
    }
    await _check();
  }

  void _onRadio(bool up) {
    if (!_active) return;
    _debounceTimer?.cancel();
    if (!up) {
      _radioUp = false;
      _invalidate();
      _set(ConnectivityState.offline, ConnectivityReason.radioNone);
      return;
    }
    if (!_radioUp) {
      _radioUp = true;
      _set(ConnectivityState.uncertain, ConnectivityReason.radioUp);
    }
    _debounceTimer = Timer(debounce, _check);
  }

  /// Drops timers and any in-flight probe result (it is stale now).
  void _invalidate() {
    _generation++;
    _inFlight = null;
    _intervalTimer?.cancel();
    _intervalTimer = null;
  }

  void _cancelWork() {
    _radioSub?.cancel();
    _radioSub = null;
    _debounceTimer?.cancel();
    _invalidate();
  }

  /// Shared probe: concurrent callers join the one in flight.
  Future<bool> _check() {
    final running = _inFlight;
    if (running != null) return running;
    final generation = _generation;
    late final Future<bool> future;
    future = _runProbe(generation).whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    return _inFlight = future;
  }

  Future<bool> _runProbe(int generation) async {
    final ours = await _reach(apiHealthUrl, isOurs: true);
    var internet = ours;
    if (!ours && fallbackUrls.isNotEmpty) {
      final results = await Future.wait(
        fallbackUrls.map((u) => _reach(u, isOurs: false)),
      );
      internet = results.any((r) => r);
    }
    if (_active && generation == _generation) {
      if (ours) {
        _set(ConnectivityState.online, ConnectivityReason.probeOk);
      } else {
        _set(
          ConnectivityState.offline,
          internet
              ? ConnectivityReason.serverUnreachable
              : ConnectivityReason.probeFailed,
        );
      }
      _schedule();
    }
    return ours;
  }

  /// 2xx/3xx = reachable; a 4xx from OUR server too (it answered); 5xx and
  /// no response = unreachable.
  Future<bool> _reach(Uri url, {required bool isOurs}) async {
    int? code;
    try {
      code = await _prober.probe(url, probeTimeout);
    } catch (_) {
      code = null;
    }
    if (code == null) return false;
    return code < 400 || (isOurs && code < 500);
  }

  void _schedule() {
    _intervalTimer?.cancel();
    _intervalTimer = null;
    if (checkInterval > Duration.zero && _radioUp && !status.isOnline) {
      _intervalTimer = Timer(checkInterval, _check);
    }
  }

  void _set(ConnectivityState state, ConnectivityReason reason) {
    final next = ConnectivityStatus(state, reason);
    if (next == status) return;
    _value.value = next;
    _controller.add(next);
  }
}
