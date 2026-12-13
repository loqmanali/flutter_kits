## 2.0.1

### Fixed

- A 401 with no stored token no longer fires `onLogout`.
- A late 401 for a request sent with an earlier token (or an explicit `Authorization`) is passed to the caller; it no longer refreshes or signs out the current session.
- A throwing `onLogout` or `clearAuthData` no longer leaves requests hanging.
- Requests queued behind a failed refresh are rejected with their own `requestOptions`.

## 3.0.0

**BREAKING.** `ApiConfig` is removed. It was one app's endpoint table and base
URL, not part of the kit: keep your own endpoint constants in your app and pass
the base URL to `ApiKitRuntime.use(baseUrl: …)`.

## 2.0.0

**BREAKING.** Flutter 3.50 / Dart 3.14 migration (monorepo release 2.1.0).

- Migrated from the deprecated `package:flutter/material.dart` / `cupertino.dart` to `package:material_ui` / `package:cupertino_ui`. Requires Flutter >= 3.47 / Dart >= 3.13; extensions and themes are now material_ui `ThemeData` types.
- Dependencies: `equatable ^3.0.0`.

## 1.0.1

### Added

* `ApiKitRuntime.resetForTesting()` — restores every static field to its
  declared default (`@visibleForTesting`). `use()` only ever overwrites
  non-null fields and there was previously no way to clean up between
  tests, so any test touching the runtime contaminated every later test in
  the same process. Does not change `use()`'s merge semantics.
* First `test/` suite for the package (previously had none) covering
  `ApiKitRuntime.use()` + `resetForTesting()`.

## 1.0.0

* Initial release as a standalone, project-agnostic package extracted from
  `lib/core/apis`.
* Four pluggable adapters (`AuthTokenStorageAdapter`,
  `TokenRefreshCallback`, `LogoutCallback`, `LanguageCodeProvider`) keep the
  kit free of any specific storage backend, auth-state manager, or DI
  framework.
* `ApiKitRuntime` centralises base URL, timeout, headers, skip-lists and
  callbacks — configure once at startup.
* `ApiTokenType.odooToken` is generalised to `ApiTokenType.staticToken`;
  the Odoo-specific `OdooTokenInterceptor` is replaced by a generic
  `StaticTokenInterceptor` driven by `ApiKitRuntime.staticBearerToken`.
* `ApiClient.post`'s `odooToken:` parameter is renamed `bearerTokenOverride:`.
* `ApiHelper` no longer depends on Riverpod — pass an `ApiClientResolver`
  function instead.
* `ApiConfig` (app-specific endpoint constants) deliberately
  **stays in the host app** — every project has its own endpoints.
