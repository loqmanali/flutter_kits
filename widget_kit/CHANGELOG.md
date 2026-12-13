# Changelog

## 3.0.1

### Fixed

- `SlotDateMath.buildDays` no longer drops the last day of a month that has a daylight-saving change; `DobPickerSheet` no longer turns the last day of such a month into the day before.
- A disabled `AppButton` with no fill of its own (text, outlined, icon) stays unfilled instead of painting a grey bar.
- A closed `Accordion` panel can no longer be focused or activated from the keyboard.
- `UIHelper.showSnackBar` draws its `action` as a button in the toast; `showToast` takes the same optional `action`.
