/// {@template storage_keys}
/// Centralized storage keys used by [LocalStorageRepository].
///
/// Defining every key here keeps allow-lists, inspectors, and feature code in
/// sync — and prevents the typos that arise from sprinkling string literals
/// across the codebase.
/// {@endtemplate}
class StorageKeys {
  StorageKeys._();

  // ==================== Authentication ====================
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String isLoggedIn = 'is_logged_in';

  // ==================== Onboarding ====================
  static const String hasSeenOnboarding = 'has_seen_onboarding';
  static const String onboardingVersion = 'onboarding_version';

  // ==================== Settings ====================
  static const String settings = 'settings';
  static const String themeMode = 'theme_mode';
  static const String locale = 'locale';
  static const String languageCode = 'language_code';

  // ==================== User Preferences ====================
  static const String notificationsEnabled = 'notifications_enabled';
  static const String biometricsEnabled = 'biometrics_enabled';
  static const String autoSyncEnabled = 'auto_sync_enabled';
  static const String notificationPreferences = 'notification_preferences';

  // ==================== App State ====================
  static const String appVersion = 'app_version';
  static const String lastUpdateCheck = 'last_update_check';
  static const String lastSyncTime = 'last_sync_time';
  static const String crashReportingEnabled = 'crash_reporting_enabled';

  // ==================== Theme Editor ====================
  static const String customThemes = 'custom_themes';
  static const String activeCustomThemeId = 'active_custom_theme_id';

  /// Every key the app knows about.
  ///
  /// Used by [StorageInspector] to enumerate usage and by allow-list–aware
  /// clears that should preserve the full set.
  static Set<String> get allKeys => {
        // Authentication
        accessToken,
        refreshToken,
        userId,
        userEmail,
        isLoggedIn,
        // Onboarding
        hasSeenOnboarding,
        onboardingVersion,
        // Settings
        settings,
        themeMode,
        locale,
        languageCode,
        // User Preferences
        notificationsEnabled,
        biometricsEnabled,
        autoSyncEnabled,
        // App State
        appVersion,
        lastUpdateCheck,
        lastSyncTime,
        crashReportingEnabled,
        // Theme Editor
        customThemes,
        activeCustomThemeId,
      };

  /// Critical keys that must never be cleared accidentally.
  static Set<String> get criticalKeys => {
        accessToken,
        refreshToken,
        userId,
        isLoggedIn,
      };

  /// Keys that should be wiped on logout.
  ///
  /// Deliberately excludes the onboarding flags: those record a fact about the
  /// *device* ("has this phone seen the tour"), not the account session.
  /// Clearing them here used to send every logged-out user back through the
  /// entire onboarding flow on their next login instead of straight to the
  /// sign-in screen.
  static Set<String> get clearableOnLogout => {
        accessToken,
        refreshToken,
        userId,
        userEmail,
        isLoggedIn,
        lastSyncTime,
      };
}
