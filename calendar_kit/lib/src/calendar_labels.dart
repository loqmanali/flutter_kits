/// The handful of strings the calendar cannot derive from the locale.
///
/// Weekday and month names come from `intl` using the ambient [Locale], so only
/// this copy needs supplying. Defaults are English; pass a translated instance
/// to localize.
///
/// ```dart
/// CustomDatePicker(
///   labels: CalendarLabels(today: 'اليوم', tomorrow: 'غدًا', nextWeek: 'الأسبوع القادم'),
/// )
/// ```
class CalendarLabels {
  const CalendarLabels({
    this.today = 'Today',
    this.tomorrow = 'Tomorrow',
    this.nextWeek = 'Next week',
    this.chooseBestDate = 'Choose the best date',
    this.previousMonth = 'Previous month',
    this.nextMonth = 'Next month',
    this.selectRange = 'Select range',
  });

  /// Label of the first quick-pick chip, and the fallback text of a date field
  /// with nothing selected and no label of its own.
  final String today;
  final String tomorrow;
  final String nextWeek;

  /// Caption above the quick-pick chips.
  final String chooseBestDate;

  /// Tooltips / semantic labels of the month arrows.
  final String previousMonth;
  final String nextMonth;

  /// Placeholder for a range field with nothing picked yet.
  final String selectRange;

  CalendarLabels copyWith({
    String? today,
    String? tomorrow,
    String? nextWeek,
    String? chooseBestDate,
    String? previousMonth,
    String? nextMonth,
    String? selectRange,
  }) => CalendarLabels(
    today: today ?? this.today,
    tomorrow: tomorrow ?? this.tomorrow,
    nextWeek: nextWeek ?? this.nextWeek,
    chooseBestDate: chooseBestDate ?? this.chooseBestDate,
    previousMonth: previousMonth ?? this.previousMonth,
    nextMonth: nextMonth ?? this.nextMonth,
    selectRange: selectRange ?? this.selectRange,
  );
}
