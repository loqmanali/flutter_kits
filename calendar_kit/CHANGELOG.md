# Changelog

## 1.0.0

Initial release, extracted from an app's `core/widgets/calendar` and
fixed along the way.

### Fixed

- A completed range could never be replaced: `copyWith(rangeEnd: null)` keeps
  the old end, so every later tap only moved the start and
  `onDateRangeSelected` never fired again. New ranges go through
  `startingRange`.
- Range and selection matching compared bare `.day`, so the 5th of *every*
  month on screen lit up as the range start; `&&` binding tighter than `||`
  made the single-date branch leak into range mode too. All matching is now by
  whole calendar day.
- A range carrying a time of day (`10:00`) matched no cell at all, because the
  grid's cells sit at midnight.
- The picker always opened on the current month, even when handed an
  `initialDate` elsewhere — so it came up with nothing highlighted.
- Days borrowed from the neighbouring months rendered as if they belonged to
  the month on screen (`isCurrentMonth` was hard-coded true and unused).
- The weekday captions were fixed 38px boxes over a flexible 7-column grid, so
  they only lined up at one screen width.
- The month title used `DateFormat('MMMM yyyy')` with no locale — an English
  month name above localized weekday names — and the month arrows pointed the
  wrong way in RTL.
- Hard-coded `ColorPalette.white` / `Colors.grey.shade700` made the calendar a
  white sheet in dark mode.
- An uncapped calendar on a tablet-width parent grew taller than the screen and
  overflowed; `CustomDatePicker` now caps at `maxWidth`.
- `DateSelector` opened on today rather than the selected date, never closed on
  a pick, and could report the same tap twice.
- `DateTimeRangeSelector` split its label on `-` and `...` to guess a range out
  of it, mangling any label containing a dash. It now takes an explicit
  `secondaryLabel`.
- Day cells announced a bare number to screen readers, with no month and no
  indication of selection.

### Changed

- App-specific tokens, text widget, spacing and chip replaced by the ambient
  `ColorScheme`, `Text`, `SizedBox` and Material `ChoiceChip`.
- Weekday and month names come from `intl` instead of seven injected strings;
  what remains is in `CalendarLabels`.
- `DatePickerType.none` and `.multi` removed — neither was implemented, and
  `.multi` silently behaved as `.range`.
- Unused `DayInfo.canBeRangeStart` / `canBeRangeEnd` dropped; `DayInfo` is now
  `CalendarDay`. `CustomDateUtils` is `CalendarDateUtils`.
