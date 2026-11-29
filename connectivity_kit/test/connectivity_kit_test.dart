import 'package:connectivity_kit/connectivity_kit.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

final _api = Uri.parse('https://api.test/health');
final _pub = Uri.parse('https://public.test');

const _online = ConnectivityStatus(
  ConnectivityState.online,
  ConnectivityReason.probeOk,
);
const _radioNone = ConnectivityStatus(
  ConnectivityState.offline,
  ConnectivityReason.radioNone,
);
const _radioUp = ConnectivityStatus(
  ConnectivityState.uncertain,
  ConnectivityReason.radioUp,
);
const _requestFailed = ConnectivityStatus(
  ConnectivityState.uncertain,
  ConnectivityReason.requestFailed,
);

ConnectivityStatus _off(ConnectivityReason r) =>
    ConnectivityStatus(ConnectivityState.offline, r);

class _Rig {
  _Rig({
    bool radioUp = true,
    Duration checkInterval = const Duration(seconds: 30),
    List<Uri> fallbacks = const [],
  }) : radio = FakeRadio(up: radioUp),
       prober = FakeProber() {
    prober.codes['api.test'] = 200;
    prober.codes['public.test'] = 200;
    kit = ConnectivityKit(
      apiHealthUrl: _api,
      fallbackUrls: fallbacks,
      checkInterval: checkInterval,
      radio: radio,
      prober: prober,
      observeLifecycle: false,
    );
  }

  final FakeRadio radio;
  final FakeProber prober;
  late final ConnectivityKit kit;
}

void _settle(FakeAsync a, [Duration d = Duration.zero]) {
  a.flushMicrotasks();
  a.elapse(d);
  a.flushMicrotasks();
}

