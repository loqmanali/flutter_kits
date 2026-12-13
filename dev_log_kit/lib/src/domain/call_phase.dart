/// How far a call got.
enum CallPhase {
  /// Sent, no answer yet.
  sent,

  /// Status and headers arrived, the body is still coming.
  receiving,

  /// The whole answer arrived (or the reader stopped on purpose).
  done,

  /// No usable answer: connection, TLS, timeout or stream error.
  failed,
}
