import 'call_phase.dart';
import 'captured_body.dart';
import 'dev_call_outcome.dart';
import 'dev_event_kind.dart';
import 'header_line.dart';

/// One line of the tester log. Immutable: a change replaces the entry in the
/// store. Text an entry holds went through the redactor first, so it can be
/// shown and copied as it is; the raw credential values are kept apart, in
/// the store, per entry id.
sealed class LogEntry {
  /// Creates an entry.
  const LogEntry({required this.id, required this.at});

  /// Grows with time; unique within one store.
  final int id;

  /// When it started (device clock).
  final DateTime at;

  /// True for what a tester should look at first: a failed call, an error
  /// answer, an answer the app could not use, an uncaught error.
  bool get isProblem;

  /// Roughly how many characters the entry keeps in memory.
  int get weight;
}

/// One HTTP call as it crossed the wire (below every interceptor).
final class ApiCall extends LogEntry {
  /// Creates a call record.
  const ApiCall({
    required super.id,
    required super.at,
    required this.method,
    required this.origin,
    required this.path,
    this.query = '',
    this.operation,
    this.requestId,
    this.replay = false,
    this.retriedAs,
    this.requestHeaders = const [],
    this.requestBody,
    this.phase = CallPhase.sent,
    this.cancelled = false,
    this.bodyAborted = false,
    this.status,
    this.statusMessage,
    this.responseHeaders = const [],
    this.responseBody,
    this.timeToHeaders,
    this.duration,
    this.errorType,
    this.error,
    this.outcome,
    this.compatFields = const [],
  });

  /// Upper-case HTTP method.
  final String method;

  /// `https://host[:port]`; the base path is in [path].
  final String origin;

  /// Path with secret segments masked.
  final String path;

  /// Without the leading `?`; empty when there is none.
  final String query;

  /// The host's name for the operation (`DevLogExtra.operation`).
  final String? operation;

  /// `X-Request-Id`, to find the call in the backend's own logs.
  final String? requestId;

  /// Sent again after a token refresh.
  final bool replay;

  /// The id of the call that replaced this one.
  final int? retriedAs;

  /// Request headers, sorted by name.
  final List<HeaderLine> requestHeaders;

  /// The request body, when there was one and it has been captured.
  final CapturedBody? requestBody;

  /// How far the call got.
  final CallPhase phase;

  /// The caller gave up (the screen went away).
  final bool cancelled;

  /// The reader stopped before the end of the body (timeout, an error body it
  /// did not need, a body nobody listened to).
  final bool bodyAborted;

  /// HTTP status, once headers arrived.
  final int? status;

  /// HTTP reason phrase.
  final String? statusMessage;

  /// Response headers, sorted by name.
  final List<HeaderLine> responseHeaders;

  /// The response body, once captured.
  final CapturedBody? responseBody;

  /// Until status and headers arrived.
  final Duration? timeToHeaders;

  /// Until the body ended, or the call failed.
  final Duration? duration;

  /// `connectionTimeout`, `connectionError`, `badCertificate`, ...
  final String? errorType;

  /// Transport error text (masked).
  final String? error;

  /// What the app made of the answer.
  final DevCallOutcome? outcome;

  /// Fields the answer lacked and the app filled in.
  final List<String> compatFields;

  /// The full URL, masked.
  String get url => '$origin$path${query.isEmpty ? '' : '?$query'}';

  /// The answer was an HTTP error.
  bool get isHttpError => (status ?? 0) >= 400;

  @override
  bool get isProblem {
    if (cancelled || (outcome?.cancelled ?? false)) {
      return false;
    }
    // An expired access token is the normal life of a session: the replay
    // carries the result, and is the problem when there is one.
    if (retriedAs != null) {
      return false;
    }
    if (phase == CallPhase.failed || isHttpError) {
      return true;
    }
    final result = outcome;
    return result != null && !result.ok;
  }

  @override
  int get weight {
    var n = 256 + origin.length + path.length + query.length;
    for (final h in requestHeaders) {
      n += h.name.length + h.value.length;
    }
    for (final h in responseHeaders) {
      n += h.name.length + h.value.length;
    }
    return n +
        (requestBody?.weight ?? 0) +
        (responseBody?.weight ?? 0) +
        (error?.length ?? 0) +
        (outcome?.weight ?? 0);
  }

  /// A copy with the given parts replaced (a null argument keeps the old
  /// value).
  ApiCall copyWith({
    int? retriedAs,
    CapturedBody? requestBody,
    CallPhase? phase,
    bool? cancelled,
    bool? bodyAborted,
    int? status,
    String? statusMessage,
    List<HeaderLine>? responseHeaders,
    CapturedBody? responseBody,
    Duration? timeToHeaders,
    Duration? duration,
    String? errorType,
    String? error,
    DevCallOutcome? outcome,
    List<String>? compatFields,
  }) => ApiCall(
    id: id,
    at: at,
    method: method,
    origin: origin,
    path: path,
    query: query,
    operation: operation,
    requestId: requestId,
    replay: replay,
    retriedAs: retriedAs ?? this.retriedAs,
    requestHeaders: requestHeaders,
    requestBody: requestBody ?? this.requestBody,
    phase: phase ?? this.phase,
    cancelled: cancelled ?? this.cancelled,
    bodyAborted: bodyAborted ?? this.bodyAborted,
    status: status ?? this.status,
    statusMessage: statusMessage ?? this.statusMessage,
    responseHeaders: responseHeaders ?? this.responseHeaders,
    responseBody: responseBody ?? this.responseBody,
    timeToHeaders: timeToHeaders ?? this.timeToHeaders,
    duration: duration ?? this.duration,
    errorType: errorType ?? this.errorType,
    error: error ?? this.error,
    outcome: outcome ?? this.outcome,
    compatFields: compatFields ?? this.compatFields,
  );
}

/// Something that happened in the app, between the calls.
final class AppEvent extends LogEntry {
  /// Creates an event.
  const AppEvent({
    required super.id,
    required super.at,
    required this.kind,
    required this.message,
    this.detail,
    this.repeats = 1,
  });

  /// What the event is about.
  final DevEventKind kind;

  /// One line.
  final String message;

  /// Stack frames or longer text.
  final String? detail;

  /// How many times in a row it happened (an error thrown on every frame is
  /// one line, not hundreds).
  final int repeats;

  @override
  bool get isProblem =>
      kind == DevEventKind.error || kind == DevEventKind.failure;

  @override
  int get weight => 128 + message.length + (detail?.length ?? 0);

  /// The same event counted once more.
  AppEvent repeated() => AppEvent(
    id: id,
    at: at,
    kind: kind,
    message: message,
    detail: detail,
    repeats: repeats + 1,
  );
}
