/// What an [AppEvent] in the log is about.
enum DevEventKind {
  /// The app moved to another screen.
  navigation,

  /// Signed in, guest, signed out, expired.
  session,

  /// A scan, a connection or a measurement step of a Bluetooth device.
  bluetooth,

  /// Anything else worth a line.
  info,

  /// An error nothing caught.
  error,

  /// A failed API call that never reached the wire.
  failure,
}
