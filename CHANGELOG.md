## [Unreleased]

### BREAKING

- **animation_kit** (`1.0.0` → `2.0.0`): the `burger_specific` widgets have neutral names (`StackDropAnimation`, `DropInAnimation`, `RideAcrossAnimation`, `ConfettiAnimation`); see its CHANGELOG.
- **api_kit** (`2.0.0` → `3.0.0`): `ApiConfig` is removed; keep endpoint constants in your app.
- **quran_madina_kit** has left this monorepo and now lives in its own project, with its history. It is not under this repository's MIT licence. To migrate, depend on that project instead of `path: quran_madina_kit`; a git dependency pinned to `v3.0.0` or an earlier commit keeps resolving the old copy (without the later page-curl reader).
- **widget_kit** (`2.0.0` → `3.0.0`): the picker sheet (`PickerSheet*`, `TypeaheadPickerSheet`, `TypeaheadOptionTile`) moved to **picker_sheet_kit**. Add that kit and import `package:picker_sheet_kit/picker_sheet_kit.dart`.

### Added and changed

- **dev_log_kit** 0.1.0 (new): tester log for internal builds that records HTTP calls, errors and events and masks credentials; see its README.

- **chart_kit** 1.0.0 (new): CustomPainter charts with touch, tooltips, zoom and pan; see its README.
- **chip_kit** 1.0.0 (new): accessible chip and single-choice group; see its README.
- **photo_kit** 1.0.0 (new): photo picker field with preview and undo; see its README.
- **google_maps_kit** 0.1.0 (new): centre-pin location picker and static map preview; see its README.
- **offline_sync_kit** 0.5.0-dev (new): pure-Dart read-path client for an offline-sync wire contract; see its README.
- **connectivity_kit** 1.0.0 (new): online/offline signal that probes the app's own server first; see its README.
- **calendar_kit** 1.0.0 (new): month calendar, range selection and date fields; see its README.
- **picker_sheet_kit** 1.0.0 (new): bottom-sheet item pickers, extracted from widget_kit and extended; see its README.
- **flutter_kits_cli**: `fkit create` writes project-owned wrappers (`primary-button`, `form-field`); the guide's AppButton, text field and toast previews are interactive.
- **widget_kit**: `AppInputFormatters.email` / `numbersOnly` drop stray characters instead of rejecting the whole edit (email also accepts `+`); `AppTextFormField` leaves tap-outside to Flutter so the paste toolbar works.

### Fixed

- **api_kit**: a stale or anonymous 401 no longer logs the user out; queued requests never hang.
- **otp_kit** (`4.0.1`): resend cooldown after restart, disposed controller, Arabic-Indic digits.
- **adaptive_kit** (`1.0.1`): 600dp is a tablet in every check.
- **local_db_kit** (`2.1.0`): an undecryptable database is set aside instead of deleted.
- **logging_kit** (`0.1.1`): camelCase secrets and string bodies of any length are redacted.
- **notify_kit** (`1.0.1`): the launch tap is routed; a local init failure no longer blocks FCM.
- **force_update_gate** (`1.0.1`): an unreachable store is reported instead of doing nothing.
- **toast_kit** (`1.0.1`): the size transition no longer clips the card shadow.
- **context_menu_kit** (`2.0.1`): taps under the menu are blocked; keyboard, RTL and screen bounds are respected.
- **widget_kit** (`3.0.1`): DST date math, disabled text button, snack bar action, closed accordion focus.
- **picker_sheet_kit**: no longer has a path dependency on widget_kit.

### Repository

