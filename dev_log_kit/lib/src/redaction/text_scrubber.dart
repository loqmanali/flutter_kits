import 'dart:convert';

import 'key_classifier.dart';
import 'scrubber.dart';
import 'sensitivity.dart';

/// Hides credentials in free text: links, `Bearer` values, JWTs and any
/// `name: value`, `name=value` or `"name": value` pair whose name is
/// sensitive. A value may be a quoted string, a bare word, or a whole
/// object or array (blanked); escaped JSON inside a string is understood.
final class TextScrubber {
  /// Creates a text scrubber on [scrubber].
  const TextScrubber(this.scrubber);

  /// The pass that collects the raw values.
  final Scrubber scrubber;

  static final _urlInText = RegExp(r'''https?://[^\s"'<>\\)\]]+''');
  static final _scheme = RegExp(
    r'\b(Bearer|Basic)\s+([A-Za-z0-9._~+/=-]{8,})',
    caseSensitive: false,
  );
  static final _jwtInText = RegExp(
    r'\beyJ[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]*',
  );
  static final _tokenShape = RegExp(r'[0-9._~+/=-]');
  // Brackets and percent signs belong to a name: `user[pin]`, `a%5Bpin%5D`.
  static final _head = RegExp(
    r'''(?<![\w.\-$])(\\*["']?)([A-Za-z_$][\w.\-$\[\]%]{0,79})\1(\s*[:=]\s*)''',
  );
  static final _schemeAndValue = RegExp(r'''[A-Za-z-]+[ \t]+[^\s,;"'}\]«]+''');
  static final _lineEnd = RegExp(r'[\r\n]');
  static final _bareEnd = RegExp(r'''[\s,;&"'<>)\]}]''');
  static const _keywords = {'true', 'false', 'null', 'bearer', 'basic'};
  static const _maxNested = 256 * 1024;

  /// [input] with its credentials hidden.
  String scrub(String input) {
    var out = input;
    if (out.contains('://')) {
      out = out.replaceAllMapped(_urlInText, (m) => scrubber.url(m[0]!));
    }
    if (out.contains(' ')) {
      out = out.replaceAllMapped(_scheme, _schemeValue);
    }
    if (out.contains('eyJ')) {
      out = out.replaceAllMapped(_jwtInText, (m) => scrubber.token(m[0]!));
    }
    return _pairs(out);
  }

  String _schemeValue(Match m) {
    final value = m[2]!;
    final basic = m[1]!.toLowerCase() == 'basic';
    // "Basic information" is prose; a Basic credential is base64 of
    // `user:password`, a Bearer value has a digit or a separator in it.
    if (basic ? !_isBasicCredential(value) : !_tokenShape.hasMatch(value)) {
      return m[0]!;
    }
    return '${m[1]} ${scrubber.token(value)}';
  }

  static bool _isBasicCredential(String value) {
    try {
      return utf8
          .decode(base64.decode(base64.normalize(value)), allowMalformed: true)
          .contains(':');
    } on FormatException {
      return false;
    }
  }

  String _pairs(String text) {
    final out = StringBuffer();
    var done = 0;
    for (final m in _head.allMatches(text)) {
      if (m.start < done) {
        continue;
      }
      final name = KeyClassifier.unescape(m[2]!);
      final how = scrubber.classify(name);
      if (how == Sensitivity.none) {
        continue;
      }
      final valueStart = m.end;
      final span = _value(
        text,
        valueStart,
        m[1]!,
        KeyClassifier.normalize(name),
      );
      if (span == null) {
        continue;
      }
      final raw = text.substring(span.start, span.end);
      if (raw.isEmpty || _keywords.contains(raw.toLowerCase())) {
        continue;
      }
      out
        ..write(text.substring(done, span.start))
        ..write(scrubber.hide(how, raw));
      done = span.end;
    }
    if (done == 0) {
      return text;
    }
    return (out..write(text.substring(done))).toString();
  }

  /// The extent of the value at [from]: inside its quotes when it is quoted,
  /// up to the matching bracket for an object or array, else up to the next
  /// delimiter. An unquoted `Authorization` keeps its scheme and credential
  /// together, an unquoted cookie runs to the end of its line. Null for a
  /// value that is already masked.
  ({int start, int end})? _value(
    String text,
    int from,
    String keyQuote,
    String name,
  ) {
    final cookie = name == 'cookie' || name == 'setcookie';
    if (from >= text.length || (!cookie && text.startsWith('«', from))) {
      return null;
    }
    final c = text[from];
    final quote = keyQuote.isNotEmpty && text.startsWith(keyQuote, from)
        ? keyQuote
        : (c == '"' || c == "'" ? c : '');
    if (quote.isNotEmpty) {
      final start = from + quote.length;
      final close = _closing(text, start, quote);
      return (start: start, end: close);
    }
    if (c == '{' || c == '[') {
      return (start: from, end: _matching(text, from));
    }
    if (cookie) {
      final end = text.indexOf(_lineEnd, from);
      return (start: from, end: end < 0 ? text.length : end);
    }
    if (name.endsWith('authorization')) {
      final both = _schemeAndValue.matchAsPrefix(text, from);
      if (both != null) {
        return (start: from, end: both.end);
      }
    }
    final stop = text.indexOf(_bareEnd, from);
    return (start: from, end: stop < 0 ? text.length : stop);
  }

  /// Index of the [quote] that closes a string starting at [from], or the
  /// end of [text].
  static int _closing(String text, int from, String quote) {
    var i = from;
    while (true) {
      final at = text.indexOf(quote, i);
      if (at < 0) {
        return text.length;
      }
      if (quote.length > 1 || !_escaped(text, at)) {
        return at;
      }
      i = at + 1;
    }
  }

  static bool _escaped(String text, int at) {
    var slashes = 0;
    while (at - 1 - slashes >= 0 && text[at - 1 - slashes] == r'\') {
      slashes++;
    }
    return slashes.isOdd;
  }

  /// One past the bracket closing the one at [from]; the end of [text] when
  /// it never closes (everything after it is then blanked, the safe side).
  static int _matching(String text, int from) {
    final limit = from + _maxNested < text.length
        ? from + _maxNested
        : text.length;
    var depth = 0;
    String? inString;
    for (var i = from; i < limit; i++) {
      final c = text[i];
      if (inString != null) {
        if (c == inString && !_escaped(text, i)) {
          inString = null;
        }
      } else if (c == '"' || c == "'") {
        inString = c;
      } else if (c == '{' || c == '[') {
        depth++;
      } else if ((c == '}' || c == ']') && --depth == 0) {
        return i + 1;
      }
    }
    return text.length;
  }
}
