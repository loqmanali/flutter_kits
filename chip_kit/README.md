# chip_kit

A **chip toolkit** for Flutter: one chip primitive and a single-choice group,
sized by numbers you hand in and coloured by the ambient theme. No
state-management dependency.

## Install

```yaml
dependencies:
  chip_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: chip_kit
      ref: v4.0.0
```

| Type | Role |
| --- | --- |
| `ChipKitMetrics` | A chip design's measurements: radius, padding, gap, fill and outline opacity, fill duration, badge geometry, content-size floors. |
| `ChipKitChip` | The one chip: `Material` + `InkWell` + `Semantics`, with optional icon, count badge and remove button. |
| `ChipKitChoiceGroup<T>` | Single choice out of a list, as chips that wrap. |

## Usage

```dart
const metrics = ChipKitMetrics(
  radius: 999,
  horizontalPadding: 16,
  verticalPadding: 8,
  gap: 8,
  restFillOpacity: 1,
  restOutlineOpacity: .5,
  fillDuration: Duration(milliseconds: 150),
  iconGap: 6,
  badgeRadius: 999,
  badgeInsetHorizontal: 6,
  badgeInsetVertical: 1,
  contentHeight: 32, // with the vertical padding: a 48 tap target
);

ChipKitChoiceGroup<String>(
  metrics: metrics,
  options: const {'week': 'Week', 'month': 'Month'},
  selected: period, // your state
  onSelected: onPeriodChanged,
)
```

A single chip with no group (an action, a static label) is `ChipKitChip` with
`selected: false` and `onTap` set or null. A runnable app is in
[`example/`](example/lib/main.dart).

## Theming

Colour comes from the ambient `ColorScheme` (`primary`, `onPrimary`, `surface`,
`onSurface`) and text style from the ambient `TextTheme` (`labelMedium`,
`labelSmall`); `ChipKitChip` also takes per-chip `background`, `foreground`,
`border`, `borderWidth` and `labelStyle`. Geometry comes entirely from
`ChipKitMetrics`; there is no fixed set of named shapes.

## Limits

- The remove "x" is as large as its icon, not a 48 dp target.
- A chip with a `badge` is read as one sentence, so a screen reader does not
  get the remove button of a badged, removable chip.

## Tests

`flutter test`
