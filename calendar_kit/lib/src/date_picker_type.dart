/// What a calendar lets the user pick.
enum DatePickerType {
  /// One date. Tapping a day replaces the selection.
  single,

  /// A start and an end date. The first tap sets the start, the second
  /// completes the range, and a third starts a new one.
  range,
}
