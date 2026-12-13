/// A long text in pieces, so a lazy list lays out only the part on screen.
abstract final class DevLogTextChunks {
  /// [text] in pieces of at most [lines] lines, and no line longer than
  /// [width] characters in one piece.
  static List<String> split(String text, {int lines = 40, int width = 4000}) {
    final out = <String>[];
    final buffer = <String>[];
    void flush() {
      if (buffer.isNotEmpty) {
        out.add(buffer.join('\n'));
        buffer.clear();
      }
    }

    for (final line in text.split('\n')) {
      if (line.length > width) {
        flush();
        for (var i = 0; i < line.length; i += width) {
          out.add(
            line.substring(
              i,
              i + width < line.length ? i + width : line.length,
            ),
          );
        }
        continue;
      }
      buffer.add(line);
      if (buffer.length >= lines) {
        flush();
      }
    }
    flush();
    return out;
  }
}
