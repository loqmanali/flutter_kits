import 'key_classifier.dart';
import 'scrubber.dart';
import 'sensitivity.dart';

/// Cleans a link: no user and password, no signature or token in the query,
/// no secret path segment.
final class UrlScrubber {
  /// Creates a link scrubber on [scrubber].
  const UrlScrubber(this.scrubber);

  /// The pass that collects the raw values.
  final Scrubber scrubber;

  static final _fileName = RegExp(r'\.[A-Za-z0-9]{2,5}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final _randomLike = RegExp(r'^[A-Za-z0-9_-]{16,}$');
  static final _letter = RegExp('[A-Za-z]');
  static final _digit = RegExp('[0-9]');
  static final _separator = RegExp('[&;]');
  static final _numericCode = RegExp(r'^\d{4,}$');

  /// [raw] without what makes it a key; unchanged when it is not a link.
  String clean(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return raw;
    }
    final p = parts(uri);
    final fragment = !uri.hasFragment
        ? ''
        : '#${uri.fragment.contains('=') ? _query(uri.fragment, foreign: true) : uri.fragment}';
    final query = p.query.isEmpty ? '' : '?${p.query}';
    return '${p.origin}${p.path}$query$fragment';
  }

  /// [uri] in the three parts the log keeps, each one cleaned.
  ({String origin, String path, String query}) parts(Uri uri) {
    final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
    final origin = uri.host.isEmpty
        ? ''
        : '${uri.scheme}://$host${uri.hasPort ? ':${uri.port}' : ''}';
    final api = scrubber.redactor.apiHost;
    final foreign = api != null && uri.host.isNotEmpty && uri.host != api;
    return (
      origin: origin,
      path: _path(uri.path),
      query: _query(uri.query, foreign: foreign),
    );
  }

  bool _randomSegment(String s) =>
      _randomLike.hasMatch(s) &&
      _letter.hasMatch(s) &&
      _digit.hasMatch(s) &&
      !_uuid.hasMatch(s);

  String _path(String path) {
    final seg = path.split('/');
    for (var i = 0; i < seg.length; i++) {
      final s = seg[i];
      // Oracle Object Storage pre-authenticated request: /p/<secret>/n/...
      final preAuthenticated =
          i >= 1 &&
          seg[i - 1] == 'p' &&
          i + 1 < seg.length &&
          seg[i + 1] == 'n' &&
          s.length >= 16;
      if (preAuthenticated ||
          (_randomSegment(s) && !_fileName.hasMatch(s)) ||
          (s.length >= 64 && !_fileName.hasMatch(s))) {
        seg[i] = scrubber.token(s);
      }
    }
    return seg.join('/');
  }

  String _query(String query, {required bool foreign}) {
    if (query.isEmpty) {
      return '';
    }
    final out = StringBuffer();
    var from = 0;
    for (final sep in _separator.allMatches(query)) {
      out
        ..write(_pair(query.substring(from, sep.start), foreign: foreign))
        ..write(sep[0]);
      from = sep.end;
    }
    return (out..write(_pair(query.substring(from), foreign: foreign)))
        .toString();
  }

  /// A query name or value, decoded when it is valid UTF-8.
  static String _decoded(String rawName) {
    try {
      return Uri.decodeQueryComponent(rawName);
    } on FormatException {
      return rawName;
    }
  }

  String _pair(String pair, {required bool foreign}) {
    final i = pair.indexOf('=');
    // A bare value (`?a8Kd93jfL02kd9Fj3`) has no name to judge it by.
    if (i < 0) {
      return _randomSegment(pair) ? scrubber.token(pair) : pair;
    }
    if (i == 0 || i == pair.length - 1) {
      return pair;
    }
    final rawName = pair.substring(0, i);
    final value = pair.substring(i + 1);
    final name = _decoded(rawName);
    final n = KeyClassifier.normalize(name);
    final how = scrubber.classify(name);
    final hide =
        how != Sensitivity.none ||
        KeyClassifier.isSignedParam(name) ||
        (n == 'code' && (value.length >= 8 || _numericCode.hasMatch(value))) ||
        (foreign && value.length >= 48);
    if (!hide) {
      // A link or a pair carried inside a value (`redirect=https%3A...`):
      // when it holds a secret, the whole value goes.
      final inner = _decoded(value);
      return scrubber.text(inner) == inner
          ? pair
          : '$rawName=${scrubber.hide(Sensitivity.token, value)}';
    }
    return '$rawName=${scrubber.hide(how == Sensitivity.none ? Sensitivity.credential : how, value)}';
  }
}
