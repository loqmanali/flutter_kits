/// Small formatters shared by every place that prints the log: times,
/// durations, sizes. English digits, left to right.
abstract final class LogFormat {
  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _three(int n) => n.toString().padLeft(3, '0');

  /// `14:03:22.118`
  static String time(DateTime t) =>
      '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}.${_three(t.millisecond)}';

  /// `2026-12-08 14:03:22.118 +03:00`
  static String stamp(DateTime t) {
    final o = t.timeZoneOffset;
    final sign = o.isNegative ? '-' : '+';
    final zone =
        '$sign${_two(o.inHours.abs())}:${_two(o.inMinutes.abs().remainder(60))}';
    return '${t.year}-${_two(t.month)}-${_two(t.day)} ${time(t)} $zone';
  }

  /// `20261208-140322`, for a file name.
  static String fileStamp(DateTime t) =>
      '${t.year}${_two(t.month)}${_two(t.day)}-'
      '${_two(t.hour)}${_two(t.minute)}${_two(t.second)}';

  /// [text] as one left-to-right unit inside a sentence of any direction.
  /// Without it an Arabic sentence shows `2.41 s` as `s 2.41`.
  static String isolate(String text) => '\u2066$text\u2069';

  /// `184 ms`, `2.41 s`
  static String duration(Duration d) => d.inMilliseconds < 1000
      ? '${d.inMilliseconds} ms'
      : '${(d.inMilliseconds / 1000).toStringAsFixed(2)} s';

  /// `812 B`, `4.2 kB`, `1.3 MB`; `?` when unknown (negative).
  static String size(int bytes) {
    if (bytes < 0) {
      return '?';
    }
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} kB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
