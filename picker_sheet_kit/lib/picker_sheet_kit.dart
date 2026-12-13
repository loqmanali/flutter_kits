/// Generic, reusable "pick one item from a list" bottom-sheet toolkit.
///
/// Compose a picker from these class-widgets instead of hand-rolling the
/// chrome each time:
///
/// * [PickerSheetScaffold] — the draggable shell (handle + header + body).
/// * [PickerSheetSearchField] — a boxed search header.
/// * [PickerSheetTitleBar] / [PickerSheetSectionLabel] — title / caption headers.
/// * [PickerSheetList] — plain already-loaded list body.
/// * [PickerSheetOptionTile] — a standard radio-style single-select row.
/// * [TypeaheadPickerSheet] — a whole server-search-and-pick sheet.
///
/// Everything is themed from the ambient `ColorScheme` and
/// `InputDecorationTheme`, so the kit needs no setup. A host that sanitizes its
/// copy or localizes its error text wires [PickerSheetKit] once at boot.
///
/// A list driven by a state-management `AsyncValue` is deliberately not here:
/// that binding belongs to the host, which owns its own loading and error
/// widgets. Build one on [PickerSheetScaffold] the way [PickerSheetList] is.
library;

export 'src/no_auto_space_formatter.dart';
export 'src/picker_sheet_config.dart';
export 'src/picker_sheet_list.dart';
export 'src/picker_sheet_option_tile.dart';
export 'src/picker_sheet_scaffold.dart';
export 'src/picker_sheet_search_field.dart';
export 'src/picker_sheet_title_bar.dart';
export 'src/typeahead_picker_sheet.dart';
