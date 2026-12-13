import 'dart:convert';

import 'package:logging_kit/src/app_logger.dart';
import 'package:logging_kit/src/http/http_log_policy.dart';
import 'package:logging_kit/src/http/http_log_record.dart';

// toEncodable: a logger must not throw on a DateTime or other custom value.
/// Largest String body that is redacted and logged; a bigger one is omitted.
const _maxRedactableChars = 200000;

const _jsonEncoder = JsonEncoder.withIndent('  ', _asString);

String _asString(Object? value) => value.toString();

/// Logs HTTP requests/responses/errors through [AppLogger], bounded by an
/// [HttpLogPolicy] so a large or fast API can never flood the UI isolate
/// with thousands of print lines a second.
///
/// One summary line is always emitted (headers are never printed — they're
/// the main source of noise and rarely useful once redacted). The body is
/// printed per [HttpLogPolicy.bodies], pretty-printed when it's JSON,
/// redacted in full and only then truncated by char count and line count.
final class HttpLogger {
  HttpLogger._();

  /// Logs an outgoing request. Call before the request is sent.
  static void logRequest(
    HttpLogRequest request, {
    HttpLogPolicy policy = const HttpLogPolicy(),
  }) {
    if (!policy.enabled) return;
    AppLogger.debug('→ ${request.method} ${_pathOf(request.uri, policy)}');
    _logBody(request.body, policy, isError: false, level: AppLogLevel.debug);
  }

  /// Logs a response that came back (regardless of status code — use
  /// [logError] for a thrown/network-level failure).
  static void logResponse(
    HttpLogResponse response, {
    HttpLogPolicy policy = const HttpLogPolicy(),
  }) {
    if (!policy.enabled) return;
    final size = _sizeSuffix(response.body);
    AppLogger.debug(
      '← ${response.statusCode ?? '-'} ${response.method} '
      '${_pathOf(response.uri, policy)} · '
      '${response.duration.inMilliseconds}ms$size',
    );
    _logBody(response.body, policy, isError: false, level: AppLogLevel.debug);
  }

  /// Logs a failed request (network error, timeout, thrown exception).
  static void logError(
    HttpLogError error, {
    HttpLogPolicy policy = const HttpLogPolicy(),
  }) {
    if (!policy.enabled) return;
    AppLogger.error(
      '✗ ${error.statusCode ?? '-'} ${error.method} '
      '${_pathOf(error.uri, policy)} · ${error.duration.inMilliseconds}ms',
      error.cause,
      error.stackTrace,
    );
    _logBody(error.body, policy, isError: true, level: AppLogLevel.error);
  }

  static void _logBody(
    Object? body,
    HttpLogPolicy policy, {
    required bool isError,
    required AppLogLevel level,
  }) {
    if (body == null) return;
    final shouldLog =
        policy.bodies == HttpLogBodies.always ||
        (isError && policy.bodies == HttpLogBodies.onError);
    if (!shouldLog) return;

    final formatted = formatHttpBody(body, policy);
    if (formatted.isEmpty) return;
    if (level == AppLogLevel.error) {
      AppLogger.error(formatted);
    } else {
      AppLogger.debug(formatted);
    }
  }

  static String _pathOf(Uri uri, HttpLogPolicy policy) {
    final path = uri.path.isEmpty ? '/' : uri.path;
    if (uri.query.isEmpty) return path;
    return '$path?${redactQueryString(uri.query, policy.redactKeys)}';
  }

  /// Empty when the size cannot be measured: logging must never throw.
  static String _sizeSuffix(Object? body) {
    if (body == null) return '';
    final int bytes;
    try {
      bytes = utf8.encode(body is String ? body : jsonEncode(body)).length;
    } catch (_) {
      return '';
    }
    final kb = bytes / 1024;
    return kb < 0.1 ? ' · ${bytes}B' : ' · ${kb.toStringAsFixed(1)}KB';
  }
}

