/// The calls waiting on one cancel future. A `CancelToken` hands the same
/// future to every call made with it; one listener on that future serves all
/// of them, so a long-lived token does not collect a closure per call.
final class CancelWatch {
  /// What to do for each waiting call when the future completes.
  final Map<int, void Function()> waiting = {};

  /// Whether the single listener has been attached to the future.
  bool attached = false;

  /// Runs and forgets every waiting callback.
  void fire() {
    final callbacks = waiting.values.toList();
    waiting.clear();
    for (final callback in callbacks) {
      callback();
    }
  }
}
