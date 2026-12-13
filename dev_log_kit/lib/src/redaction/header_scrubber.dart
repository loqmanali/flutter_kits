import '../domain/header_line.dart';
import 'key_classifier.dart';
import 'scrubber.dart';
import 'sensitivity.dart';

/// Hides credentials in headers. `Authorization` keeps its scheme word and
/// masks the rest, cookies keep their names, `Set-Cookie` keeps its
/// attributes.
final class HeaderScrubber {
  /// Creates a header scrubber on [scrubber].
  const HeaderScrubber(this.scrubber);

  /// The pass that collects the raw values.
  final Scrubber scrubber;

  /// The headers sorted by name, credential values hidden.
  List<HeaderLine> scrub(Map<String, Object?> raw) {
    final out = <HeaderLine>[];
    raw.forEach((name, value) {
      if (value == null) {
        return;
      }
      final values = value is Iterable
          ? [for (final v in value) '$v']
          : ['$value'];
      out.add((
        name: name,
        value: [for (final v in values) _value(name, v)].join(', '),
      ));
    });
    out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return out;
  }

  String _value(String name, String value) {
    final n = KeyClassifier.normalize(name);
    if (n == 'authorization' || n == 'proxyauthorization') {
      final space = value.indexOf(' ');
      if (space <= 0) {
        return scrubber.token(value);
      }
      return '${value.substring(0, space)} '
          '${scrubber.token(value.substring(space + 1))}';
    }
    if (n == 'cookie') {
      return value.split(';').map(_cookiePair).join(';');
    }
    if (n == 'setcookie') {
      final parts = value.split(';');
      return [_cookiePair(parts.first), ...parts.skip(1)].join(';');
    }
    final how = scrubber.classify(name, value: value);
    return how == Sensitivity.none
        ? scrubber.string(value)
        : scrubber.hide(how, value);
  }

  String _cookiePair(String pair) {
    final i = pair.indexOf('=');
    // A cookie without a name is the value itself.
    if (i < 0) {
      return scrubber.hide(Sensitivity.credential, pair);
    }
    final value = pair.substring(i + 1);
    final leading = value.length - value.trimLeft().length;
    return '${pair.substring(0, i + 1)}${value.substring(0, leading)}'
        '${scrubber.hide(Sensitivity.credential, value.trim())}';
  }
}
