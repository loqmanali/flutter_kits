import 'dart:convert';

import '../domain/body_kind.dart';
import '../domain/captured_body.dart';
import '../domain/log_entry.dart';
import '../redaction/secret_masks.dart';

/// A call as a curl command a backend developer can run.
abstract final class CurlCommand {
  static String _quote(String s) => "'${s.replaceAll("'", "'\\''")}'";

  /// The command for [c]. Masked values stay masked (the first line of the
  /// result says so) unless [secrets] (mask to raw value, from the store) is
  /// given: the raw values are then put in *before* quoting, so a password
  /// with `'`, `"` or `\` still gives a command that runs.
  static String of(ApiCall c, {Map<String, String> secrets = const {}}) {
    String raw(String text) => SecretMasks.reveal(text, secrets);
    final lines = <String>['curl -X ${c.method} ${_quote(raw(c.url))}'];
    var compressed = false;
    for (final h in c.requestHeaders) {
      final name = h.name.toLowerCase();
      if (name == 'content-length') {
        continue;
      }
      if (name == 'accept-encoding') {
        compressed = true;
        continue;
      }
      lines.add('-H ${_quote(raw('${h.name}: ${h.value}'))}');
    }
    if (compressed) {
      lines.add('--compressed');
    }
    final body = c.requestBody;
    if (body != null && body.text.isNotEmpty && body.kind != BodyKind.form) {
      lines.add('--data-raw ${_quote(_data(body, secrets))}');
    }
    final command = lines.join(' \\\n  ');
    return command.contains('«redacted')
        ? '# Replace the masked values («redacted …») before running.\n'
              '$command'
        : command;
  }

  static String _data(CapturedBody body, Map<String, String> secrets) {
    final json = body.kind == BodyKind.json;
    // Inside a JSON string a raw value is written escaped.
    final text = SecretMasks.reveal(body.text, {
      for (final e in secrets.entries)
        e.key: json ? _jsonEscaped(e.value) : e.value,
    });
    if (!json || body.truncated) {
      return text;
    }
    try {
      return jsonEncode(jsonDecode(text));
    } on FormatException {
      return text;
    }
  }

  static String _jsonEscaped(String raw) {
    final quoted = jsonEncode(raw);
    return quoted.substring(1, quoted.length - 1);
  }
}
