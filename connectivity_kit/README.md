# connectivity_kit

A correct online/offline signal. No state-management dependency: a `Stream`
and a `ValueListenable`, so Riverpod, Bloc and Provider apps can all wrap it.

## Why not just the two packages

- `connectivity_plus` (7.3.2) only reports the radio (Wi-Fi/mobile/none). It
  does not prove the internet works.
- `internet_connection_checker_plus` (3.1.2) probes several hosts, but it
  collapses them into one bool ("any host answered"). It cannot say "our
  server first", and cannot tell "internet works, our server does not" from
  "no internet". What matters to an app is reaching **its own** server.

**Decision:** the kit uses `connectivity_plus` for the radio and a thin
`package:http` HEAD probe (`HttpProber`) of its own. It does not depend on
`internet_connection_checker_plus`. The probe is behind the `Prober` interface
if you want to swap it.

## Behaviour

| Event | Result |
|---|---|
| no radio | `offline / radioNone`, immediately |
| radio back / changed | `uncertain / radioUp`, debounced probe |
| our server answers 2xx/3xx/4xx | `online / probeOk` |
| ours fails, a fallback answers 2xx/3xx | `offline / serverUnreachable` |
| nothing answers (or ours returns 5xx) | `offline / probeFailed` |
| `reportRequestOutcome(unreachable)` | `uncertain / requestFailed` + immediate probe; never offline alone |
| `reportRequestOutcome(ok)` | `online` |

"Our server first": `apiHealthUrl` (required) is probed alone first. The
`fallbackUrls` (default none; `ConnectivityKit.defaultPublicFallbacks` has
Cloudflare and Apple) are asked only when ours fails, so no third-party traffic
while your server is fine. A 4xx counts as reachable for our server only.

Re-probe every `checkInterval` (30 s, `Duration.zero` = off) only while not
online. Online is not polled: radio changes and reported request failures
trigger checks. On `AppLifecycleState.paused` the radio listener and all timers
stop; on `resumed` one check runs.

## Use

```dart
final kit = ConnectivityKit(
  apiHealthUrl: Uri.parse('https://api.example.com/health'),
  fallbackUrls: ConnectivityKit.defaultPublicFallbacks, // optional
);
await kit.start();
// ... whoever creates it disposes it:
kit.dispose();

kit.stream;      // Stream<ConnectivityStatus>
kit.listenable;  // ValueListenable<ConnectivityStatus>
if (await kit.ensureReachable()) { /* submit */ }
```

Riverpod: `StreamProvider((ref) => kit.stream)` with `kit` from a provider that
calls `ref.onDispose(kit.dispose)`.

### Feeding real requests (Dio, no dependency added)

The kit has no Dio dependency; wiring is six lines in your app:

```dart
dio.interceptors.add(InterceptorsWrapper(
  onResponse: (r, h) { kit.reportRequestOutcome(RequestOutcome.ok); h.next(r); },
  onError: (e, h) {
    final noResponse = e.response == null &&
        e.type != DioExceptionType.cancel;
    kit.reportRequestOutcome(
        noResponse ? RequestOutcome.unreachable : RequestOutcome.ok);
    h.next(e);
  },
));
```

### Widgets (`import 'package:connectivity_kit/widgets.dart'`)

- `ConnectivityBuilder(kit:, builder:)`
- `OfflineBanner(kit:, message:, delay: 3s)` - neutral colours from the theme,
  appears only after being offline for `delay`, hides at once on recovery.

## Tests

`flutter test` - fake radio, fake prober, `fake_async` clock.
