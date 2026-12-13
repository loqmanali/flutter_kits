import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../capture/capture_job.dart';
import '../capture/capture_runner.dart';
import '../capture/content_type.dart';
import '../capture/request_capture.dart';
import '../domain/call_phase.dart';
import '../domain/dev_event_kind.dart';
import '../domain/dev_log_extra.dart';
import '../domain/log_entry.dart';
import '../domain/log_store.dart';
import '../redaction/body_side.dart';
import '../redaction/redactor.dart';
import '../redaction/scrubber.dart';
import 'cancel_watch.dart';
import 'response_tap.dart';

/// Records every call that goes through [inner] into the log, and hands the
/// call on untouched.
///
/// It sits at the very bottom of Dio's pipeline, below every interceptor, so
/// it sees what really crossed the wire: the final headers, the token refresh
/// and the replay that follows it, a 304 before a cache turns it into a 200.
///
/// Rules it keeps:
/// * the request, the response object and every byte of the body reach Dio
///   exactly as [inner] produced them (the body stream is listened to, not
///   replaced by a copy);
/// * nothing here fails a call: recording runs inside [_safely], and the
///   stopwatch starts after the log's own work on the request;
/// * what is stored went through the [Redactor] first, and the heavy part
///   (decoding, masking, pretty-printing a large body) runs off the main
///   isolate after the call has already finished.
final class RecordingHttpAdapter implements HttpClientAdapter {
  /// Records the calls of [inner] into [store].
  RecordingHttpAdapter(
    this.inner, {
    required this.store,
    required this.redactor,
    DateTime Function()? clock,
    this.maxParseBytes = 1024 * 1024,
    this.maxBodyChars = 128 * 1024,
    this.unlistenedBodyTimeout = const Duration(seconds: 30),
  }) : assert(maxBodyChars > 0, 'maxBodyChars must be positive'),
       assert(maxParseBytes > 0, 'maxParseBytes must be positive'),
       _clock = clock ?? DateTime.now;

  /// The adapter that does the work.
  final HttpClientAdapter inner;

  /// Where the calls are written.
  final DevLogStore store;

  /// What is masked.
  final Redactor redactor;
  final DateTime Function() _clock;

  /// A body is read up to this size to be parsed and masked, request and
  /// response alike.
  final int maxParseBytes;

  /// The masked text of a body is kept up to this length.
  final int maxBodyChars;

  /// A response whose body nobody listens to is given up on after this.
  final Duration unlistenedBodyTimeout;