- MIT [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- Unused source files, client app names and example brand colours removed.

## [3.0.0] — 2026-11-24

Flutter 3.50.1 / Dart 3.14 migration of every kit. Every kit that changed gets
a MAJOR bump (pre-1.0 kits go to 1.0.0).

### BREAKING

- **material_ui / cupertino_ui.** All kits moved from the deprecated
  `package:flutter/material.dart` and `cupertino.dart` to `package:material_ui`
  and `package:cupertino_ui`. Their `ThemeExtension`s and themes are now
  material_ui types: a legacy `flutter/material` `ThemeData` cannot carry them,
  and widgets built on legacy-only packages need `MaterialUiCompatibilityBridge`.
- **Flutter >= 3.47 / Dart >= 3.13** for every kit that uses material_ui;
  `notify_kit` needs Dart >= 3.12. Android apps need Gradle >= 9.3.1 and
  AGP >= 9.1.1 (Flutter 3.50), `compileSdk` 37 and `desugar_jdk_libs` >= 2.1.4
  (flutter_local_notifications 23).
- **widget_kit**: the embedded carousel is gone (use `carousel_kit`); the API
  follows the 3733432 rename refactor (`AppStarRating`, `AppDropdown*`,
  `AppFabVariant`, `AppButtonVariant`, `AppButtonSize`; `AppButtonThemeExtension.fromScheme`
  replaces `.defaults`); `RefreshTrigger` gains load-more, controller and display
  modes (`TriggerStage.failed`).
- **widget_kit** depends on the prerelease `flutter_inappwebview ^6.2.0-beta.3`
  because AGP 9 rejects the stable 1.1.3 Android plugin; it moves to stable
  `^6.2.0` once that ships.
- **localization_kit** no longer depends on `flutter_localizations` directly.
- **firebase_kit** uses `FirebaseAI.agentPlatform()` (firebase_ai 5).
- **flutter_kits_cli**: generated templates import material_ui.

### Changed

- `notify_kit`: firebase_core 5, firebase_messaging 17, flutter_local_notifications 23,
  timezone 0.11. Public API unchanged; `getToken()`/`onTokenRefresh` keep emitting
  the FCM token through firebase_messaging's deprecated members.
- `widget_kit`: cached_network_image 4, flutter_hooks 0.21.4, toastification 3.2, xml 7.
- Every other kit's dependencies were raised to the latest that resolves.

### Notes for apps

- Rename widget_kit identifiers as above, move `ThemeData` to material_ui, and
  use `Localization.localizationDelegates` / material_ui's
  `GlobalMaterialLocalizations.delegates`.
- Android: Gradle 9.5.0, AGP 9.3.1, built-in Kotlin (drop `kotlin-android`),
  `enableJetifier=false`, larger Gradle heap.
- `requests_inspector` still pins `sensors_plus` ^6, which applies KGP: Flutter
  prints a warning until that moves.

Versions:

- **adaptive_kit** (`0.1.0` → `1.0.0`)
- **animation_kit** (`0.1.1` → `1.0.0`)
- **api_kit** (`1.0.1` → `2.0.0`)
- **carousel_kit** (`1.1.4` → `2.0.0`)
- **commerce_kit** (`1.0.0` → `2.0.0`)
- **confirm_kit** (`1.0.0` → `2.0.0`)
- **context_menu_kit** (`1.0.0` → `2.0.0`)
- **deep_link_kit** (`1.0.0` → `2.0.0`)
- **dropdown_menu_kit** (`1.0.0` → `2.0.0`)
- **firebase_kit** (`1.0.0` → `2.0.0`)
- **flutter_kits_cli** (`0.1.0` → `1.0.0`)
- **force_update_gate** (`0.2.1` → `1.0.0`)
- **local_db_kit** (`1.2.1` → `2.0.0`)
- **localization_kit** (`1.0.0` → `2.0.0`)
- **map_kit** (`1.0.0` → `2.0.0`)
- **navigation_kit** (`1.1.0` → `2.0.0`)
- **notify_kit** (`0.1.4` → `1.0.0`)
- **otp_kit** (`3.2.0` → `4.0.0`)
- **quran_madina_kit** (`0.1.0` → `1.0.0`)
- **selection_kit** (`1.0.0` → `2.0.0`)
- **showcase_kit** (`1.0.0` → `2.0.0`)
- **storage_kit** (`1.0.1` → `2.0.0`)
- **system_ui_kit** (`1.0.0` → `2.0.0`)
- **toast_kit** (`0.1.0` → `1.0.0`)
- **widget_kit** (`1.2.0` → `2.0.0`)

## confirm_kit 1.0.0

New kit, generalized from an app's confirmation dialog (a hard-coded
SVG + two buttons + a `isDestructive` bool) into something reusable.

- `ConfirmDialog<T>`: intent-driven accent/icon/label, 1..N `ConfirmAction<T>`s
  in four button styles, optional `content` widget, centered or start-aligned.
- Async actions render an in-button spinner, disable the siblings, and block
  barrier/drag/back until the work settles — the original dialog could be
  dismissed mid-request.
