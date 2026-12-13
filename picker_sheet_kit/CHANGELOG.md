# Changelog

## 1.0.0

- Initial release, extracted from an app's `core/widgets/picker_sheet`.
- `PickerSheetScaffold` + `PickerSheetHandle`, `PickerSheetSearchField`,
  `PickerSheetTitleBar`, `PickerSheetSectionLabel`, `PickerSheetList`,
  `PickerSheetOptionTile`, `TypeaheadPickerSheet` + `TypeaheadOptionTile`,
  `NoAutoSpaceFormatter`.
- App-specific tokens replaced by the ambient `ColorScheme` /
  `InputDecorationTheme`; app text and error copy moved behind
  `PickerSheetKit` hooks.
