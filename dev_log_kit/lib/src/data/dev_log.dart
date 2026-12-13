import 'package:dio/dio.dart';

import '../domain/dev_call_outcome.dart';
import '../domain/dev_event_kind.dart';
import '../redaction/redactor.dart';
import 'in_app_dev_log.dart';

/// The app's side of the tester log. A build that has no log holds a null
/// `DevLog?` and every hook is a null check; an internal build holds an
/// `InAppDevLog`. No method may throw into the app.
abstract interface class DevLog {
  /// The log of an internal build. [apiHost] is the API's host (links to any
  /// other host get their long query values masked); [maskedKeys] names
  /// fields the API is known to mask already.
  static InAppDevLog create({
    String? apiHost,
    Set<String> maskedKeys = const {},
  }) => InAppDevLog(
    redactor: Redactor(apiHost: apiHost, maskedKeys: maskedKeys),
  );

  /// Chains `FlutterError.onError` and `PlatformDispatcher.onError` to this
  /// log (the previous handlers still run) and returns a closure that undoes
  /// it.
  void Function() installErrorHooks();

  /// Records every call that goes through [inner], unchanged. Put the result
  /// at the very bottom of Dio's pipeline (`dio.httpClientAdapter`).
  HttpClientAdapter record(HttpClientAdapter inner);

  /// What the app made of an answer. [request] links the result to the
  /// recorded call; without a recorded call a failed [outcome] gets a line of
  /// its own, named after [operation].
  void outcome(
    DevCallOutcome outcome, {
    RequestOptions? request,
    String? operation,
  });

  /// The answer to [request] lacked [fields] the contract requires and the
  /// app filled them in.
  void compatFix(RequestOptions request, List<String> fields);

  /// An error nothing caught. Keeps the first line and the stack frames; a
  /// repeat of the same message is counted, not listed again.
  void uncaught(Object error, StackTrace? stack, {String? context});

  /// Something that happened in the app (a new screen, a session change, a
  /// Bluetooth step).
  void event(DevEventKind kind, String message, {String? detail});
}