- Three surfaces from one widget: dialog, bottom sheet (keyboard-aware), or
  bare content embedded in a page. `.show()` returns the typed result,
  `.ask()` the yes/no bool.
- `ConfirmKitTheme` (`ThemeExtension`) + `ConfirmStrings` replace the hard-coded
  colors, radii and English labels; unset colors resolve from `ColorScheme`, so
  dark mode works without configuration.
- Long content scrolls instead of overflowing on short screens.

## quran_madina_kit 0.1.0

- New kit: renders Quran pages visually identical to the printed Madina Mushaf without images,
  driven byte-for-byte by the `quran-madina-html` JSON databases.
- Full behavioural parity with the web runtime: `page` / `sura`+`aya` / `words` render modes,
  `highlight`/`error` word marking in every mode, `headless`, `quotes`, `inline`, `notitle`,
  copy-to-clipboard, quran.com translate links, the per-aya popup, the decorative sura frame, and
  arbitrary font sizes 6–100 via anchor interpolation.
- Bundles all five fonts at both anchor sizes (Hafs, Uthman, Amiri Quran, Amiri Quran Colored,
  me_quran) — ~19 MB of JSON, fully offline. Amiri Quran Colored's COLRv0 tajweed colouring is
  verified to render, not assumed.
- Links never leave the app: the translate action opens quran.com on a full-screen page inside the
  app (`webview_flutter`), and `MadinaConfig.onTranslate` hands it to the host app's own browser or
  router instead.
