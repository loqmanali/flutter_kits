import 'package:material_ui/material_ui.dart';

import 'calendar_date_utils.dart';
import 'calendar_grid.dart';
import 'calendar_header.dart';
import 'calendar_labels.dart';
import 'calendar_view.dart';
import 'date_picker_type.dart';
import 'date_selection_state.dart';

/// {@template custom_date_picker}
/// A month calendar that picks a single date or a date range.
///
/// It opens on the month of [initialDate] / [initialDateRange] — not always on
/// today — and reports through [onDateSelected] (single mode) or
/// [onDateRangeSelected], which fires once the second end of a range is
/// chosen.
///
/// ```dart
/// CustomDatePicker(
///   pickerType: DatePickerType.range,
///   allowPastDates: true,
///   onDateRangeSelected: (range) => print('${range.start} → ${range.end}'),
/// )
/// ```
/// {@endtemplate}
class CustomDatePicker extends StatefulWidget {
  /// {@macro custom_date_picker}
  const CustomDatePicker({
    this.pickerType = DatePickerType.single,
    this.onDateSelected,
    this.onDateRangeSelected,
    this.initialDate,
    this.initialDateRange,
    this.allowPastDates = false,
    this.allowFutureDates = true,
    this.labels = const CalendarLabels(),
    this.showQuickPicks = false,
    this.maxWidth = 360,
    super.key,
  });

  /// Fired on every tap in [DatePickerType.single] mode.
  final ValueChanged<DateTime>? onDateSelected;

  /// Fired when a range is completed by its second tap.
  final ValueChanged<DateTimeRange>? onDateRangeSelected;

  final DateTime? initialDate;
  final DateTimeRange? initialDateRange;
  final DatePickerType pickerType;
  final bool allowPastDates;
  final bool allowFutureDates;
  final CalendarLabels labels;

  /// Whether the header offers the today / tomorrow / next-week chips.
  final bool showQuickPicks;

  /// Widest the calendar will draw itself.
  ///
  /// The grid's cells are square, so its height is its width divided by seven,
  /// six rows over — an uncapped calendar handed a tablet-width parent grew
  /// taller than the screen and overflowed. Raise it for a deliberately large
  /// calendar; the height follows.
  final double maxWidth;

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late CalendarView _view;
  late DateSelectionState _selectionState;

  @override
  void initState() {
    super.initState();
    // Opening on the current month while showing a selection from another one
    // meant the picker came up with nothing highlighted.
    _view = CalendarView.fromDateTime(
      widget.initialDate ?? widget.initialDateRange?.start ?? DateTime.now(),
    );
    _selectionState = DateSelectionState(
      pickerType: widget.pickerType,
      selectedDate: widget.initialDate,
      rangeStart: widget.initialDateRange?.start,
      rangeEnd: widget.initialDateRange?.end,
    );
  }

  void _handleDateSelection(DateTime date) {
    if (!CalendarDateUtils.isDateSelectable(
      date,
      allowPastDates: widget.allowPastDates,
      allowFutureDates: widget.allowFutureDates,
    )) {
      return;
    }

    final day = CalendarDateUtils.dateOnly(date);

    if (_selectionState.pickerType == DatePickerType.single) {
      setState(() {
        _selectionState = _selectionState.copyWith(selectedDate: day);
        // A tap on a day outside the month on screen brings that month into
        // view, instead of selecting a date the user can no longer see.
        _view = CalendarView.fromDateTime(day);
      });
      widget.onDateSelected?.call(day);
      return;
    }

    final start = _selectionState.rangeStart;
    final isStartingOver = start == null || _selectionState.rangeEnd != null;

    if (isStartingOver) {
      // `copyWith(rangeEnd: null)` keeps the old end, so a second range could
      // never be started: every later tap landed in this branch with a stale
      // end still set. Build the fresh state explicitly instead.
      setState(() {
        _selectionState = _selectionState.startingRange(day);
        _view = CalendarView.fromDateTime(day);
      });
      return;
    }

    final rangeStart = day.isBefore(start)
        ? day
        : CalendarDateUtils.dateOnly(start);
    final rangeEnd = day.isBefore(start)
        ? CalendarDateUtils.dateOnly(start)
        : day;

    setState(() {
      _selectionState = _selectionState.copyWith(
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      _view = CalendarView.fromDateTime(day);
    });
    widget.onDateRangeSelected?.call(
      DateTimeRange(start: rangeStart, end: rangeEnd),
    );
  }

  void _handlePreviousMonth() => setState(() => _view = _view.previous);

  void _handleNextMonth() => setState(() => _view = _view.next);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.maxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CalendarHeader(
                  displayedMonth: _view.firstDay,
                  onPrevious: _handlePreviousMonth,
                  onNext: _handleNextMonth,
                  onDateSelected: _handleDateSelection,
                  labels: widget.labels,
                  showQuickPicks: widget.showQuickPicks,
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: CalendarGrid(
                    displayedMonth: _view.firstDay,
                    selectionState: _selectionState,
                    onDateSelected: _handleDateSelection,
                    allowPastDates: widget.allowPastDates,
                    allowFutureDates: widget.allowFutureDates,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
