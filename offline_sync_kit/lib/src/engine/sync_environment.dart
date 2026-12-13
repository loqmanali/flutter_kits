/// Three-method log sink; the default drops everything.
abstract interface class SyncLogger {
  void info(String message);
  void warning(String message);
  void error(String message, [Object? cause]);
}

class NoSyncLogger implements SyncLogger {
  const NoSyncLogger();

  @override
  void info(String message) {}

  @override
  void warning(String message) {}

  @override
  void error(String message, [Object? cause]) {}
}

bool _alwaysOnline() => true;

/// What the engine borrows from its host: time, logging, reachability.
final class SyncEnvironment {
  const SyncEnvironment({
    this.clock = DateTime.now,
    this.logger = const NoSyncLogger(),
    this.isOnline = _alwaysOnline,
  });

  final DateTime Function() clock;
  final SyncLogger logger;

  /// False makes a run end `offline` without sending a request.
  final bool Function() isOnline;
}