- Sharded lazy DB loading (manifest + 30 juz' shards) with request coalescing, content-hash cache
  invalidation and a monolithic fallback. Asset and network sources are swappable.
- Justification verified per font across all ~8800 justified lines of the Mushaf. `stored` mode
  replays the DB's Chrome-measured factors and keeps half of all lines within 1%, but its tail is
  font-dependent (Hafs p95 0.77%, Uthman p95 3.09% / max 8.62%). `MadinaStretchMode.measured` is
  therefore the default: it fills every justified line exactly (0.0000% max drift, all five fonts),
  memoised so only the first layout of a line costs anything.

# Changelog

All notable changes to the `flutter_kits` monorepo are documented in this file.
Individual packages may keep their own `CHANGELOG.md` for package-specific
release notes.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## showcase_kit 1.0.0

New kit, ported from a coach-marks widget that had been sitting unused in two
app repos as a near-duplicate copy.

- `useShowcaseTour(steps)` returns a `ShowcaseController` (`start` / `stop` /
  `isRunning`); the tour is owned by the calling widget and disposed with it.
- `ShowcaseTarget` attaches the step's `GlobalKey` and nothing else, so it can
  wrap any widget without touching layout.
- Fixed while porting: the `OverlayEntry` and auto-play timer leaked when the
  host widget was unmounted mid-tour; `Prev` on the first step silently ended
  the tour; the bubble was pushed off the top edge for a target low on screen;
  taps fell through the backdrop to the app behind it; a target key that never
  mounted spun a post-frame loop forever.
- Button copy comes from `TourLabels` (the original hard-coded English), and
  the bubble follows the ambient `ColorScheme` instead of the default canvas
  colour and `Colors.grey`.
- 7 widget tests cover navigation, skip, auto-play, the modal backdrop and
  disposal on unmount.

## [2.0.2] — 2026-10-21

### Changed

- **force_update_gate** (`0.2.0` → `0.2.1`): accepts `package_info_plus` 10.x
  alongside 9.x (`>=9.0.0 <11.0.0`).

  `share_plus` 13.1.0+ and `package_info_plus` 10.x both need `win32` ^6, so
  apps upgrading `share_plus` (needed for the iOS 26 share sheet fix) could not
  resolve while this kit pinned `^9.0.0`. The kit only calls
  `PackageInfo.fromPlatform()`, which is unchanged in 10.x.

## [2.0.1] — 2026-09-28

### Changed

- **notify_kit** (`0.1.3` → `0.1.4`): accepts `firebase_messaging` 16.x and
  `firebase_core` 4.x alongside 15.x / 3.x (`>=15.1.6 <17.0.0`,
  `>=3.12.1 <5.0.0`).

  Apps that adopt the UIScene lifecycle — mandatory when building with the
  iOS 27 SDK — need `firebase_messaging` **16.7.0** or later. Under UIScene,
  Flutter registers plugins only after `application:didFinishLaunching…`
  returns, so 15.x misses the `UIApplicationDidFinishLaunchingNotification`
  it listens for: `getInitialMessage()` never answers and the APNs delegate
  proxying is never installed, so pushes stop arriving. 16.7.0 fixes that
  ("register for APNs when UIScene plugins miss launch callbacks").

  The range is widened rather than moved so apps still on 15.x / 3.x (and
  `firebase_kit`, which is on `firebase_core ^3`) resolve unchanged. An app
  opts in by requiring `firebase_messaging: ^16.7.0` itself.

  Verified at both ends of the range: `flutter analyze` clean and 51 tests
  pass against `firebase_messaging` 16.7.0 + `firebase_core` 4.15.0 and
  against 15.1.6 + 3.12.1. `tool/bin/check_constraints.dart`: no disjoint
  ranges.

## [2.0.0] — 2026-08-08

No kit's public API changed in this release. The major bump marks the arrival of
the tooling and documentation layer, which changes how the kits are meant to be
consumed.

### Added

- **`flutter_kits_cli`** — a new package providing the `fkit` command:
  - `fkit ls` / `add` / `remove` — manage kit dependencies in a project's
    `pubspec.yaml`, pinned to the correct monorepo tag. Edits are made through a
    YAML editor, so comments and formatting survive.
  - `fkit theme --primary <hex>` — generates `lib/theme/kits_theme.dart` with
    both `WidgetKitTheme` and `AppButtonThemeExtension`.
  - `fkit style create <widget>` — generates one widget's styling boilerplate
    with every value spelled out. Ships `app-button`, `input`, `surface`,
    `feedback`.
  - `fkit snippet create <name>` — copies ready-made files into a project.
    Ships `app-shell`, `async-button`, `confirm-dialog`, `otp-screen`.
  - `fkit doctor` — reports the setup mistakes that produce misleading errors:
    a `ref:` pinned to a package version rather than a release tag, a missing
    `ref:`, a kit declared as a pub.dev constraint, a committed local `path:`
    dependency, and `widget_kit` used without an `AppButtonThemeExtension`.
  - Snippet and style templates are kept as real Dart under
    `docs/lib/{snippets,styles}/` and compiled against the kits on every
    analysis run, then baked into the CLI by `tool/sync_templates.dart`. The
    kit catalogue and release tag come from `tool/sync_catalog.dart`.
- **`flutter_kits_cli/guide`** — a static HTML/CSS/JS guide covering the CLI and
  the widgets, with a live preview and copyable code per example. Opens by
  double-clicking `index.html`; no build step or server.
- **`docs`** — the Flutter Web catalog gained deep-linkable URLs, Dart syntax
  highlighting, a working search palette, and a `widget_kit` section.

### Fixed

- The documented install snippets pinned `ref:` to package versions
  (`v3.2.0`, `v1.2.0`). No such tags exist, so copying them produced a git
  resolution failure. They now pin to the monorepo release tag.

### Documentation

Three long-standing behaviours are now written down, all verified against the
source rather than inferred:

- `AppButton` reads `AppButtonThemeExtension` only. `WidgetKitTheme`'s
  `primaryButtonColor` / `buttonBorderRadius` have no effect on it, and its
  corner radius is a fixed `8.0`. Its built-in colours are a hardcoded
  palette rather than the `ColorScheme`, so an app that registers no extension
  does not get its own colours.
- `UIHelper.showToast` — and `showSnackBar`, which forwards to it — swallows
  its failure, so with no `ToastificationWrapper` mounted nothing appears and
  nothing is logged. `showSnackBar`'s snackbar-only arguments (`action`,
  `elevation`, `margin`, `padding`, `behavior`) are accepted but unused.
- `SheetHeader` hardcodes `Colors.black` for its title and close icon, so it is
  invisible on a dark sheet.

## [1.1.14] — 2026-08-07

### Added