  final Expando<CancelWatch> _watches = Expando<CancelWatch>('devLogCancel');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final id = _safely(() => _begin(options));
    // After the log's own work, so the timing is the call's, not the log's.
    final watch = Stopwatch()..start();
    if (id != null && cancelFuture != null) {
      // Registered before [inner] sees the future, so a call that is cut
      // short is marked cancelled before its failure arrives.
      _watchCancel(cancelFuture, id, () => _cancelled(id));
    }
    final ResponseBody response;
    try {
      response = await inner.fetch(options, requestStream, cancelFuture);
    } on Object catch (e) {
      if (id != null) {
        _unwatch(cancelFuture, id);
        _safely(() => _failed(id, e, watch.elapsed));
      }
      rethrow;
    }
    if (id != null) {
      _safely(() => _answered(id, response, watch, cancelFuture));
    }
    return response;
  }

  @override
  void close({bool force = false}) => inner.close(force: force);

  // ---------------------------------------------------------------- watches

  void _watchCancel(Future<void> future, int id, void Function() onCancel) {
    final watch = _watches[future] ??= CancelWatch();
    watch.waiting[id] = onCancel;
    if (!watch.attached) {
      watch.attached = true;
      unawaited(future.then((_) => watch.fire(), onError: (Object _) {}));
    }
  }

  void _unwatch(Future<void>? future, int id) {
    if (future != null) {
      _watches[future]?.waiting.remove(id);
    }
  }

  // ------------------------------------------------------------- recording

  T? _safely<T>(T Function() record) {
    try {
      return record();
    } on Exception catch (e) {
      try {
        store.add(
          (id) => AppEvent(
            id: id,
            at: _clock(),
            kind: DevEventKind.info,
            message: 'The log could not record a call: ${e.runtimeType}',
          ),
        );
      } on Exception {
        // The log is broken; the app is not.
      }
      return null;
    }
  }

  void _update(
    int id,
    ApiCall Function(ApiCall call) change, {
    Map<String, String>? secrets,
  }) => store.update(id, (e) => e is ApiCall ? change(e) : e, secrets: secrets);

  static String? _header(Map<String, Object?> headers, String name) {
    for (final e in headers.entries) {
      if (e.key.toLowerCase() != name) {
        continue;
      }
      final v = e.value;
      if (v is Iterable) {
        return v.isEmpty ? null : '${v.first}';
      }
      return v == null ? null : '$v';
    }
    return null;
  }

  int _begin(RequestOptions o) {
    final scrubber = redactor.scrubber();
    final parts = scrubber.urlParts(o.uri);
    final operation = o.extra[DevLogExtra.operation];
    final replayOf = o.extra[DevLogExtra.replayOf];
    final replay = replayOf == true || replayOf is int;
    // The replay after a token refresh reuses the request object, so the
    // object still points at the attempt that was answered 401.
    final firstAttempt = replayOf is int
        ? replayOf
        : (replayOf == true ? store.linkOf(o) : null);
    final retriedAs = o.extra[DevLogExtra.retriedAs];
    final type = _header(o.headers, Headers.contentTypeHeader) ?? o.contentType;
    final plan = RequestCapture.plan(
      o,
      scrubber: scrubber,
      contentType: type,
      length: int.tryParse(
        _header(o.headers, Headers.contentLengthHeader) ?? '',
      ),
      maxParseBytes: maxParseBytes,
      maxBodyChars: maxBodyChars,
    );
    final job = plan.job;
    final inline = job != null && !CaptureRunner.isHeavy(job)
        ? CaptureRunner.inline(job)
        : null;
    scrubber.secrets.addAll(inline?.secrets ?? const {});
    final id = store.add(
      (id) => ApiCall(
        id: id,
        at: _clock(),
        method: o.method.toUpperCase(),
        origin: parts.origin,
        path: parts.path,
        query: parts.query,
        operation: operation is String ? operation : null,
        requestId: _header(o.headers, 'x-request-id'),
        replay: replay,
        retriedAs: retriedAs is int ? retriedAs : null,
        requestHeaders: scrubber.headers(o.headers),
        requestBody: plan.ready ?? inline?.body,
      ),
      secrets: scrubber.secrets,
    );
    store.link(o, id);
    if (firstAttempt != null) {
      _update(firstAttempt, (c) => c.copyWith(retriedAs: id));
    }
    if (job != null && inline == null) {
      store.track(_captureRequest(id, job));
    }
    return id;
  }

  Future<void> _captureRequest(int id, CaptureJob job) async {
    final result = await CaptureRunner.offThread(job);
    _safely(
      () => _update(
        id,
        (c) => c.copyWith(requestBody: result.body),
        secrets: result.secrets,
      ),
    );
  }

  void _cancelled(int id) => _update(
    id,
    (c) => c.phase == CallPhase.done || c.phase == CallPhase.failed
        ? c
        : c.copyWith(cancelled: true),
  );

  void _failed(int id, Object error, Duration elapsed) {
    final scrubber = redactor.scrubber();
    _update(
      id,
      (c) => c.copyWith(
        phase: CallPhase.failed,
        cancelled:
            error is DioException && error.type == DioExceptionType.cancel
            ? true
            : null,
        duration: elapsed,
        errorType: _errorType(error),
        error: _errorText(error, scrubber),
      ),
      secrets: scrubber.secrets,
    );
  }

  void _answered(
    int id,
    ResponseBody response,
    Stopwatch watch,
    Future<void>? cancelFuture,
  ) {
    final type = _header(response.headers, Headers.contentTypeHeader);
    final scrubber = redactor.scrubber();
    final headers = scrubber.headers(response.headers);
    _update(
      id,
      (c) => c.copyWith(
        phase: CallPhase.receiving,
        status: response.statusCode,
        statusMessage: response.statusMessage,
        responseHeaders: headers,
        timeToHeaders: watch.elapsed,
      ),
      secrets: scrubber.secrets,
    );
    final tap = ResponseTap(
      upstream: response.stream,
      maxParseBytes: maxParseBytes,
      unlistenedTimeout: unlistenedBodyTimeout,
      keepBytes: !ContentType.isBinary(type),
      onEnd: (end) {
        _unwatch(cancelFuture, id);
        _safely(() => _bodyEnded(id, end, type, watch.elapsed));
      },
    );
    if (cancelFuture != null) {
      _watchCancel(cancelFuture, id, () {
        _cancelled(id);
        tap.abort();
      });
    }
    // The same response object goes on to Dio (its close hook is private and
    // has to stay with it); only the stream is listened to on the way.
    response.stream = tap.stream;
  }

  void _bodyEnded(int id, TapEnd end, String? type, Duration elapsed) {
    final job = CaptureJob(
      redactor: redactor,
      side: BodySide.response,
      totalBytes: end.total,
      maxBodyChars: maxBodyChars,
      bytes: end.bytes,
      contentType: type,
      captured: !ContentType.isBinary(type),
      complete: end.error == null && !end.aborted,
    );
    final scrubber = redactor.scrubber();
    final error = end.error;
    _update(
      id,
      (c) => c.copyWith(
        phase: error == null ? CallPhase.done : CallPhase.failed,
        bodyAborted: end.aborted ? true : null,
        duration: elapsed,
        errorType: error == null ? null : _errorType(error),
        error: error == null ? null : _errorText(error, scrubber),
      ),
      secrets: scrubber.secrets,
    );
    if (CaptureRunner.isHeavy(job)) {
      store.track(_captureResponse(id, job));
    } else {
      _finishBody(id, CaptureRunner.inline(job));
    }
  }

  Future<void> _captureResponse(int id, CaptureJob job) async {
    final result = await CaptureRunner.offThread(job);
    _safely(() => _finishBody(id, result));
  }

  void _finishBody(int id, CaptureResult result) => _update(
    id,
    (c) => c.copyWith(responseBody: result.body),
    secrets: result.secrets,
  );

  // ---------------------------------------------------------------- errors

  static String _errorType(Object error) =>
      error is DioException ? error.type.name : error.runtimeType.toString();

  String _errorText(Object error, Scrubber scrubber) {
    var raw = error.toString();
    if (error is DioException) {
      // Dio's sentence, and the underlying error it often leaves out.
      final message = error.message;
      final cause = error.error?.toString();
      final parts = [
        ?message,
        if (cause != null && !(message ?? '').contains(cause)) cause,
      ];
      if (parts.isNotEmpty) {
        raw = parts.join('\n');
      }
    }
    final clean = scrubber.text(raw);
    return clean.length <= 2000 ? clean : clean.substring(0, 2000);
  }
}
