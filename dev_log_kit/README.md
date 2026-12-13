# dev_log_kit

A tester log for **internal and tester builds only**. It records HTTP calls,
uncaught errors and app events in a bounded in-memory store, masks credentials,
shows them on screen and shares them as a text file. No state-management
dependency.

> **Do not ship it to end users.** Credentials are masked, but everything else
> is shown and exported as it was, **personal data included**, and a tester can
> switch the masks off. Use test accounts.

## Keep it out of release builds

The kit does nothing by itself: no hook, adapter, timer or widget exists until
your code creates a `DevLog` and wires it. It has **no `kReleaseMode` guard**
(tester builds are usually release builds), so keeping it out is the app's job.
Give the log its own entry point and import the kit only there:

```dart
// lib/main_tester.dart  (the only file that imports the kit)
import 'package:dev_log_kit/dev_log_kit.dart';

import 'main.dart' show bootstrap;

Future<void> main() async {
  final log = DevLog.create(apiHost: 'api.example.com');
  log.installErrorHooks(); // chains; previous handlers still run
  final navigator = GlobalKey<NavigatorState>();
  final controller = DevLogController(
    log: log,
    sessionInfo: () => const LogSessionInfo(
      appName: 'Example',
      version: '1.0.0',
      build: '1',
      platform: 'Android',
      apiBaseUrl: 'https://api.example.com',
    ),
  );
  bootstrap(
    wrapAdapter: log.record, // dio.httpClientAdapter = wrapAdapter(...)
    navigatorKey: navigator,
    builder: (context, child) => DevLogHost(
      navigator: navigator,
      controller: controller,
      child: child!,
    ),
  );
}
```

`bootstrap` is yours; its parameters are your app's own types, so `main.dart`
needs no import of the kit. Build testers with `-t lib/main_tester.dart` and
the store with the default `lib/main.dart`. Code that `main.dart` never imports
is not compiled into the store build. Add a CI check that no other file imports
`package:dev_log_kit`.

The package (and `share_plus`, its plugin) stays a dependency of the app, so
the native `share_plus` plugin is linked into both builds.

## Recording

```dart
dio.httpClientAdapter = log.record(dio.httpClientAdapter); // at the bottom
log.outcome(
  const DevCallOutcome.failed(type: 'ApiFailure', code: 'TIMEOUT'),
  request: response.requestOptions,
);
log.event(DevEventKind.info, 'cache cleared');
// Per request: options.extra[DevLogExtra.operation] = 'getProfile';
// A replay after a token refresh: options.extra[DevLogExtra.replayOf] = true;
```

A runnable app is in [`example/`](example/lib/main.dart).

## UI

`DevLogHost` puts a draggable bug button above every screen, with a count of
unseen problems. It opens the list (search, filters, export, copy all, clear),
a call page (headers and bodies per side, search, copy, cURL), an event page
and settings. `DevLogHost(strings:)` takes your own `DevLogStrings`; otherwise
Arabic for `ar`, English for anything else. The exported file is always
English. `DevLogHost(theme:)` or a `DevLogTheme` theme extension sets spacing,
sizes and motion; colours come from the ambient `ColorScheme`.

Settings survive the app only if you pass a lasting
`DevLogController(persistence:)`. "Show secrets" is never saved.

## What is masked

Credentials, recognised **by name**: `Authorization` and cookie headers,
tokens, passwords, PINs, secrets, API keys, one-time / verification / recovery
codes, signed-link query values, and JWTs (only `iss`, `typ`, `iat`, `exp` are
shown). This covers headers, query strings, URL-encoded and multipart forms,
nested JSON, error messages and the export header. A mask carries a
fingerprint salted per app session.

`Redactor(maskedKeys:)` names fields your API **already** masks; they are shown
as they are. It does not add masking.

The raw values stay in memory so that the reveal switch can show them.

### What it cannot catch

Name-based masking is not a guarantee. Read a file before forwarding it.

- A secret under a name that does not say so (`{"value": "..."}`,
  `{"name": "password", "value": "..."}`, XML elements).
- A secret in prose (`your password is hunter2`), or the rest of an unquoted
  value with spaces (`password: two words`).
- A token in a route or event message path that is short or all letters.
- Card numbers, national ids and other personal data are **not** masked.

## Export and limits

`controller.export()` writes a UTF-8 file (newest entries, capped at 8 MB) in a
temporary folder, opens the share sheet and deletes the folder. The system may
keep its own copy in the share cache.

At most 500 calls/events plus 100 errors, about 12 M characters in all; bodies
are parsed up to 1 MB and kept up to 128 K characters.

Export uses `dart:io`; the web is not supported.

## Tests

`flutter test`
