import 'package:flutter/foundation.dart';

import 'dev_log.dart';

/// Installs the log on Flutter's two global error hooks without replacing
/// whatever is there: the previous handler is saved and called after the log
/// has seen the error.
abstract final class DevLogHooks {
  /// Chains `FlutterError.onError` and `PlatformDispatcher.onError` to
  /// [log]. Returns a closure that undoes it: each hook is put back only if
  /// it is still the one installed here (a handler installed over it later
  /// is not thrown away).
  static void Function() install(DevLog log) {
    final previousFlutter = FlutterError.onError;
    void flutterHandler(FlutterErrorDetails details) {
      log.uncaught(
        details.exception,
        details.stack,
        context: details.context?.toDescription() ?? details.library,
      );
      previousFlutter?.call(details);
    }

    final dispatcher = PlatformDispatcher.instance;
    final previousDispatcher = dispatcher.onError;
    bool dispatcherHandler(Object error, StackTrace stack) {
      log.uncaught(error, stack);
      return previousDispatcher?.call(error, stack) ?? false;
    }

    FlutterError.onError = flutterHandler;
    dispatcher.onError = dispatcherHandler;
    return () {
      if (identical(FlutterError.onError, flutterHandler)) {
        FlutterError.onError = previousFlutter;
      }
      if (identical(dispatcher.onError, dispatcherHandler)) {
        dispatcher.onError = previousDispatcher;
      }
    };
  }
}
