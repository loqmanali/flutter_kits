import 'package:material_ui/material_ui.dart';

import '../theme/dev_log_code_colors.dart';

/// The colours of one line of indented JSON (its indent already taken off).
abstract final class DevLogJsonSpans {
  static final _pair = RegExp(r'^("(?:[^"\\]|\\.)*")(: )(.*)$');

  static List<TextSpan> of(String line, DevLogCodeColors colors) {
    final pair = _pair.firstMatch(line);
    var value = pair?.group(3) ?? line;
    final comma = value.endsWith(',');
    if (comma) {
      value = value.substring(0, value.length - 1);
    }
    TextSpan span(String text, Color color, {bool bold = false}) => TextSpan(
      text: text,
      style: TextStyle(color: color, fontWeight: bold ? FontWeight.w700 : null),
    );
    return [
      if (pair != null) ...[
        span(pair.group(1)!, colors.key, bold: true),
        span(pair.group(2)!, colors.punctuation),
      ],
      span(value, _colorOf(value, colors)),
      if (comma) span(',', colors.punctuation),
    ];
  }

  static final _structure = RegExp(r'^[\[\]{}… ]*$');
  static final _literal = RegExp(r'^(-?\d[\d.eE+-]*|true|false|null)$');

  static Color _colorOf(String value, DevLogCodeColors colors) {
    if (value.contains('«redacted')) {
      return colors.masked;
    }
    if (value.startsWith('"')) {
      return colors.string;
    }
    if (_structure.hasMatch(value)) {
      return colors.punctuation;
    }
    return _literal.hasMatch(value) ? colors.number : colors.ink;
  }
}