- **widget_kit** (`1.1.0` → `1.2.0`): `RefreshTrigger` grows a load-more side
  and programmatic control. `onLoadMore` / `enableLoadMore` add a footer that
  fires when the user pulls past the end of the list, and
  `RefreshTriggerController` fires either side by hand
  (`requestRefresh` / `requestLoadMore`), ends one early
  (`finishRefresh` / `finishLoadMore(noMoreData: true)`) and reports stage
  changes to listeners. New `TriggerStage.failed` is entered when a callback
  throws. `RefreshTriggerDisplayMode.inset` gives the indicator real layout
  space instead of overlaying the content, and `refreshOnStart`, `physics` and
  `enableSafeArea` cover the common wiring. Ships five ready-made indicators —
  `ClassicHeader`, `MaterialHeader`, `BezierHeader`, `WaterDropHeader`,
  `ClassicFooter` — alongside the existing `AppPillRefreshIndicator`.

  Additive: `indicatorBuilder` still works as an alias for `headerBuilder`,
  `RefreshTriggerStage` keeps its four positional arguments, and every new
  default (`overlay` display, no safe area, no physics override) preserves the
  previous rendering.

### Fixed

- **widget_kit**: `RefreshTrigger` could hang on the `refreshing` stage forever
  when `onRefresh` was a non-`async` function that threw — the exception
  escaped before the completion handler was attached. Callbacks now run through
  `Future.sync`.
- **widget_kit**: a `maxExtent` equal to (or below) `minExtent` produced `NaN`
  pull geometry, which propagated into `SizedBox` heights and `Offset`s and
  broke layout. The resistance curve and the normalised extent are now guarded.
- **widget_kit**: a programmatic `jumpTo`/`animateTo` that landed on either
  edge of the list, or a fling settling there, would start a pull and trigger a
  refresh or load. A pull now only starts while the user's finger is down.
- **widget_kit**: screen readers announced "Pull to refresh" from anywhere in
  the list — the indicator sits in the tree at all times, translated off-screen
  rather than removed. It is excluded from the semantics tree at rest and
  announced as a live region while running.

### Changed

- **widget_kit**: `AppPillRefreshIndicator` uses the `labelMedium` type role
  instead of a hardcoded `fontSize: 12` so its label scales with the system
  text size, and the `onSurfaceVariant` colour token instead of `onSurface` at
  60% opacity so it clears the contrast floor in both schemes. Same token for
  `ClassicFooter`'s "No more data" copy. Both are small visible changes.
- **widget_kit**: indicator slide-back, the tick-drawing animation and the
  stage cross-fade respect `MediaQuery.disableAnimations`. Tracking the finger
  is direct manipulation and still follows the drag.
- **widget_kit**: `refresh_trigger.dart` is split into
  `refresh_trigger/src/{models,theme,controller,physics,painters,widgets}`
  following the `slot_time_picker` layout, with one file per indicator. The
  import path is unchanged — the old path is now the barrel. Placement,
  resistance and animation moved into a `RefreshTriggerLayout` presentation
  widget, and `RefreshTriggerController` reads through to the widget state
  instead of mirroring its own copy of the stage.

## [1.1.13] — 2026-07-24

### Added

- **widget_kit** (`1.0.2` → `1.1.0`): consumer-driven extensibility. A new
  `WidgetKitScope` (`InheritedWidget`) carries app-level `WidgetKitBehavior`
  (bottom-sheet / dialog defaults), `WidgetKitBuilders` (whole-widget
  injection for the loading / empty / error states — the "interface"), and
  `WidgetKitStrings`. The feedback trio and `UIHelper` sheet/dialog now
  resolve `constructor arg` → `app config` → `built-in default`; `DialogPicker`
  and `ShimmerShape` read their `WidgetKitTheme` fields. Every hook is additive
  and nullable — with nothing configured, rendering is unchanged. Consumer
  guide in `widget_kit/EXTENDING.md`.

- **navigation_kit** (`1.0.0` → `1.1.0`): `NavigationKitBar` gains an optional
  `shadowColor` to match a branded background; unset keeps the prior
  translucent-black drop shadow.

## [1.1.10] — 2026-07-22

### Fixed

- **notify_kit** (`0.1.2` → `0.1.3`): `init()` could never complete, leaving
  any app that awaited it before `runApp` frozen on its splash screen with
  `notify_kit: init: checking initial message…` as the last log line.

  `FirebaseMessaging.getInitialMessage()` was awaited unbounded. On iOS it
  does not answer when no APNS token arrives — the normal case on a Simulator
  — so init stalled forever. It is now bounded by
  `FcmService.initialMessageTimeout` (5s) and a timeout is treated as "no
  initial message": routing a cold-start tap is a nice-to-have, stalling
  startup is not.

  `initialMessageOrNull()` and a `fetchInitialMessage` seam are exposed
  `@visibleForTesting` so the regression is covered against the real
  `FcmService` rather than a re-implementation of it. Confirmed the guard
  bites: removing the `.timeout(...)` makes the new test fail.

  Callers should still not await `init()` on the startup path — nothing it
  does is required to render a screen.

