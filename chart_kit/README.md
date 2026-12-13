# chart_kit

A **chart toolkit** for Flutter drawn with `CustomPainter`: line, bar, range,
pie/donut, radar, scatter/bubble and candlestick charts, with axes, grid, touch,
tooltips, zoom and pan. Line charts come in four selectable looks.

## Install

```yaml
dependencies:
  chart_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: chart_kit
      ref: v4.0.0
```

A runnable app is in [`example/`](example/lib/main.dart).

## The contract

- **No host coupling.** No state management, no strings, no design tokens.
- **Colours come from the caller** (one per series, a `surfaceColor`, a
  `cursorColor`, a card colour for the stage) and otherwise from the ambient
  `ColorScheme`. **Geometry comes from `ChartKitTheme`** (its `looks` map can
  replace any appearance's numbers); each look has its own defaults.
- **Values are never animated**: no growing bars, sliding points or counting.
  `ChartKitMotion` (durations and a curve, passed by the caller; default none)
  only fades a drawing in, scales/fades the selection marker and the tooltip,
  and wipes hairline in. `MediaQuery.disableAnimationsOf` shows the final
  state at once.
- **x is time**: the plot is always left to right, whatever the ambient
  direction; axis labels and tooltips keep the ambient direction for their text.

## One appearance switch

`ChartKitAppearance { classic, hairline, capsule, stage }` is a parameter of
the chart, not four widgets. Every look draws through the same layout, axes,
touch and tooltip pieces.

| Look | Line | Dots | Selection | Notes |
| --- | --- | --- | --- | --- |
| `classic` | the series' own width | the series' own, ringed | dashed rule, enlarged ringed dot | the plain look; tooltip card |
| `hairline` | 2.5 solid, then 2 with dash 6 4 | filled, then hollow | solid rule, halo | dotted grid; the tooltip takes the free band between the lines |
| `capsule` | n/a | n/a | latest selected, others muted | draw with `ChartKitRangeChart`; no tooltip |
| `stage` | 2.5, second dashed | filled, haloed in `surfaceColor` | dashed rule, halo | no tooltip; `dayButtons` add the strip under the plot |

On a `ChartKitLineChart`, `capsule` reads as `hairline`.

A look sets widths, dashes and dot sizes (a number the look sets overrides the
series' own; `classic` sets none); colour is always the series'.

## Types

| Type | Role |
| --- | --- |
| `ChartKitLineChart` | Series, each straight segments; touch selects a **stop** across all series (one series: its points; several: the distinct x values). |
| `ChartKitRangeChart` / `ChartKitRangeSeries` / `ChartKitRangePoint` | One rounded capsule per low/high interval. Not specific to any measurement. Latest starts selected; `valueLabel` writes the two ends of the selected one. |
| `ChartKitBarChart` / `ChartKitBar` | Equal bars; optionally a `baseline` (negative bars), `ChartKitBarGroup` (several rods per x), `ChartKitBarStack` / `ChartKitBarSegment` (stacked, mixed signs). |
| `ChartKitLineShape` | `straight` (default), `monotoneCurve`, `stepBefore`, `stepAfter`, `stepMiddle`, per series. |
| `ChartKitBetweenArea` | The ground between two series of a line chart, by index, behind the lines. |
| `ChartKitPoint.gap(x)` | A reading with no value: the series breaks. |
| `ChartKitDayStrip` / `ChartKitStripButton` | The stage's row of tappable days; each at least 48 tall, each with a spoken label. Touching the plot and tapping a button select the same stop. |
| `ChartKitAxes` | Grid, value figures, x labels, vertical rules. |
| `ChartKitTooltipLayout` | Places a card clear of every mark of the stop and inside the box. |
| `ChartKitMotion`, `ChartKitLook`, `ChartKitTheme` | Timing, per-look geometry, the theme extension. |

```dart
ChartKitLineChart(
  appearance: ChartKitAppearance.hairline,
  series: [upper, lower], // colours chosen by the caller
  tooltipBuilder: (context, stop) => Text('stop $stop'),
)
```

## Selection from outside, hover and drag

Every addition here is optional and off unless set; a chart built without
them draws and behaves as before (`test/chart_kit_defaults_line_test.dart` records
the canvas calls).

- **`ChartKitSelectionController`** (a `ValueNotifier<int?>`): pass it as
  `selectionController` to `ChartKitLineChart`, `ChartKitBarChart` or
  `ChartKitRangeChart`. Set `value` to show the marker and tooltip at that
  stop, `null` (or `clear()`) to remove them. The day strip, a screen-reader
  tap and a touch all write the same controller. With a controller, the
  controller owns persistence: lifting the finger or the mouse leaving no
  longer clears the selection. Without one, a line chart still hides it on
  release.
- **`onSelectionChanged(ChartKitTouch)`**: `index` (null when the event
  clears), `kind` (`down`, `move`, `up`, `cancel`, `hover`, `hoverExit`,
  `longPress`, `semantics`, `programmatic`) and `localPosition` (null when no
  pointer was involved). `onTouch(int)` keeps working, called only when the
  stop changes. A long press selects and reports `longPress` (the long-press
  recognizer is added only when `onSelectionChanged` is set).
- **Hover**: a `MouseRegion` over the plot selects the stop under a *mouse*
  (`hover`, then `hoverExit`); touch and stylus never hover. `hoverSelects:
  false` turns it off; `hoverCursor` is the cursor (default
  `MouseCursor.defer`).
- **Warning: the touch layer claims horizontal drags.** Inside a horizontal
  `PageView` or scroll view the chart wins the drag and the parent cannot
  scroll over it. Set `dragSelects: false` to leave horizontal drags to the
  parent; taps (and hover, long press) still select.

## Frame extras (all on `ChartKitAxes`)

- `yLabelsAtEnd` is a **physical** side (the plot's right edge, whatever the
  direction). `yLabelsSide: ChartKitAxisSide.start | end` is logical and
  resolved against the ambient direction (`start` is the right edge under
  RTL); when set it wins over `yLabelsAtEnd`.
- `xGridInterval` (every multiple inside the bounds) and `showXGrid(x)` (keeps
  the accepted ones; candidates are the multiples of `xGridInterval`, or of 1)
  draw vertical grid rules; `yGridInterval` draws the horizontal rules, and the
  figures, at every multiple instead of `yValues`. Capped at 512 rules.
- `border: ChartKitBorder(top, bottom, start, end)`: the plot is always drawn
  left to right, so `start`/`end` are mapped to the physical left/right
  edge explicitly from the ambient direction (`start` is the right edge under
  RTL); `top` and `bottom` are physical.
- `clipToPlot` clips the series to the plot rectangle (default false).
- `titles: ChartKitAxisTitles(yStart, yEnd, x, top)`: a `text` title is
  measured as painted (wrapped, at the ambient text scale) and its room is
  reserved, so it is not cut at 360 dp or 1.6x; a `child` title reserves the
  `extent` the caller gives. Vertical text titles read bottom to top.
- `annotations: ChartKitAnnotations(lines, bands)`: `ChartKitReferenceLine.y /
  .x` (colour, width, dash, a label as a widget or `text` + `textStyle`, and
  a `ChartKitLabelPlacement`) and `ChartKitBand.y / .x`. Bands and lines are
  painted in the grid layer, under the series; labels sit in the label layer,
  always inside the plot rectangle (so clear of the axis figures and titles).
  A line outside the bounds is not drawn; a band is clamped to them.

## Bars and lines (all optional, off by default)

A chart built without these draws exactly the canvas calls it drew before
(`test/chart_kit_defaults_bars_lines_test.dart` records them for bars, range and
lines).

**Bars.** `baseline` (default `minY`): a value above it rises, below it grows
down; `topRadius` rounds the end *away* from the baseline, `bottomRadius` the
end on it. `groups: [ChartKitBarGroup(x, bars)]` stands N rods at each x,
`barSpace` apart (px); `groupSpace` narrows the rods until neighbouring
groups are that far apart. `stacks: [ChartKitBarStack(x, [ChartKitBarSegment(
value, color)])]` piles positive segments up and negative ones down, in the
order given, `segmentGap` px between pieces, only the outer ends rounded.
`trackColor` draws one strip per group. `ChartKitBar.gradient` /
`ChartKitBarSegment.gradient` paint a rod instead of its colour. A group or
stack is one stop: `tooltipBuilder`, `pointLabel` and `onTouch` get its index,
and `ChartKitTouch.itemIndex` names the rod (groups) or the segment, in the
given order (stacks), under the pointer; moving to another one of the same
stop is a `move` event.
Groups and stacks are painted as one path per colour; the rectangles are
measured once per painter (`ChartKitBarPainter.geometry`).

**Lines.** `ChartKitLineSeries.shape`: `monotoneCurve` is a monotone cubic
(Steffen) through every point that never leaves the range of the two points a
stretch sits between; the step shapes follow d3's `step-before`, `step-after`
and `step`. A curve or step is turned once per paint into a dense polyline
(about one vertex per 3 px, none for sub-pixel stretches), so dashes, the
fill and the areas between series follow it. A point with no value
(`ChartKitPoint.gap(x)`, or any NaN / infinite x or y) **breaks** the series:
no line, fill or dash phase across it, no dot on it, and it is **not a stop**
(stop indexes count only the readings that have a value). `gradient` paints
the stroke, `aboveFill` the ground from the line up to the top of the plot,
`ChartKitLineChart.betweenAreas` the ground between two series, per run, where
both have values.

Curved and stepped lines draw values between readings that the data does not
hold; use them only where that is honest.

## Scatter, bubble and candlestick charts

**`ChartKitScatterChart`**: series with per-series colour, radius and shape
(circle, square, diamond, triangle). Bubbles come from `radiusOf` plus
`ChartKitScatterStyle.bubbleRadius` (the radius is area-proportional). x need
not be sorted. A touch finds the nearest point in 2D within `hitRadius`, through
a grid index built once per layout. The selection controller,
`onSelectionChanged` (long press included), the tooltip and the `pointLabel`
semantics work as on the other charts - it is drawn through `ChartKitPlot`'s
touch, selection and semantics layers by `hitTest` - with points read by x
then y. Points are painted with one call per
(colour, radius, shape) bucket.

**`ChartKitCandleChart`**: `ChartKitCandle(x, open, high, low, close)` with
caller-supplied up and down colours and an optional hollow-up candle. A flat
candle draws as a line. Invalid data asserts in debug and is drawn clamped
through `ChartKitCandle.unchecked`. At most four canvas calls per paint; touch
selects by x stop.

## Viewport: zoom and pan

Line, bar, range, scatter and candle charts take `viewport` (a
`ChartKitViewportController`), `zoom` (`ChartKitZoom.none | x | xy`), `pan`
and `doubleTapReset`. All are off by default; a chart built without them adds
no recogniser and draws as before.

```dart
final view = ChartKitViewportController(minSpan: 5);
ChartKitLineChart(series: s, viewport: view, zoom: ChartKitZoom.x, pan: true);
view.zoomTo(const ChartKitViewport(minX: 40, maxX: 60)); // from code
```

- **The controller** (`ChangeNotifier`): `window`, `isZoomed`, `zoomTo`,
  `panBy`, `zoomBy(factor, x:, y:)`, `reset()` (back to `initial`), `fit()`
  (the whole data). The window is clamped to the data's bounds and to
  `minSpan` / `maxSpan` (x units; y is limited by the same ratios). A chart
  given no controller makes its own when a gesture is on.
- **Gestures**: pinch (two fingers) and trackpad pinch zoom about the focal
  point; the mouse wheel zooms about the cursor (and is claimed, so the page
  does not scroll too); a drag pans; a double tap resets (opt-in, because a
  recogniser that waits for a second tap delays a tap's own selection by
  `kDoubleTapTimeout`). No fling: nothing coasts, so reduce motion needs
  nothing.
- **Arbitration (one finger)**: `dragSelects` and `pan` both on - a drag
  selects while the chart shows all of its data and pans once it is zoomed;
  `dragSelects` off with `pan` on - a drag always pans; `pan` off - a drag
  selects (or is left to the parent) exactly as without a viewport. A tap
  selects in every case. With a gesture on, one scale recogniser replaces the
  horizontal drag, and it claims drags in every direction: a zoomable chart
  inside a vertical scroll view takes the drags that start on it.
- **It is a window on the layout's x/y mapping, not a `Transform`**: strokes,
  dots and labels stay crisp. The grid, `yGridInterval` figures, reference
  lines and `xLabelsFor(minX, maxX)` follow the window; fixed `xLabels`,
  `yValues` and `xRules` outside it are dropped rather than stacked at the
  edge; series are clipped to the plot while zoomed; a selected stop panned out
  of the window shows no marker, and stops outside it get no semantics node.
  The widgets that depend on the window (labels, grid) rebuild per frame
  inside the plot; the chart's own `build` does not run.
- **Cost follows the window**: line, bar, range and candle find the window by
  binary search over ascending x (one beside it each side, two for a
  monotone curve; a list that is not ascending, or a point with no finite x,
  draws everything); scatter binary-searches each bucket's own x order.
  A dashed line keeps its phase while panning: the window starts the pattern
  at the length of line behind its first point (a table of cumulative pixel
  lengths per list and scale, one lookup a frame; curves use their chords).

## Third-party code

The monotone curve's tangent formulas are ported from d3-shape; see
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

## Tests

`flutter test`
