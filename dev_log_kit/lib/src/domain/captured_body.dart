import 'body_kind.dart';

/// A request or response body as the log keeps it. Credentials inside
/// [text] are masked; the raw values live in the store, per entry.
final class CapturedBody {
  /// Creates a captured body.
  const CapturedBody({
    required this.kind,
    required this.text,
    required this.bytes,
    this.contentType,
    this.truncated = false,
    this.shownBytes = 0,
  });

  /// How [text] is to be read.
  final BodyKind kind;

  /// Masked text; empty for [BodyKind.binary].
  final String text;

  /// Size on the wire in bytes, or -1 when unknown.
  final int bytes;

  /// The `Content-Type` as sent, when there was one.
  final String? contentType;

  /// True when [text] is only the first part of the body.
  final bool truncated;

  /// Size of [text] in UTF-8 bytes (not characters), for "first 128 kB shown".
  final int shownBytes;

  /// Roughly how many characters this body keeps in memory.
  int get weight => text.length;
}
