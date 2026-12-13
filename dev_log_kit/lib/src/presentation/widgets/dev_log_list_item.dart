import '../controller_exports.dart';

/// One line of the list: an entry, or the header of the day or minute that
/// the entries after it belong to.
class DevLogListItem {
  const DevLogListItem._({this.entry, this.header, this.isDay = false});

  /// The entry, or null for a header.
  final LogEntry? entry;

  /// The header's moment, or null for an entry.
  final DateTime? header;

  /// A day header (otherwise a minute header).
  final bool isDay;

  /// [entries] (newest first) with a minute header where the minute changes,
  /// and a day header above it where the day changes.
  static List<DevLogListItem> group(List<LogEntry> entries) {
    final out = <DevLogListItem>[];
    DateTime? last;
    for (final e in entries) {
      final at = e.at;
      final newDay =
          last == null ||
          last.year != at.year ||
          last.month != at.month ||
          last.day != at.day;
      if (newDay || last.hour != at.hour || last.minute != at.minute) {
        if (newDay) {
          out.add(DevLogListItem._(header: at, isDay: true));
        }
        out.add(DevLogListItem._(header: at));
      }
      last = at;
      out.add(DevLogListItem._(entry: e));
    }
    return out;
  }
}