/// Formats [body] for logging: redacts [HttpLogPolicy.redactKeys] in the
/// whole body first, and only then truncates, so a cut can never expose a
/// secret.
///
/// A Map/List is pretty-printed and capped to [HttpLogPolicy.maxBodyLines]
/// lines. Anything else is read as text (JSON text is parsed and redacted by
/// key, other text by `key=value` / `key: value` patterns), capped to
/// [HttpLogPolicy.maxBodyChars] and then by lines. Text too large to redact is
/// omitted.
///
/// Exposed (not just used internally) so callers/tests can preview exactly
/// what will be printed.
String formatHttpBody(Object? body, HttpLogPolicy policy) {
  if (body == null) return '';

  // An already-decoded body (Dio hands JSON over as a Map/List) is not cut by
  // chars: that would leave one raw line, which iOS truncates at about 1KB.
  if (body is Map || body is List) {
    final redacted = redactHttpValue(body, policy.redactKeys);
    return _capLines(_jsonEncoder.convert(redacted), policy);
  }

  final raw = body is String ? body : _tryEncode(body);
  if (raw.length > _maxRedactableChars) {
    return '(body omitted: ${raw.length} chars, too large to redact)';
  }

  final decoded = _tryDecode(raw);
  final text = decoded is Map || decoded is List
      ? _jsonEncoder.convert(redactHttpValue(decoded, policy.redactKeys))
      : _redactText(raw, policy.redactKeys);

  if (text.length <= policy.maxBodyChars) return _capLines(text, policy);
  return _capLines('${text.substring(0, policy.maxBodyChars)}…', policy);
}

/// Redacts text that is not valid JSON: form-encoded pairs, then anything that
/// reads as `key=value` or `key: value` for a key in [redactKeys].
///
/// An unquoted value is taken up to `&` or the end of the line, which hides
/// more than needed rather than less.
///
/// ponytail: a pattern, not a parser. XML elements, multipart parts and a
/// value on a later line than its key are not recognised.
String _redactText(String text, Set<String> redactKeys) {
  if (redactKeys.isEmpty) return text;
  final form = _looksFormEncoded(text)
      ? redactQueryString(text, redactKeys)
      : text;
  final keys = redactKeys.map(RegExp.escape).join('|');
  final pattern = RegExp(
    '(?<![A-Za-z0-9_-])' // `statusCode` and `error_code` are not `code`
    '((?:$keys)(?![A-Za-z0-9_-])'
    r'''[\\"'\]]*[ \t]*[=:][ \t]*)'''
    r'''("[^"\\]*(?:\\.[^"\\]*)*"?|'[^'\\]*(?:\\.[^'\\]*)*'?|[^&\r\n]+)''',
    caseSensitive: false,
  );
  return form.replaceAllMapped(pattern, (match) {
    final value = match[2]!;
    final quote = value.startsWith('"') || value.startsWith("'")
        ? value[0]
        : '';
    return '${match[1]}$quote***$quote';
  });
}

String _capLines(String text, HttpLogPolicy policy) {
  final lines = text.split('\n');
  if (lines.length <= policy.maxBodyLines) return text;

  final shown = lines.take(policy.maxBodyLines).join('\n');
  final more = lines.length - policy.maxBodyLines;
  return '$shown\n… $more more lines not printed';
}

/// Redacts [value] recursively: any Map key in [redactKeys] (matched
/// case-insensitively) has its value replaced with `'***'`; List elements
/// and nested Maps are walked at any depth; a form-encoded/query String
/// (`a=1&password=secret`) has matching keys redacted too.
Object? redactHttpValue(Object? value, Set<String> redactKeys) {
  if (value is Map) {
    return value.map((key, v) {
      if (redactKeys.contains(key.toString().toLowerCase())) {
        return MapEntry(key, '***');
      }
      return MapEntry(key, redactHttpValue(v, redactKeys));
    });
  }
  if (value is List) {
    return value.map((e) => redactHttpValue(e, redactKeys)).toList();
  }
  if (value is String && _looksFormEncoded(value)) {
    return redactQueryString(value, redactKeys);
  }
  return value;
}

/// Redacts a query/form-encoded string (`a=1&password=secret`): each
/// `key=value` pair whose (URL-decoded) key is in [redactKeys] has its
/// value replaced with `***`.
String redactQueryString(String query, Set<String> redactKeys) {
  return query
      .split('&')
      .map((pair) {
        final i = pair.indexOf('=');
        if (i == -1) return pair;
        final rawKey = pair.substring(0, i);
        final String key;
        try {
          key = Uri.decodeQueryComponent(rawKey).toLowerCase();
        } on ArgumentError {
          return pair; // not a form key (e.g. HTML text); never throw
        } on FormatException {
          return pair;
        }
        if (redactKeys.contains(key)) return '$rawKey=***';
        return pair;
      })
      .join('&');
}

bool _looksFormEncoded(String s) =>
    s.isNotEmpty && s.contains('=') && !s.startsWith('{') && !s.startsWith('[');

String _tryEncode(Object? value) {
  try {
    return jsonEncode(value);
  } catch (_) {
    return value.toString();
  }
}

Object? _tryDecode(String s) {
  try {
    return jsonDecode(s);
  } catch (_) {
    return null;
  }
}
