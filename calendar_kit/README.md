# calendar_kit

A project-agnostic **calendar / date-picker toolkit** for Flutter.

| Widget | Role |
| --- | --- |
| `CustomDatePicker` | A month calendar picking a single date or a range. |
| `CalendarGrid` | The weekday header + 7×6 day grid, usable on its own. |
| `CalendarHeader` | Month title, arrows, and optional today/tomorrow/next-week chips. |
| `DayButton` | One day cell, with selection and range chrome. |
| `DateSelector` | A tappable field that opens the picker in a dialog. |
| `DateTimeRangeSelector` | The field chrome on its own (one or two lines). |
| `DateSelectionState`, `CalendarView`, `CalendarDateUtils` | The state and the day maths. |

## Usage

```dart
CustomDatePicker(
  pickerType: DatePickerType.range,
  initialDateRange: DateTimeRange(start: from, end: to),
  allowPastDates: true,
  allowFutureDates: true,
  onDateRangeSelected: (range) => print('${range.start} → ${range.end}'),
)
```

A field that opens the picker and reports once:

```dart
DateSelector(
  selectedDate: _date,
  onDateSelected: (d) => setState(() => _date = d),
)
```

## Theming and localization

Colours come from the ambient `ColorScheme` (`primary`, `onPrimary`, `surface`,
`surfaceContainerHighest`, `outline`, `onSurface`, `onSurfaceVariant`), so the
calendar follows the host app into dark mode with nothing to configure.

Weekday names, the month title and the long date in a field come from `intl`
using the ambient `Locale`, and the month arrows flip for RTL. Only the copy
`intl` cannot supply lives in `CalendarLabels`:

```dart
CustomDatePicker(
  showQuickPicks: true,
  labels: CalendarLabels(
    today: 'اليوم',
    tomorrow: 'غدًا',
    nextWeek: 'الأسبوع القادم',
    chooseBestDate: 'اختر أنسب تاريخ',
    previousMonth: 'الشهر السابق',
    nextMonth: 'الشهر التالي',
  ),
)
```

## Notes

- The grid is always six rows, so the calendar keeps its height as months are
  paged. The days either side come from the neighbouring months and are drawn
  dimmed; they stay tappable and bring their month into view.
- Cells are square, so a grid's height is its width ÷ 7 × 6. `CustomDatePicker`
  caps itself at `maxWidth` (360 by default) for that reason; a bare
  `CalendarGrid` will grow as wide as you let it.
- `DateSelectionState.copyWith` follows the usual convention — passing null
  keeps the current value. Use `startingRange(date)` to open a fresh range.
