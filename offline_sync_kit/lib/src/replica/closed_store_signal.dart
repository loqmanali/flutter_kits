/// Recognises the error a database raises when it is used after it was closed
/// (switching accounts closes a database while its streams and timers are
/// still in flight). It carries no information and must neither repeat nor reach a
/// screen: a reader that sees it simply completes.
abstract final class ClosedStoreSignal {
  /// Same texts Drift's closed connection/isolate raise.
  static bool matches(Object error) {
    if (error is! StateError) return false;
    final text = error.message;
    return text.contains('connection was closed') ||
        text.contains('Channel was closed') ||
        text.contains('isolate closed');
  }
}
