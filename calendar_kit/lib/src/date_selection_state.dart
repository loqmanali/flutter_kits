import 'calendar_date_utils.dart';
import 'date_picker_type.dart';

/// {@template date_selection_state}
/// What the calendar currently has selected: one date, or the two ends of a
/// range, depending on [pickerType].
///
/// Every comparison is by calendar day, so a value carrying a time of day still
/// matches the midnight cells the grid is built from.
/// {@endtemplate}
class DateSelectionState {
  /// {@macro date_selection_state}
  const DateSelectionState({
    this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
    this.pickerType = DatePickerType.single,
  });

  final DateTime? selectedDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final DatePickerType pickerType;

  /// A copy with the given fields replaced.
  ///
  /// Following the usual `copyWith` convention, passing null **keeps** the
  /// current value — it does not clear it. To drop a range end, build a new
  /// [DateSelectionState] (or use [startingRange]); `copyWith(rangeEnd: null)`
  /// leaves the old end in place, which is what stopped a second range from
  /// ever being selected.
  DateSelectionState copyWith({
    DateTime? selectedDate,
    DateTime? rangeStart,
    DateTime? rangeEnd,
    DatePickerType? pickerType,
  }) {
    return DateSelectionState(
      selectedDate: selectedDate ?? this.selectedDate,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      pickerType: pickerType ?? this.pickerType,
    );
  }

  /// A copy that opens a fresh range at [date] — start set, end cleared.
  DateSelectionState startingRange(DateTime date) => DateSelectionState(
    selectedDate: selectedDate,
    rangeStart: date,
    pickerType: pickerType,
  );

  /// Whether [date] is the single selection. Always false in range mode, where
  /// the ends are reported by [isRangeStart] / [isRangeEnd] instead.
  bool isSelected(DateTime date) =>
      pickerType == DatePickerType.single &&
      CalendarDateUtils.isSameDay(selectedDate, date);

  /// Whether [date] lies strictly between the two ends of a complete range.
  bool isInRange(DateTime date) {
    final start = rangeStart;
    final end = rangeEnd;
    if (start == null || end == null) return false;
    final day = CalendarDateUtils.dateOnly(date);
    return day.isAfter(CalendarDateUtils.dateOnly(start)) &&
        day.isBefore(CalendarDateUtils.dateOnly(end));
  }

  /// Whether [date] is the first day of the range.
  bool isRangeStart(DateTime date) =>
      CalendarDateUtils.isSameDay(rangeStart, date);

  /// Whether [date] is the last day of the range.
  bool isRangeEnd(DateTime date) => CalendarDateUtils.isSameDay(rangeEnd, date);
}
