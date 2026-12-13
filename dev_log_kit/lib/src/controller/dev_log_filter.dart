/// Which entries the list shows.
enum DevLogFilter {
  /// Everything.
  all,

  /// Failed calls, error answers, uncaught errors.
  problems,

  /// API calls only.
  calls,

  /// Events only (screens, session, Bluetooth, errors).
  events,

  /// Bluetooth events only (scans, connections, measurement steps).
  bluetooth,
}
