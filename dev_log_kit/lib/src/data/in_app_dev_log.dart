import 'package:dio/dio.dart';

import '../domain/dev_call_outcome.dart';
import '../domain/dev_event_kind.dart';
import '../domain/log_entry.dart';
import '../domain/log_store.dart';
import '../redaction/redactor.dart';
import 'dev_log.dart';
import 'dev_log_hooks.dart';
import 'recording_http_adapter.dart';

/// The tester log of a build: a [DevLogStore] fed by the recording HTTP
/// adapter and by the app's own hooks. Every method swallows its own
/// exceptions: a problem in the log must never become a problem in the app
/// it watches.
final class InAppDevLog implements DevLog {
  /// Creates a log. Omitted parts get their defaults.
  InAppDevLog({
    DevLogStore? store,
    Redactor? redactor,
    DateTime Function()? clock,
    this.maxBodyChars = 128 * 1024,
    this.maxParseBytes = 1024 * 1024,
    this.unlistenedBodyTimeout = const Duration(seconds: 30),
  }) : assert(maxBodyChars > 0, 'maxBodyChars must be positive'),
       store = store ?? DevLogStore(),
       redactor = redactor ?? Redactor(),
       _clock = clock ?? DateTime.now;

  /// The entries.
  final DevLogStore store;

  /// What is masked.
  final Redactor redactor;

  /// See [RecordingHttpAdapter.maxBodyChars].
  final int maxBodyChars;

  /// See [RecordingHttpAdapter.maxParseBytes].
  final int maxParseBytes;

  /// See [RecordingHttpAdapter.unlistenedBodyTimeout].
  final Duration unlistenedBodyTimeout;

  final DateTime Function() _clock;

  // Message to the id of the error entry that carries it: the same error
  // thrown on every frame, even with others in between, is one line.
  final Map<String, int> _errorByMessage = {};

  static const _maxDetail = 6000;
  static const _maxKnownErrors = 200;

  @override
  HttpClientAdapter record(HttpClientAdapter inner) => RecordingHttpAdapter(
    inner,
    store: store,
    redactor: redactor,
    clock: _clock,
    maxBodyChars: maxBodyChars,
    maxParseBytes: maxParseBytes,
    unlistenedBodyTimeout: unlistenedBodyTimeout,
  );

  @override
  void Function() installErrorHooks() => DevLogHooks.install(this);

  void _safely(void Function() record) {
    try {
      record();
    } on Exception {
      // See the class comment.
    }
  }

  static String _cut(String text, int max) =>
      text.length <= max ? text : '${text.substring(0, max)}…';

  static List<String> _frames(StackTrace? stack, int max) {
    if (stack == null) {
      return const [];
    }
    return stack
        .toString()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .take(max)
        .toList(growable: false);
  }

  @override
  void outcome(
    DevCallOutcome outcome, {
    RequestOptions? request,
    String? operation,
  }) => _safely(() {
    final scrubber = redactor.scrubber();
    final message = outcome.message;
    final detail = outcome.detail;
    final clean = outcome.withText(
      message: message == null ? null : _cut(scrubber.text(message), 1000),
      detail: detail == null ? null : _cut(scrubber.text(detail), _maxDetail),
    );
    final id = request == null ? null : store.linkOf(request);
    if (id != null && store[id] is ApiCall) {
      store.update(
        id,
        (e) => e is ApiCall ? e.copyWith(outcome: clean) : e,
        secrets: scrubber.secrets,
      );
      return;
    }
    // Nothing crossed the wire for it (an interceptor refused it): the
    // failure gets a line of its own.
    if (clean.ok || clean.cancelled) {
      return;
    }
    final text = clean.message == null ? '' : ': ${clean.message}';
    store.add(
      (id) => AppEvent(
        id: id,
        at: _clock(),
        kind: DevEventKind.failure,
        message: '${operation ?? 'call'}: ${clean.type} ${clean.code}$text',
        detail: clean.detail,
      ),
      secrets: scrubber.secrets,
    );
  });

  @override
  void compatFix(RequestOptions request, List<String> fields) => _safely(() {
    final id = store.linkOf(request);
    if (id == null || fields.isEmpty) {
      return;
    }
    store.update(
      id,
      (e) => e is ApiCall
          ? e.copyWith(compatFields: List.unmodifiable(fields))
          : e,
    );
  });

  @override
  void uncaught(Object error, StackTrace? stack, {String? context}) =>
      _safely(() {
        final scrubber = redactor.scrubber();
        final first = _firstLine(scrubber.text(_cut('$error', _maxDetail)));
        final where = context == null || context.isEmpty
            ? ''
            : ' (${scrubber.text(context)})';
        final message = _cut('$first$where', 400);
        if (_countAgain(message)) {
          return;
        }
        final frames = _frames(stack, 24);
        final id = store.add(
          (id) => AppEvent(
            id: id,
            at: _clock(),
            kind: DevEventKind.error,
            message: message,
            detail: frames.isEmpty
                ? null
                : _cut(scrubber.text(frames.join('\n')), _maxDetail),
          ),
          secrets: scrubber.secrets,
        );
        _errorByMessage[message] = id;
      });

  /// Widget-tree dumps and other long lines after the first are dropped.
  static String _firstLine(String text) {
    for (final line in text.split('\n')) {
      if (line.trim().isNotEmpty) {
        return line.trim();
      }
    }
    return 'Error';
  }

  /// True when an error entry with this [message] is still in the log: it is
  /// counted once more instead of listed again. A quiet update, so a screen
  /// that throws on every frame is not asked to rebuild on every frame.
  bool _countAgain(String message) {
    if (_errorByMessage.length > _maxKnownErrors) {
      _errorByMessage.removeWhere((_, id) => store[id] == null);
      if (_errorByMessage.length > _maxKnownErrors) {
        _errorByMessage.clear();
      }
    }
    final id = _errorByMessage[message];
    final known = id == null ? null : store[id];
    if (id == null || known is! AppEvent || known.message != message) {
      return false;
    }
    store.update(id, (e) => e is AppEvent ? e.repeated() : e, quiet: true);
    return true;
  }

  @override
  void event(DevEventKind kind, String message, {String? detail}) =>
      _safely(() {
        final scrubber = redactor.scrubber();
        final clean = _cut(scrubber.text(message), 400);
        final last = store.last;
        // The router reports the same place more than once.
        if (kind == DevEventKind.navigation &&
            last is AppEvent &&
            last.kind == DevEventKind.navigation &&
            last.message == clean) {
          return;
        }
        store.add(
          (id) => AppEvent(
            id: id,
            at: _clock(),
            kind: kind,
            message: clean,
            detail: detail == null
                ? null
                : _cut(scrubber.text(detail), _maxDetail),
          ),
          secrets: scrubber.secrets,
        );
      });
}
