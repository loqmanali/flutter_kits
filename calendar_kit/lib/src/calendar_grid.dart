import 'package:material_ui/material_ui.dart';

import 'calendar_date_utils.dart';
import 'calendar_localization.dart';
import 'date_selection_state.dart';
import 'day_button.dart';

/// {@template calendar_grid}
/// The month body: a Sunday-first weekday header over a 7×6 grid of
/// [DayButton]s.
///
/// The grid is always six rows, so the calendar does not change height as the
/// user pages through months. Rows are filled out with the neighbouring
/// months' days, which are drawn dimmed.
/// {@endtemplate}
class CalendarGrid extends StatelessWidget {
  /// {@macro calendar_grid}
  const CalendarGrid({
    required this.displayedMonth,
    required this.selectionState,
    required this.onDateSelected,
    this.allowPastDates = false,
    this.allowFutureDates = false,
    super.key,
  });

  /// Any date inside the month to show.
  final DateTime displayedMonth;

  /// What is currently selected.
  final DateSelectionState selectionState;

  /// Fired with the tapped day. Unselectable days do not fire.
  final ValueChanged<DateTime> onDateSelected;

  final bool allowPastDates;
  final bool allowFutureDates;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [_WeekdayHeader(), const SizedBox(height: 8), _buildDaysGrid()],
    );
  }

  Widget _buildDaysGrid() {
    final days = _calculateDaysForMonth();

    return GridView.builder(
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
      ),
      itemCount: days.length,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final day = days[index];
        final isSelectable = CalendarDateUtils.isDateSelectable(
          day.date,
          allowPastDates: allowPastDates,
          allowFutureDates: allowFutureDates,
        );
        return DayButton(
          date: day.date,
          isCurrentMonth: day.isCurrentMonth,
          isSelected: selectionState.isSelected(day.date),
          isInRange: selectionState.isInRange(day.date),
          isRangeStart: selectionState.isRangeStart(day.date),
          isRangeEnd: selectionState.isRangeEnd(day.date),
          onPressed: isSelectable ? () => onDateSelected(day.date) : null,
        );
      },
    );
  }

  /// The 42 cells of the grid: the trailing days of the previous month, this
  /// month, then as many days of the next month as it takes to fill six rows.
  List<CalendarDay> _calculateDaysForMonth() {
    final year = displayedMonth.year;
    final month = displayedMonth.month;
    final days = <CalendarDay>[];

    final leading = CalendarDateUtils.getPreviousMonthDays(displayedMonth);
    final previousMonth = DateTime(year, month - 1);
    final daysInPreviousMonth = CalendarDateUtils.getDaysInMonth(previousMonth);
    for (var i = 0; i < leading; i++) {
      final day = daysInPreviousMonth - leading + i + 1;
      days.add(
        CalendarDay(
          date: DateTime(previousMonth.year, previousMonth.month, day),
          isCurrentMonth: false,
        ),
      );
    }

    final daysInMonth = CalendarDateUtils.getDaysInMonth(displayedMonth);
    for (var i = 1; i <= daysInMonth; i++) {
      days.add(
        CalendarDay(date: DateTime(year, month, i), isCurrentMonth: true),
      );
    }

    final nextMonth = DateTime(year, month + 1);
    for (var i = 1; days.length < 42; i++) {
      days.add(
        CalendarDay(
          date: DateTime(nextMonth.year, nextMonth.month, i),
          isCurrentMonth: false,
        ),
      );
    }

    return days;
  }
}

/// One cell of a [CalendarGrid].
class CalendarDay {
  const CalendarDay({required this.date, required this.isCurrentMonth});

  final DateTime date;

  /// False for the days borrowed from the months either side.
  final bool isCurrentMonth;
}

/// The Sunday-first weekday captions.
///
/// Each caption is an [Expanded] cell so the seven labels line up with the
/// seven grid columns underneath. They used to be fixed 38px boxes, which only
/// lined up at one screen width.
class _WeekdayHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final day in shortWeekdayNames(context))
            Expanded(
              child: Text(day, style: style, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}
