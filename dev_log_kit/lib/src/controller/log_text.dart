import '../domain/body_kind.dart';
import '../domain/call_phase.dart';
import '../domain/captured_body.dart';
import '../domain/dev_event_kind.dart';
import '../domain/header_line.dart';
import '../domain/log_entry.dart';
import 'log_format.dart';

/// The log as text: what the screens print in their technical lines and what
/// "Share" and "Copy" hand over. Always English and left to right, whatever
/// the app's language, so the backend team reads the same file every time.
/// Credentials appear as masks; `DevLogController.entryText` swaps in the
/// raw values when the reveal switch is on.
abstract final class LogText {
  /// The short state of a call: its status code, or why there is none.
  static String status(ApiCall c) {
    if (c.status != null) {
      return '${c.status}';
    }
    if (c.cancelled) {
      return 'cancelled';
    }
    if (c.phase == CallPhase.failed) {
      return 'failed';
    }
    return '...';
  }

  /// One line per call: `POST /auth/otp/verify -> 400 (212 ms)`.
  static String callLine(ApiCall c) {
    final tail = [
      if (c.duration != null) LogFormat.duration(c.duration!),
      if (c.replay) 'replay',
    ];
    final suffix = tail.isEmpty ? '' : ' (${tail.join(', ')})';
    return '${c.method} ${c.path} -> ${status(c)}$suffix';
  }

  /// What the app made of the answer, in one line; null before it is known.
  static String? outcomeLine(ApiCall c) {
    final o = c.outcome;
    if (o == null) {
      return null;
    }
    if (o.ok) {
      return c.compatFields.isEmpty
          ? 'decoded, matches the contract'
          : 'decoded only after the app filled in: ${c.compatFields.join(', ')}';
    }
    final status = o.status == null ? '' : ' (HTTP ${o.status})';
    final message = o.message == null ? '' : ': ${o.message}';
    return '${o.type} ${o.code}$status$message';
  }

  /// `Name: value`, one header per line.
  static String headerLines(List<HeaderLine> headers) =>
      [for (final h in headers) '${h.name}: ${h.value}'].join('\n');

  static String _indent(String text) =>
      text.split('\n').map((l) => '  $l').join('\n');

  static String _headers(List<HeaderLine> headers) =>
      headers.isEmpty ? '  (none)' : _indent(headerLines(headers));

  /// The line above a body: kind, size, and whether it was cut.
  static String bodyFacts(CapturedBody b) => [
    switch (b.kind) {
      BodyKind.json => 'JSON',
      BodyKind.text => 'text',
      BodyKind.form => 'form',
      BodyKind.binary => 'binary, not captured',
    },
    if (b.contentType != null) b.contentType!,
    if (b.bytes >= 0) LogFormat.size(b.bytes),
    if (b.truncated) 'first ${LogFormat.size(b.shownBytes)} shown',
  ].join(' · ');

  static String _body(String title, CapturedBody? b) {
    if (b == null) {
      return '$title: (none)';
    }
    if (b.kind == BodyKind.binary || b.text.isEmpty) {
      return '$title: (${bodyFacts(b)})';
    }
    return '$title (${bodyFacts(b)}):\n${_indent(b.text)}';
  }

  /// Everything the log knows about one call.
  static String call(ApiCall c) {
    final b = StringBuffer()
      ..writeln('#${c.id}  ${LogFormat.stamp(c.at)}')
      ..writeln(callLine(c))
      ..writeln('URL: ${c.method} ${c.url}');
    if (c.operation != null) {
      b.writeln('Operation: ${c.operation}');
    }
    if (c.requestId != null) {
      b.writeln('X-Request-Id: ${c.requestId}');
    }
    if (c.status != null) {
      final reason = c.statusMessage == null || c.statusMessage!.isEmpty
          ? ''
          : ' ${c.statusMessage}';
      b.writeln('Status: ${c.status}$reason');
    }
    _timing(b, c);
    if (c.retriedAs != null) {
      b.writeln(
        'Token expired: the app refreshed it and sent the call again as '
        '#${c.retriedAs}.',
      );
    }
    if (c.replay) {
      b.writeln('Sent again after a token refresh.');
    }
    if (c.cancelled) {
      b.writeln('Cancelled by the app (the screen went away).');
    }
    if (c.bodyAborted) {
      b.writeln('The app stopped reading the body before its end.');
    }
    if (c.error != null) {
      b.writeln('Transport error: ${c.errorType ?? 'error'}: ${c.error}');
    }
    final outcome = outcomeLine(c);
    if (outcome != null) {
      b.writeln('App result: $outcome');
    }
    final detail = c.outcome?.detail;
    if (detail != null && detail.isNotEmpty) {
      b.writeln(_indent(detail));
    }
    b
      ..writeln('Request headers:')
      ..writeln(_headers(c.requestHeaders))
      ..writeln(_body('Request body', c.requestBody));
    if (c.status != null) {
      b
        ..writeln('Response headers:')
        ..writeln(_headers(c.responseHeaders))
        ..writeln(_body('Response body', c.responseBody));
    }
    return b.toString().trimRight();
  }

  static void _timing(StringBuffer b, ApiCall c) {
    final parts = [
      if (c.timeToHeaders != null)
        'headers after ${LogFormat.duration(c.timeToHeaders!)}',
      if (c.duration != null) 'total ${LogFormat.duration(c.duration!)}',
    ];
    if (parts.isNotEmpty) {
      b.writeln('Timing: ${parts.join(', ')}');
    }
  }

  /// The upper-case label of an event kind.
  static String eventKind(DevEventKind k) => switch (k) {
    DevEventKind.navigation => 'SCREEN',
    DevEventKind.session => 'SESSION',
    DevEventKind.bluetooth => 'BLUETOOTH',
    DevEventKind.info => 'INFO',
    DevEventKind.error => 'ERROR',
    DevEventKind.failure => 'FAILURE',
  };

  /// One event, with its detail indented under it.
  static String event(AppEvent e) {
    final times = e.repeats > 1 ? '  (x${e.repeats})' : '';
    final head =
        '#${e.id}  ${LogFormat.stamp(e.at)}\n'
        '${eventKind(e.kind)}: ${e.message}$times';
    final detail = e.detail;
    return detail == null || detail.isEmpty
        ? head
        : '$head\n${_indent(detail)}';
  }

  /// One entry of either kind.
  static String entry(LogEntry e) => switch (e) {
    ApiCall() => call(e),
    AppEvent() => event(e),
  };
}
