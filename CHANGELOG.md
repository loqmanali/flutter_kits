# Changelog

All notable changes to the `flutter_kits` monorepo are documented in this file.
Individual packages may keep their own `CHANGELOG.md` for package-specific
release notes.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [4.0.0] — 2026-12-13

The repository's history was restarted at this release: it is the first tag, and
earlier changes are not listed here.

### Requirements

- Kits use `package:material_ui` and `package:cupertino_ui`, not
  `package:flutter/material.dart`: Flutter >= 3.47 / Dart >= 3.13
  (`notify_kit` needs Dart >= 3.12).
- Android apps need Gradle >= 9.3.1, AGP >= 9.1.1, `compileSdk` 37 and
  `desugar_jdk_libs` >= 2.1.4.
- `widget_kit` depends on the prerelease `flutter_inappwebview ^6.2.0-beta.3`.

### Kits

- **woocommerce_kit** 0.1.0-dev: Pure-Dart WooCommerce clients: a keyless Store API client (catalog, cart, checkout, orders) and a keyed admin client (products, orders, refunds, customers, coupons).
- **adaptive_kit** 1.0.1: Phone, tablet and desktop layout: breakpoints and adaptive builders.
- **animation_kit** 2.0.0: Reusable animation widgets and utilities.
- **api_kit** 3.0.0: Dio-based networking: token refresh, typed failures, error mapping.
- **calendar_kit** 1.0.0: Month calendar with single-date and range selection, and date fields.
- **carousel_kit** 2.0.0: Image and widget carousels, auto-scroll, indicators, RTL.
- **chart_kit** 1.0.0: CustomPainter charts with touch, tooltips, zoom and pan.
- **chip_kit** 1.0.0: An accessible chip and a single-choice group.
- **confirm_kit** 2.0.0: Confirmation dialogs and sheets with intents and async actions.
- **connectivity_kit** 1.0.0: Online/offline signal that probes your own server first.
- **context_menu_kit** 2.0.1: Tap or long-press menus with screen-aware positioning and submenus.
- **deep_link_kit** 2.0.0: Parses custom-scheme and universal links into structured data.
- **dev_log_kit** 0.1.0: Tester log for internal builds, with credentials masked.
- **dropdown_menu_kit** 2.0.0: Overlay dropdowns with checkboxes, radios, labels and separators.
- **firebase_kit** 2.0.0: Auth, Firestore CRUD, Firebase AI, Riverpod providers.
- **force_update_gate** 1.0.1: Gates the app behind an update screen when a newer store version exists.
- **google_maps_kit** 0.1.0: Centre-pin location picker and static map preview.
- **local_db_kit** 2.1.0: Drift/sqlite3 plumbing: migrations, background open, foreign keys.
- **localization_kit** 2.0.0: Locale state, persistence, RTL handling, API-driven language lists.
- **logging_kit** 0.1.1: A small shared logger with level filtering and coloured output.
- **map_kit** 2.0.0: Location picker and delivery tracking with routing.
- **navigation_kit** 2.0.0: A customizable bottom navigation bar with animated indicators.
- **notify_kit** 1.0.1: FCM plus local notifications behind one init, with unified tap routing.
- **offline_sync_kit** 0.5.0-dev: Pure-Dart read-path client for an offline-sync wire contract.
- **otp_kit** 4.0.1: OTP input: validation, theming, RTL, paste handling, resend cooldown.
- **photo_kit** 1.0.0: Photo picker field with preview and undo.
- **picker_sheet_kit** 1.0.0: Bottom sheets for picking one item from a list.
- **selection_kit** 2.0.0: Themable radio and checkbox groups with validation.
- **showcase_kit** 2.0.0: Coach-marks and product tours.
- **storage_kit** 3.0.0: Key-value storage over SharedPreferences or Hive behind one API.
- **system_ui_kit** 2.0.0: Syncs status and navigation bar colours with your top surfaces.
- **toast_kit** 1.0.1: Queued, deduplicated, themeable toasts.
- **widget_kit** 3.0.1: Buttons, inputs, dialogs, feedback, media, menus, pickers, effects.

### Also included

- **flutter_kits_cli** 1.0.0: the `fkit` command and its static guide.
- **docs**: a Flutter web catalogue of the widgets.
- **tool**: the cross-kit constraint check.
- MIT [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
