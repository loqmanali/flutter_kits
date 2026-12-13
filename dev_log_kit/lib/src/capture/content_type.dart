import 'dart:convert';
import 'dart:typed_data';

/// Facts read from a `Content-Type` header, and bytes decoded by them.
abstract final class ContentType {
  static final _charset = RegExp(
    r'''charset\s*=\s*["']?([A-Za-z0-9._:-]+)''',
    caseSensitive: false,
  );

  /// True for a type whose body is never captured, only counted.
  static bool isBinary(String? contentType) {
    if (contentType == null) {
      return false;
    }
    final t = contentType.toLowerCase();
    return t.startsWith('image/') ||
        t.startsWith('audio/') ||
        t.startsWith('video/') ||
        t.startsWith('font/') ||
        t.contains('octet-stream') ||
        t.contains('/pdf') ||
        t.contains('zip') ||
        t.contains('pkpass') ||
        t.contains('protobuf');
  }

  /// [bytes] as text, in the charset the type names (UTF-8 when it names
  /// none, or one this platform does not know).
  static String decode(Uint8List bytes, String? contentType) {
    final name = contentType == null
        ? null
        : _charset.firstMatch(contentType)?.group(1);
    final encoding = name == null ? null : Encoding.getByName(name);
    if (encoding == latin1) {
      return latin1.decode(bytes);
    }
    if (encoding == ascii) {
      return ascii.decode(bytes, allowInvalid: true);
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  /// The number of bytes [text] takes in UTF-8, without encoding it.
  static int utf8Length(String text) {
    var n = 0;
    for (final c in text.codeUnits) {
      if (c < 0x80) {
        n += 1;
      } else if (c < 0x800) {
        n += 2;
      } else if (c >= 0xD800 && c <= 0xDBFF) {
        n += 4;
      } else if (c < 0xDC00 || c > 0xDFFF) {
        n += 3;
      }
    }
    return n;
  }
}
