/// {@template calendar_view}
/// A particular month-year combination — the calendar's month cursor.
///
/// Stepping with [next] / [previous] instead of `DateTime(year, month ± 1)`
/// keeps December and January from silently rolling into a wrong year on the
/// way through `DateTime`'s normalisation.
/// {@endtemplate}
class CalendarView {
  /// {@macro calendar_view}
  CalendarView(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'Month must be between 1 and 12');

  /// The current month.
  factory CalendarView.now() => CalendarView.fromDateTime(DateTime.now());

  /// The month [dateTime] falls in.
  factory CalendarView.fromDateTime(DateTime dateTime) =>
      CalendarView(dateTime.year, dateTime.month);

  final int year;
  final int month;

  /// The first day of this month, as a [DateTime].
  DateTime get firstDay => DateTime(year, month);

  /// The month after this one.
  CalendarView get next =>
      month == 12 ? CalendarView(year + 1, 1) : CalendarView(year, month + 1);

  /// The month before this one.
  CalendarView get previous =>
      month == 1 ? CalendarView(year - 1, 12) : CalendarView(year, month - 1);

  /// The same month, one year on.
  CalendarView get nextYear => CalendarView(year + 1, month);

  /// The same month, one year back.
  CalendarView get previousYear => CalendarView(year - 1, month);

  /// A copy with [year] and/or [month] replaced.
  CalendarView copyWith({int? year, int? month}) =>
      CalendarView(year ?? this.year, month ?? this.month);

  @override
  String toString() => 'CalendarView($year, $month)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarView && other.year == year && other.month == month);

  @override
  int get hashCode => Object.hash(year, month);
}
