/// A project-agnostic calendar / date-picker toolkit.
///
/// * [CustomDatePicker] — a month calendar picking a single date or a range.
/// * [CalendarGrid] / [CalendarHeader] / [DayButton] — its parts, usable alone.
/// * [DateSelector] — a tappable field that opens the picker in a dialog.
/// * [DateTimeRangeSelector] — the field's chrome on its own.
/// * [DateSelectionState] / [CalendarView] / [CalendarDateUtils] — the state
///   and the day maths behind them.
///
/// Colours come from the ambient `ColorScheme`, and weekday and month names
/// from `intl` using the ambient `Locale`, so a calendar matches its host app
/// without configuration. The few strings that cannot be derived — the
/// quick-pick chips and the month-arrow tooltips — live in [CalendarLabels].
library;

export 'src/calendar_date_utils.dart';
export 'src/calendar_grid.dart';
export 'src/calendar_header.dart';
export 'src/calendar_labels.dart';
export 'src/calendar_view.dart';
export 'src/custom_date_picker.dart';
export 'src/date_field.dart';
export 'src/date_picker_type.dart';
export 'src/date_selection_state.dart';
export 'src/day_button.dart';
