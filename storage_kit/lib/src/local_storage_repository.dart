import 'dart:convert';

import 'app_storage.dart';
import 'storage_keys.dart';

/// {@template local_storage_repository}
/// Feature-grouped façade over [AppStorage].
///
/// Use this in providers / services when you want an injectable, easily
/// mocked dependency rather than reaching for the [AppStorage.instance]
/// singleton directly.
/// {@endtemplate}
class LocalStorageRepository {
  final AppStorage _storage;

  LocalStorageRepository(this._storage);

  // ==================== Authentication ====================

  Future<bool> saveAuthTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final results = await Future.wait([
      _storage.setString(StorageKeys.accessToken, accessToken),
      _storage.setString(StorageKeys.refreshToken, refreshToken),
      _storage.setBool(StorageKeys.isLoggedIn, true),
    ]);
    return results.every((result) => result);
  }

  Future<String?> getAccessToken() =>
      _storage.getString(StorageKeys.accessToken);

  Future<String?> getRefreshToken() =>
      _storage.getString(StorageKeys.refreshToken);

  Future<bool> isLoggedIn() async {
    final isLoggedIn = await _storage.getBool(StorageKeys.isLoggedIn);
    return isLoggedIn ?? false;
  }

  Future<bool> saveUserId(String userId) =>
      _storage.setString(StorageKeys.userId, userId);

  Future<String?> getUserId() => _storage.getString(StorageKeys.userId);

  Future<bool> saveUserEmail(String email) =>
      _storage.setString(StorageKeys.userEmail, email);

  Future<String?> getUserEmail() => _storage.getString(StorageKeys.userEmail);

  Future<bool> clearAuthData() => performLogout();

  // ==================== Onboarding ====================

  Future<bool> setOnboardingCompleted({int version = 1}) async {
    final results = await Future.wait([
      _storage.setBool(StorageKeys.hasSeenOnboarding, true),
      _storage.setInt(StorageKeys.onboardingVersion, version),
    ]);
    return results.every((result) => result);
  }

  Future<bool> hasSeenOnboarding() async {
    final hasSeen = await _storage.getBool(StorageKeys.hasSeenOnboarding);
    return hasSeen ?? false;
  }

  Future<int> getOnboardingVersion() async {
    final version = await _storage.getInt(StorageKeys.onboardingVersion);
    return version ?? 0;
  }

  Future<bool> clearOnboardingCache() async {
    final results = await Future.wait([
      _storage.remove(StorageKeys.hasSeenOnboarding),
      _storage.remove(StorageKeys.onboardingVersion),
    ]);
    return results.every((result) => result);
  }

  // ==================== Legal Documents Cache ====================

  /// Caches the raw JSON payload of a legal document keyed by slug so the
  /// next launch can render instantly without a network round-trip. The
  /// payload is whatever the server returned (Map or List).
  Future<bool> cacheLegalDocument(String slug, String rawJson) =>
      _storage.setString(_legalCacheKey(slug), rawJson);

  /// Returns the cached raw JSON for [slug], or null if nothing is cached.
  Future<String?> readCachedLegalDocument(String slug) =>
      _storage.getString(_legalCacheKey(slug));

  /// Clears the cached entry for [slug] (used on logout or explicit reset).
  Future<bool> clearCachedLegalDocument(String slug) =>
      _storage.remove(_legalCacheKey(slug));

  String _legalCacheKey(String slug) => 'legal_document_cache:$slug';

  // ==================== Settings ====================

  Future<bool> saveSettings(Map<String, dynamic> settings) {
    final json = jsonEncode(settings);
    return _storage.setString(StorageKeys.settings, json);
  }

  Future<Map<String, dynamic>?> getSettings() async {
    final json = await _storage.getString(StorageKeys.settings);
    if (json == null) return null;
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveThemeMode(String themeMode) =>
      _storage.setString(StorageKeys.themeMode, themeMode);

  Future<String?> getThemeMode() => _storage.getString(StorageKeys.themeMode);

  Future<bool> saveLocale(String languageCode) =>
      _storage.setString(StorageKeys.languageCode, languageCode);

  Future<String?> getLocale() => _storage.getString(StorageKeys.languageCode);

  // ==================== Sync ====================

  Future<bool> saveLastSyncTime(DateTime dateTime) => _storage.setString(
        StorageKeys.lastSyncTime,
        dateTime.toIso8601String(),
      );

  Future<DateTime?> getLastSyncTime() async {
    final timeString = await _storage.getString(StorageKeys.lastSyncTime);
    if (timeString == null) return null;
    try {
      return DateTime.parse(timeString);
    } catch (_) {
      return null;
    }
  }

  // ==================== User Preferences ====================

  Future<bool> setNotificationsEnabled(bool enabled) =>
      _storage.setBool(StorageKeys.notificationsEnabled, enabled);

  Future<bool> getNotificationsEnabled() async {
    final enabled = await _storage.getBool(StorageKeys.notificationsEnabled);
    return enabled ?? true;
  }

  Future<bool> setBiometricsEnabled(bool enabled) =>
      _storage.setBool(StorageKeys.biometricsEnabled, enabled);

  Future<bool> getBiometricsEnabled() async {
    final enabled = await _storage.getBool(StorageKeys.biometricsEnabled);
    return enabled ?? false;
  }

  Future<bool> setAutoSyncEnabled(bool enabled) =>
      _storage.setBool(StorageKeys.autoSyncEnabled, enabled);

  Future<bool> getAutoSyncEnabled() async {
    final enabled = await _storage.getBool(StorageKeys.autoSyncEnabled);
    return enabled ?? true;
  }

  // ==================== App State ====================

  Future<bool> saveAppVersion(String version) =>
      _storage.setString(StorageKeys.appVersion, version);

  Future<String?> getAppVersion() => _storage.getString(StorageKeys.appVersion);

  Future<bool> saveLastUpdateCheck(DateTime dateTime) => _storage.setString(
        StorageKeys.lastUpdateCheck,
        dateTime.toIso8601String(),
      );

  Future<DateTime?> getLastUpdateCheck() async {
    final timeString = await _storage.getString(StorageKeys.lastUpdateCheck);
    if (timeString == null) return null;
    try {
      return DateTime.parse(timeString);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setCrashReportingEnabled(bool enabled) =>
      _storage.setBool(StorageKeys.crashReportingEnabled, enabled);

  Future<bool> getCrashReportingEnabled() async {
    final enabled = await _storage.getBool(StorageKeys.crashReportingEnabled);
    return enabled ?? true;
  }

  // ==================== Utility Methods ====================

  Future<bool> clearAll() => _storage.clear();

  Future<bool> clearAllExceptCritical() =>
      _storage.clear(allowList: StorageKeys.criticalKeys);

  Future<bool> performLogout() async {
    final keysToRemove = StorageKeys.clearableOnLogout;
    final results = await Future.wait(
      keysToRemove.map((key) => _storage.remove(key)),
    );
    return results.every((result) => result);
  }

  Future<bool> containsKey(String key) => _storage.containsKey(key);

  Future<Set<String>> getAllKeys() => _storage.getKeys();

  Future<void> reload() => _storage.reload();
}
