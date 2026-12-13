/// Date maths shared by the calendar widgets.
///
/// Everything here works on whole calendar days. A `DateTime` that carries a
/// time of day is truncated first — a range built from `10:00 today` used to
/// match no cell at all, because the grid's cells sit at midnight.
class CalendarDateUtils {
  CalendarDateUtils._();

  /// [date] with the time of day removed.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Whether [a] and [b] fall on the same calendar day. Null-safe: a null
  /// operand is never the same day as anything.
  static bool isSameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  /// Whether [date] may be picked.
  ///
  /// Today is always selectable; [allowPastDates] and [allowFutureDates] gate
  /// everything on either side of it.
  static bool isDateSelectable(
    DateTime date, {
    bool allowPastDates = false,
    bool allowFutureDates = false,
    DateTime? today,
  }) {
    if (allowPastDates && allowFutureDates) return true;

    final start = dateOnly(today ?? DateTime.now());
    final checkDate = dateOnly(date);

    if (checkDate.isAtSameMomentAs(start)) return true;
    if (checkDate.isBefore(start)) return allowPastDates;
    return allowFutureDates;
  }

  /// Number of days in [date]'s month.
  static int getDaysInMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0).day;

  /// How many trailing days of the previous month are needed to fill the first
  /// row, for a grid whose week starts on Sunday.
  static int getPreviousMonthDays(DateTime date) =>
      DateTime(date.year, date.month, 1).weekday % 7;
}
