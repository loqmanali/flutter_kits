# picker_sheet_kit

A project-agnostic **"pick one item from a list" bottom-sheet toolkit** for Flutter.

Compose a picker from small pieces instead of hand-rolling the chrome each time:

| Widget | Role |
| --- | --- |
| `PickerSheetScaffold` | The draggable shell — drag handle, optional header, scrollable body. |
| `PickerSheetSearchField` | A boxed search header. |
| `PickerSheetTitleBar` / `PickerSheetSectionLabel` | Title bar with an optional "Clear" action / small uppercase caption. |
| `PickerSheetList` | Plain already-loaded list body, with an empty state. |
| `PickerSheetOptionTile` | A radio- (or checkbox-) style single-select row. |
| `TypeaheadPickerSheet` | A whole sheet: debounced server search → results → pick. |

## Usage

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  builder: (_) => PickerSheetScaffold(
    header: PickerSheetTitleBar(title: 'Category', clearLabel: 'Clear', onClear: _clear),
    body: (context, scrollController) => PickerSheetList<Category>(
      items: categories,
      emptyLabel: 'No categories',
      scrollController: scrollController,
      itemBuilder: (context, w, _) => PickerSheetOptionTile(
        title: w.name,
        isSelected: w.id == selectedId,
        onTap: () => _pick(w),
      ),
    ),
  ),
);
```

Server typeahead in one widget:

```dart
TypeaheadPickerSheet<City>(
  search: (q) => api.searchCities(q),
  onPick: (p) { Navigator.pop(context); _select(p); },
  hintText: 'Search cities…',
  promptLabel: 'Type at least 3 characters',
  emptyLabel: 'No cities match',
  titleOf: (p) => p.name,
  subtitleOf: (p) => p.country,
)
```

## Theming

Nothing to configure. Colours come from the ambient `ColorScheme`
(`primary`, `onSurface`, `onSurfaceVariant`, `outline`, `surfaceContainerHighest`)
and the search field's border/hint from `InputDecorationTheme`, so a picker
matches the rest of the host app automatically.

## Host hooks

Two things belong to the app around the kit. Set them once at boot; both are
optional:

```dart
// Every label the kit draws goes through this first.
PickerSheetKit.textSanitizer = AppTextSanitizer.clean;

// What a failed typeahead search says. Defaults to "Search failed: <error>".
PickerSheetKit.searchFailedLabel =
    (context, error) => context.l10n.searchFailed(readableError(context, error));
```

## What is deliberately not here

A list driven by a state-management `AsyncValue` (Riverpod, etc.). That binding
needs the host's own loading and error widgets, so it belongs in the host —
build it on `PickerSheetScaffold` the way `PickerSheetList` is.

## Dependencies

`material_ui` only. The title bar's "Clear" action is a `TextButton`, styled by
the app's `TextButtonThemeData`.
