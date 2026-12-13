# flutter_kits

A monorepo of shared Flutter packages ("kits") — one folder per package.
Consume kits as **git dependencies pinned to a ref**:

```yaml
dependencies:
  widget_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: widget_kit
      ref: v3.0.0   # tag or commit SHA — bump deliberately, per app
```

`v3.0.0` does not contain `calendar_kit`, `picker_sheet_kit`,
`connectivity_kit`, `dev_log_kit`, `chart_kit`, `chip_kit`, `photo_kit`,
`google_maps_kit` or `offline_sync_kit`, nor the changes under *Unreleased* in
the [CHANGELOG](CHANGELOG.md). Until the next release is tagged, pin a commit SHA to
use them.

While actively developing a kit alongside an app, override locally (keep the
committed pubspec pointing at git):

```yaml
# pubspec_overrides.yaml (git-ignored)
dependency_overrides:
  widget_kit:
    path: ../flutter_kits/widget_kit
```

## Packages

| Kit | What it is |
|---|---|
| `api_kit` | Dio-based API client: auth interceptor with concurrency-safe token refresh, error→failure mapping, force-update handling, response readers |
| `widget_kit` | UI toolkit: buttons, inputs, dialogs/toasts (UIHelper), dropdowns, slot/time picker, shimmer, animated SVG, and more |
| `notify_kit` | Lightweight FCM + local notifications facade with offline scheduling and campaign open-tracking hooks |
| `storage_kit` | Pluggable key-value storage facade (SharedPreferences/Hive adapters) with usage inspector |
| `local_db_kit` | Drift/SQLite local database with optional SQLCipher encryption and sync bookkeeping |
| `otp_kit` | OTP input field (single-hidden-field architecture), themes, resend cooldown, RTL support |
| `logging_kit` | Tiny static logger (`AppLogger`) — levels, custom handler, configurable tag |
| `localization_kit` | Locale switching providers + persistence |
| `navigation_kit` | Navigation helpers |
| `deep_link_kit` | Deep-link parsing/dispatch |
| `map_kit` | Map widgets + OSRM/Nominatim helpers (bring your own server) |
| `carousel_kit` | Standalone image/content carousel |
| `firebase_kit` | Firebase auth/data-source wrappers |
| `showcase_kit` | Coach-marks / product tour: spotlight cut-out over any widget, pulsing ring, Skip/Prev/Next bubble, optional auto-play — driven by one hook |
| `confirm_kit` | Confirmation dialogs/sheets: intents (destructive/success/warning/info), 1..N actions with async loading, custom content, `ConfirmKitTheme` |
| `connectivity_kit` | Correct online/offline signal: radio (connectivity_plus) + probes of your own server first, request-outcome feed, lifecycle-aware, `ensureReachable`, optional banner widgets |
| `calendar_kit` | Month calendar with single-date and range selection, tappable date fields, locale-aware weekday and month names |
| `picker_sheet_kit` | "Pick one item from a list" bottom sheets: draggable scaffold, search header, option rows, server typeahead |
| `toast_kit` | Queued, deduplicated, themeable toasts with an occlusion-safe auto-dismiss timer |
| `adaptive_kit` | Phone / tablet / desktop layout: breakpoints, adaptive builder and layout widgets |
| `dev_log_kit` | Tester log for internal builds: HTTP calls, errors and events, with credentials masked |
| `chart_kit` | CustomPainter charts (line, bar, range, pie/donut, radar, scatter/bubble, candlestick) with axes, touch, tooltips, zoom and pan |
| `chip_kit` | One accessible chip and a single-choice group built on it, coloured by the ambient theme |
| `photo_kit` | Photo picker field: capped thumbnail grid, camera/gallery sheet, full-screen preview, undo bar |
| `google_maps_kit` | Centre-pin location picker and static map preview over `google_maps_flutter` |
| `offline_sync_kit` | Pure-Dart read-path client for an offline-sync wire contract, with Drift and Dio implementations |
| `flutter_kits_cli` | `fkit`: list and add kits, generate theme, snippet and component files |
| `selection_kit`, `dropdown_menu_kit`, `context_menu_kit`, `system_ui_kit`, `animation_kit`, `commerce_kit`, `force_update_gate` | Smaller focused kits |

## Rules

1. Never edit a kit inside an app repo. Edit here, commit, tag.
2. Apps pin a `ref:` and upgrade with `flutter pub upgrade <kit>` when ready.
3. New kit = new folder here from day one.

## Licence

[MIT](LICENSE). The licence does **not** cover the third-party material listed in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md); part of it has no
established licence.

## Quality bar

Every kit passes `dart analyze` clean; kits with test suites keep them green
(`otp_kit`, `widget_kit`, and others). Formatting is `dart format` standard.