## [1.1.9] — 2026-07-22

Widens over-tight constraints so kits drop into more projects, and adds a
check that stops incompatible ranges from being merged in the first place.

### Added

- **tool/**: `dart run tool/bin/check_constraints.dart` fails when two kits
  declare version ranges for the same dependency that cannot both be
  satisfied. Independent pubspecs make such a pair invisible in either file on
  its own — it only surfaces as an unresolvable app, usually downstream. Only
  `dependencies` are treated as errors; `dev_dependencies` are not installed by
  consumers, so mismatches there are reported as harmless drift.

### Changed

- **notify_kit** (`0.1.1` → `0.1.2`): `timezone` `^0.9.2` →
  `>=0.9.2 <0.12.0`. With a `0.x` version the caret stops at `<0.10.0`, so the
  old range pinned every consuming app to `timezone` 0.9.x while 0.11 was
  current. Verified: analyze clean and 49 tests pass on both 0.9.2 and 0.11.1.
- **local_db_kit** (`1.2.0` → `1.2.1`): `flutter_secure_storage` `^10.0.0` →
  `>=9.0.0 <11.0.0`. The kit only uses `read`/`write`/`delete`, which are
  unchanged across 9.x and 10.x; requiring 10+ locked out any app still on 9.
  Verified: analyze clean and 83 tests pass on both 9.2.4 and 10.3.1.
- **animation_kit** (`0.1.0` → `0.1.1`): `flutter_lints` `^4.0.0` → `^6.0.0`,
  aligning with the rest of the repo, plus the `overridden_fields` and
  `use_super_parameters` fixes it surfaced in `CustomPageTransition` — the
  duration fields shadowed `PageRouteBuilder`'s own and were redundant.
- **force_update_gate**: `flutter_lints` `^4.0.0` → `^6.0.0`. Dev-only; no
  version bump because consumers are unaffected.

### Known issues

- **commerce_kit** is excluded from the constraint check (see `_excluded` in
  the script, which prints the reason on every run). It declares
  `flutter_riverpod ^2.4.9` against the repo's 3.x, and its sources sit outside
  `lib/` so it cannot be consumed as a package at all. Fixing it is a real
  migration, not a constraint bump.

## [1.1.8] — 2026-07-22

### Fixed

- **widget_kit**: Widened `flutter_hooks` from `^0.20.5` to `^0.21.0`
  (`1.0.1` → `1.0.2`). The old constraint excluded `0.21.x`, which made
  widget_kit unresolvable alongside any package depending on
  `hooks_riverpod ^3.3.2` — including this repo's own `otp_kit`, and
  inconsistent with `dropdown_menu_kit`, which was already on `^0.21.0`.
  widget_kit only uses core hooks (`HookWidget`, `useState`, `useEffect`,
  `useMemoized`, `useRef`, `useAnimationController`), all unchanged in 0.21;
  its 202 tests pass against the new constraint.

### Known issues

- **commerce_kit** still declares `flutter_riverpod ^2.4.9` while the rest of
  the repo is on 3.x. Its sources also sit outside `lib/`, so it is not
  consumable as a package — left untouched here; migrating it is its own task.

## [1.1.7] — 2026-07-22

### Changed

- **widget_kit**: Removed the embedded carousel implementation, its public
  exports, gallery demo, tests, and Riverpod dependencies. Use the standalone
  `carousel_kit` package for carousel functionality.

## [1.1.6] — 2026-07-19

Upstreams a set of `widget_kit` fixes and features that had been made
downstream in a consuming app and were never folded back in.

### Fixed

- **widget_kit**: `ShimmerShape` hardcoded `Colors.white` as its background,
  so every skeleton rendered as a bright white block in dark mode.
  `backgroundColor` is now nullable and falls back to
  `Theme.of(context).colorScheme.surfaceContainerHighest`. Callers that pass
  an explicit colour are unaffected.
- **widget_kit**: `ShimmerLayouts.card` applied its `height` as a fixed
  `Container` height, so content taller than that value overflowed the inner
  `Column`. `height` is now a floor (`BoxConstraints(minHeight:)`) with
  `MainAxisSize.min`, letting the card grow instead of clip.

- **widget_kit**: `Accordion` clipped its children at the panel corners
  because the rounded `Container` had no `clipBehavior`, and the content
  `SizeTransition` used `Alignment.topCenter`, which does not flip under
  RTL. Panels now use `Clip.antiAlias` and `AlignmentDirectional(0, -1)`.
- **widget_kit**: `Accordion` headers were bare `GestureDetector`s, so taps
  produced no ink response. They are now `Material` + `InkWell`.

### Added

- **widget_kit**: `ShimmerLayouts.cardList({count, cardHeight, padding})` —
  a non-scrolling column of card skeletons, as a drop-in replacement for a
  centered `CircularProgressIndicator` on list screens during first load.
- **widget_kit**: `Accordion` gained per-instance and per-item styling
  overrides — `headerBackgroundColor`, `contentBackgroundColor`,
  `headerForegroundColor`, `headerPadding`, `contentPadding`, `panelMargin`,
  and `trailingIcon`, with `AccordionItemData.headerBackgroundColor`,
  `headerForegroundColor`, and `trailing` taking precedence per item.
  Foreground colour is applied via `IconTheme`/`DefaultTextStyle` so
  consumers don't thread it through every descendant. All defaults match the
  previously hardcoded values, so existing call sites are unaffected.
- **widget_kit**: `RefreshTriggerTheme` gained `pullText`, `releaseText`,
  `refreshingText`, and `completedText`. `AppPillRefreshIndicator` hardcoded
  Arabic copy, which a project-agnostic package should not do; the strings
  are now overridable per app and the Arabic values remain as fallbacks.

### Changed

- **widget_kit**: `AppButton.enableHapticFeedback` now defaults to `true`
  (was `false`). Tactile confirmation on tap is the expected default; pass
  `enableHapticFeedback: false` to opt out.

## [1.1.5] — 2026-07-19

### Fixed

- **notify_kit**: `init()` latched its `_initialized` flag before awaiting
  the fallible local/FCM init calls, so a failure on first init silently
  wedged every retry (including the one `registerDevice()` tells callers to
  make after login) into a permanent no-op. The flag now only latches on
  genuine success; a concurrent second `init()` call while one is in flight
  now awaits the same attempt instead of double-running it.
- **storage_kit**: `saveAuthTokens`/`saveAccessToken` updated the in-memory
  access-token cache before the write was attempted and never rolled it
  back on failure, so `getAccessTokenSync()` could report a token that was
  never actually persisted (silent sign-out after restart). The cache now
  follows the write's actual result and rolls back to the previous,
  still-persisted value on failure.
- **api_kit**: Added `ApiKitRuntime.resetForTesting()` so tests can restore
  the process-wide runtime config to its defaults between runs; previously
  there was no way to reset it and `use()`'s "only overwrite non-null
  fields" semantics meant state leaked across tests. Added the package's
  first `test/` suite.

## [1.1.2] — 2026-07-11

### Added

- **widget_kit**: New `picker_sheet` module — a generic, reusable
  "pick one item from a list" bottom-sheet toolkit. Ships composable
  building blocks (`PickerSheetScaffold`, `PickerSheetSearchField`,
  `PickerSheetTitleBar`, `PickerSheetSectionLabel`, `PickerSheetList`,
  `PickerSheetOptionTile`) plus a ready-made `TypeaheadPickerSheet<T>`
  for server-side debounced search-and-pick flows. All public APIs are
  exported from the package barrel.

## [1.1.1] — 2026-07-07

### Changed

- **animation_kit**: Replaced the deprecated `Color.withOpacity()` API with
  `Color.withValues(alpha:)` in the `OrderConfetti` confetti painter to keep
  the package compatible with recent Flutter SDKs (avoids the
  `withOpacity` deprecation warning).
- **force_update_gate**: Bumped the `package_info_plus` constraint from
  `^8.0.0` to `^9.0.0`.

## [1.1.0]

- Shared Flutter packages monorepo release.

## [1.0.0]

- Initial monorepo release.
