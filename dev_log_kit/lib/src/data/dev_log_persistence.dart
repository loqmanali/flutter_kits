/// Where the log keeps its few settings (the bubble's place, the view
/// settings). The host may
/// supply one (shared preferences, a secure store); the default keeps them
/// in memory for the session.
abstract interface class DevLogPersistence {
  /// The bubble's place, as the UI layer writes it.
  static const bubbleKey = 'dev_log.bubble';

  /// The view settings, as one JSON string (`DevLogViewSettings`).
  static const viewKey = 'dev_log.view';

  /// The value saved under [key], or null.
  String? get(String key);

  /// Saves [value] under [key].
  Future<void> set(String key, String value);
}
