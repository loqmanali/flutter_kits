/// A body as lines that fold. It reads the indented text the log already
/// keeps, one pass and no decoding, so a body cut at its cap (no longer valid
/// JSON) folds like any other.
final class DevLogCodeDoc {
  DevLogCodeDoc._(this.lines, this.levels, this.ends, this.parents);

  /// A longer line is drawn as several, so no single row is slow to lay out.
  static const maxLine = 2000;

  final List<String> lines;

  /// How many containers are around each line.
  final List<int> levels;

  /// For a line that opens an object or a list: the index of its closing line
  /// (the line count when the text was cut before it). Otherwise -1.
  final List<int> ends;

  /// The opening line around each line, or -1.
  final List<int> parents;

  factory DevLogCodeDoc.parse(String text, {bool json = true}) {
    final lines = <String>[];
    final levels = <int>[];
    final ends = <int>[];
    final parents = <int>[];
    final open = <int>[];
    void add(String line) {
      lines.add(line);
      levels.add(open.length);
      ends.add(-1);
      parents.add(open.isEmpty ? -1 : open.last);
    }

    for (final line in text.split('\n')) {
      if (line.length > maxLine) {
        for (var i = 0; i < line.length; i += maxLine) {
          final end = i + maxLine;
          add(line.substring(i, end < line.length ? end : line.length));
        }
        continue;
      }
      final trimmed = json ? line.trimLeft() : '';
      if ((trimmed.startsWith('}') || trimmed.startsWith(']')) &&
          open.isNotEmpty) {
        final opener = open.removeLast();
        add(line);
        ends[opener] = lines.length - 1;
        parents[lines.length - 1] = opener;
        continue;
      }
      add(line);
      if (trimmed.endsWith('{') || trimmed.endsWith('[')) {
        open.add(lines.length - 1);
      }
    }
    for (final opener in open) {
      ends[opener] = lines.length;
    }
    return DevLogCodeDoc._(lines, levels, ends, parents);
  }

  bool opens(int line) => ends[line] >= 0;

  /// Folded: deeper than [depth] levels (0 is "all open"), unless the tester
  /// turned this one the other way.
  bool folded(int line, int depth, Set<int> toggled) =>
      opens(line) &&
      ((depth > 0 && levels[line] >= depth) != toggled.contains(line));

  /// The lines on show.
  List<int> visible(int depth, Set<int> toggled) {
    final out = <int>[];
    for (var i = 0; i < lines.length; i++) {
      out.add(i);
      if (folded(i, depth, toggled)) {
        i = ends[i];
      }
    }
    return out;
  }

  /// [toggled] changed so that [line] is on show.
  Set<int> reveal(int line, int depth, Set<int> toggled) {
    final out = {...toggled};
    for (var p = parents[line]; p >= 0; p = parents[p]) {
      if (folded(p, depth, out) && !out.remove(p)) {
        out.add(p);
      }
    }
    return out;
  }

  /// What stands after a folded line: `… },`.
  String foldTail(int line) =>
      ends[line] < lines.length ? ' … ${lines[ends[line]].trim()}' : ' …';
}
