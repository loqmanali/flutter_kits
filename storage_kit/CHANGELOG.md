## 3.0.0

**BREAKING.** Keys and helpers that belonged to one health app are removed. The
generic key/value, auth, onboarding, settings, preference and app-state API is
unchanged. Values already on a device are not deleted; an app that still needs
them should declare the same key strings itself.

### Removed: `StorageKeys`

- `introTermsAccepted`, `introWelcomeSeen`, `introProfileSetupDone`, `introGoalsSetupDone`
- `introProfileName`, `introProfileGender`, `introProfileAgeGroup`
- `introGoalSystolic`, `introGoalDiastolic`, `introGoalWeight`, `introGoalWeightUnit`, `introGoalStepsPerDay`
- `healthGoalsDirty`, `healthGoalsSyncedAt`, `introProfileDirty`, `introProfileSyncedAt`
- `savedDevices`, `savedDevicesV2`, `deviceReadings`, `devicesSelectedCategory`, `selectedDeviceFilter`
- `geminiOcrDailyCount`, `geminiOcrTotalCount`, `geminiOcrLastResetDate`, `geminiOcrQuotaConfig`, `geminiOcrPromptConfigs`

### Removed: `AppStorage`

- `saveDevices`, `getDevices`, `saveDeviceReadings`, `getDeviceReadings`

### Removed: `LocalStorageRepository`

- `setIntroTermsAccepted`, `hasAcceptedIntroTerms`, `setIntroWelcomeSeen`, `hasSeenIntroWelcome`
- `setIntroProfileSetupDone`, `hasCompletedIntroProfileSetup`, `setIntroGoalsSetupDone`, `hasCompletedIntroGoalsSetup`
- `saveIntroProfileDraft`, `readIntroProfileDraft`, `saveIntroGoalsDraft`, `readIntroGoalsDraft`
- `setHealthGoalsDirty`, `isHealthGoalsDirty`, `setHealthGoalsSyncedAt`, `getHealthGoalsSyncedAt`
- `setIntroProfileDirty`, `isIntroProfileDirty`, `setIntroProfileSyncedAt`, `getIntroProfileSyncedAt`
- `saveDevices`, `getDevices`, `saveDeviceReadings`, `getDeviceReadings`

### Changed behaviour

- `performLogout` / `clearAuthData` no longer remove the removed keys; they
  still remove the auth keys and `lastSyncTime`.
- `StorageInspector.getUsageSummary` walks `StorageKeys.allKeys` only, without
  the former built-in list of feature keys (`insights_*`, `user_profile`, ...).

## 2.0.0

**BREAKING.** Flutter 3.50 / Dart 3.14 migration (monorepo release 2.1.0).

- Migrated from the deprecated `package:flutter/material.dart` / `cupertino.dart` to `package:material_ui` / `package:cupertino_ui`. Requires Flutter >= 3.47 / Dart >= 3.13; extensions and themes are now material_ui `ThemeData` types.

## 1.0.1

### Fixed

* `saveAuthTokens` / `saveAccessToken` used to set the in-memory
  `_cachedAccessToken` unconditionally, before the write was even attempted,
  and never rolled it back on failure. Since the adapters swallow every
  write exception and just return `false`, a failed write was invisible:
  `getAccessTokenSync()` would keep reporting a token that was never
  actually persisted, so a restart would silently sign the user out with no
  trace. The cache now follows the accessToken write's own result — on
  failure it rolls back to the previous (still-persisted) value instead of
  the unwritten one, since the adapters never partially write, so whatever
  was cached before is still exactly what's on disk.

## 1.0.0

* Initial release as a standalone, project-agnostic package extracted from
  `lib/core/storage`.
* Generic [AppStorage] entry point with [StorageAdapter] interface and two
  built-in adapters: [SharedPrefsAdapter] and [HiveAdapter] (AES-256
  encryption optional).
* Domain-specific helpers (`StorageKeys`, `LocalStorageRepository`, auth /
  device convenience methods) deliberately **left out** of this package — they
  belong to the consuming app, not a generic storage facade.
* [StorageInspector] now takes keys as a parameter instead of pulling them
  from a hard-coded `StorageKeys` set.
* `Hive` backend uses [hive_ce](https://pub.dev/packages/hive_ce) (the
  maintained community fork) instead of the unmaintained `hive` package.
