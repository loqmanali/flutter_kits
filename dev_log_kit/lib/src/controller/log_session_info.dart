/// The build and backend a log was recorded on: the first lines of every
/// shared log, so a report always says what it was taken from.
final class LogSessionInfo {
  /// Creates the description of a session.
  const LogSessionInfo({
    required this.appName,
    required this.version,
    required this.platform,
    required this.apiBaseUrl,
    this.build = '',
    this.flavor = '',
    this.language = '',
    this.notes = const [],
  });

  /// Shown in the first line.
  final String appName;

  /// Marketing version.
  final String version;

  /// Build number.
  final String build;

  /// Flavor, when the build has one.
  final String flavor;

  /// `iOS 19`, `Android 16`, ...
  final String platform;

  /// The backend URL; the export masks anything secret in it.
  final String apiBaseUrl;

  /// The app's language code.
  final String language;

  /// Extra lines for the header (device model, environment, ...).
  final List<String> notes;
}