void main() {
  test('radio none at start -> offline immediately, no probe', () {
    fakeAsync((a) {
      final r = _Rig(radioUp: false);
      r.kit.start();
      _settle(a);
      expect(r.kit.status, _radioNone);
      expect(r.prober.calls, isEmpty);
      r.kit.dispose();
    });
  });

  test('radio lost while online -> offline with no waiting', () {
    fakeAsync((a) {
      final r = _Rig();
      r.kit.start();
      _settle(a);
      expect(r.kit.status, _online);
      r.radio.emit(false);
      a.flushMicrotasks();
      expect(r.kit.status, _radioNone);
      r.kit.dispose();
    });
  });

  test('radio back -> uncertain -> probe ok -> online', () {
    fakeAsync((a) {
      final r = _Rig(radioUp: false);
      final seen = <ConnectivityStatus>[];
      r.kit.stream.listen(seen.add);
      r.kit.start();
      _settle(a);
      r.radio.emit(true);
      a.flushMicrotasks();
      expect(r.kit.status, _radioUp);
      _settle(a, const Duration(milliseconds: 500));
      expect(r.kit.status, _online);
      expect(seen, [_radioNone, _radioUp, _online]);
      r.kit.dispose();
    });
  });

  test('our server down, public up -> offline serverUnreachable', () {
    fakeAsync((a) {
      final r = _Rig(fallbacks: [_pub]);
      r.prober.codes['api.test'] = null;
      r.kit.start();
      _settle(a);
      expect(r.kit.status, _off(ConnectivityReason.serverUnreachable));
      expect(r.prober.calls.first, _api);
      r.kit.dispose();
    });
  });

  test('nothing answers -> offline probeFailed', () {
    fakeAsync((a) {
      final r = _Rig(fallbacks: [_pub]);
      r.prober.codes['api.test'] = null;
      r.prober.codes['public.test'] = null;
      r.kit.start();
      _settle(a);
      expect(r.kit.status, _off(ConnectivityReason.probeFailed));
      r.kit.dispose();
    });
  });

  test('public fallbacks are not asked when our server answers', () {
    fakeAsync((a) {
      final r = _Rig(fallbacks: [_pub]);
      r.kit.start();
      _settle(a);
      expect(r.prober.callsTo('public.test'), 0);
      r.kit.dispose();
    });
  });

  test('status rule: 4xx from ours = online; 5xx from ours = offline', () {
    fakeAsync((a) {
      final r = _Rig(checkInterval: Duration.zero);
      r.prober.codes['api.test'] = 404;
      r.kit.start();
      _settle(a);
      expect(r.kit.status, _online);
      r.prober.codes['api.test'] = 503;
      r.kit.ensureReachable();
      _settle(a);
      expect(r.kit.status, _off(ConnectivityReason.probeFailed));
      r.kit.dispose();
    });
  });

  test('4xx from a public fallback does not prove internet', () {
    fakeAsync((a) {
      final r = _Rig(fallbacks: [_pub]);
      r.prober.codes['api.test'] = null;
      r.prober.codes['public.test'] = 403;
      r.kit.start();
      _settle(a);
      expect(r.kit.status, _off(ConnectivityReason.probeFailed));
      r.kit.dispose();
    });
  });

  test('one reported failure -> uncertain + probe, not offline alone', () {
    fakeAsync((a) {
      final r = _Rig();
      r.kit.start();
      _settle(a);
      r.prober.hang = true;
      r.kit.reportRequestOutcome(RequestOutcome.unreachable);
      a.flushMicrotasks();
      expect(r.kit.status, _requestFailed);
      expect(r.prober.calls.length, 2);
      r.prober.release();
      _settle(a);
      expect(r.kit.status, _online);
      r.kit.dispose();
    });
  });

  test('reported failure confirmed by the probe -> offline', () {
    fakeAsync((a) {
      final r = _Rig();
      r.kit.start();
      _settle(a);
      r.prober.codes['api.test'] = null;
      r.kit.reportRequestOutcome(RequestOutcome.unreachable);
      _settle(a);
      expect(r.kit.status, _off(ConnectivityReason.probeFailed));
      r.kit.reportRequestOutcome(RequestOutcome.ok);
      expect(r.kit.status, _online);
      r.kit.dispose();
    });
  });

  test('radio flaps within the debounce window cause one probe', () {
    fakeAsync((a) {
      final r = _Rig(radioUp: false);
      r.kit.start();
      _settle(a);
      for (var i = 0; i < 4; i++) {
        r.radio.emit(true);
        a.elapse(const Duration(milliseconds: 100));
      }
      _settle(a, const Duration(seconds: 1));
      expect(r.prober.calls.length, 1);
      r.kit.dispose();
    });
  });

  test('radio none during a probe discards its stale result', () {
    fakeAsync((a) {
      final r = _Rig();
      r.prober.hang = true;
      r.kit.start();
      a.flushMicrotasks();
      r.radio.emit(false);
      r.prober.release();
      _settle(a);
      expect(r.kit.status, _radioNone);
      r.kit.dispose();
    });
  });

  test('re-probes every checkInterval while offline; 0 turns it off', () {
    fakeAsync((a) {
      final r = _Rig();
      r.prober.codes['api.test'] = null;
      r.kit.start();
      _settle(a);
      expect(r.prober.calls.length, 1);
      _settle(a, const Duration(seconds: 30));
      expect(r.prober.calls.length, 2);
      r.prober.codes['api.test'] = 200;
      _settle(a, const Duration(seconds: 30));
      expect(r.kit.status, _online);
      _settle(a, const Duration(minutes: 5));
      expect(r.prober.calls.length, 3, reason: 'no timer while online');
      r.kit.dispose();

      final off = _Rig(checkInterval: Duration.zero);
      off.prober.codes['api.test'] = null;
      off.kit.start();
      _settle(a, const Duration(minutes: 5));
      expect(off.prober.calls.length, 1);
      off.kit.dispose();
    });
  });

  test('background pauses timers/listeners, resume probes once', () {
    fakeAsync((a) {
      final r = _Rig();
      r.prober.codes['api.test'] = null;
      r.kit.start();
      _settle(a);
      expect(r.prober.calls.length, 1);

      r.kit.handleLifecycle(AppLifecycleState.paused);
      expect(r.radio.controller.hasListener, isFalse);
      _settle(a, const Duration(minutes: 5));
      expect(r.prober.calls.length, 1, reason: 'interval timer is paused');

      r.prober.codes['api.test'] = 200;
      r.kit.handleLifecycle(AppLifecycleState.resumed);
      _settle(a);
      expect(r.prober.calls.length, 2);
      expect(r.kit.status, _online);
      expect(r.radio.controller.hasListener, isTrue);
      r.kit.dispose();
    });
  });

  test('dispose cancels timers, listeners and closes the stream', () {
    fakeAsync((a) {
      final r = _Rig();
      r.prober.codes['api.test'] = null;
      var done = false;
      r.kit.stream.listen((_) {}, onDone: () => done = true);
      r.kit.start();
      _settle(a);
      r.radio.emit(true); // arms the debounce timer too
      a.flushMicrotasks();
      expect(a.nonPeriodicTimerCount, greaterThan(0));
      r.kit.dispose();
      a.flushMicrotasks();
      expect(a.nonPeriodicTimerCount, 0);
      expect(r.radio.controller.hasListener, isFalse);
      expect(done, isTrue);
      expect(r.prober.closed, isFalse, reason: 'injected prober is the app\'s');
    });
  });

  test('ensureReachable: true when ours answers, false on timeout', () {
    fakeAsync((a) {
      final r = _Rig();
      r.kit.start();
      _settle(a);
      bool? ok;
      r.kit.ensureReachable().then((v) => ok = v);
      _settle(a);
      expect(ok, isTrue);

      r.prober.hang = true;
      ok = null;
      r.kit
          .ensureReachable(timeout: const Duration(seconds: 2))
          .then((v) => ok = v);
      _settle(a, const Duration(seconds: 1));
      expect(ok, isNull);
      _settle(a, const Duration(seconds: 1));
      expect(ok, isFalse);
      r.prober.release();
      r.kit.dispose();
    });
  });

  test('ensureReachable is false at once when no radio', () {
    fakeAsync((a) {
      final r = _Rig(radioUp: false);
      r.kit.start();
      _settle(a);
      bool? ok;
      r.kit.ensureReachable().then((v) => ok = v);
      a.flushMicrotasks();
      expect(ok, isFalse);
      r.kit.dispose();
    });
  });
}
