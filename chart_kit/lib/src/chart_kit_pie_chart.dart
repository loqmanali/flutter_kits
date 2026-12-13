import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

import 'chart_kit_fade_in.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_pie_geometry.dart';
import 'chart_kit_pie_painter.dart';
import 'chart_kit_pie_section.dart';
import 'chart_kit_pie_semantics.dart';
import 'chart_kit_pie_style.dart';
import 'chart_kit_theme.dart';

/// A pie, or a donut when [holeRadiusFraction] is above 0. Sections run in the
/// caller's order from [startAngle]; [clockwise] is the caller's choice and
/// is **not** mirrored by the ambient text direction (a pie has no reading
/// direction; pass `clockwise: false` for a mirrored one).
///
/// Fills the space it is given, which must be bounded (an unbounded axis
/// falls back to 300 wide, square). The static sections and labels are one
/// layer, rebuilt only when the data, size or style change; the selected
/// section is a second layer repainted by [selection] alone, so a touch
/// rebuilds nothing. Values are never animated: [motion] only fades the
/// chart in, and reduced motion shows it at once.
///
/// Stateful only to own the selection [ValueNotifier] (or use the
/// [selection] it is given); there is no `setState`.
final class ChartKitPieChart extends StatefulWidget {
  const ChartKitPieChart({
    required this.sections,
    this.holeRadiusFraction = 0,
    this.startAngle = -math.pi / 2,
    this.clockwise = true,
    this.style,
    this.labelPlacement = ChartKitPieLabelPlacement.none,
    this.labelStyle,
    this.labelColor,
    this.leaderColor,
    this.selection,
    this.onSelect,
    this.centerBuilder,
    this.semanticsLabelOf,
    this.motion = ChartKitMotion.none,
    super.key,
  });

  /// In drawing order. Zero values are skipped; negative ones throw
  /// [ArgumentError] in debug and are skipped in release.
  final List<ChartKitPieSection> sections;

  /// Hole radius over outer radius, 0 (pie) to .95.
  final double holeRadiusFraction;

  /// Screen angle of the first section's edge, radians; the default is 12
  /// o'clock.
  final double startAngle;
  final bool clockwise;

  /// Null reads `ChartKitTheme.pieStyle`, then the defaults.
  final ChartKitPieStyle? style;
  final ChartKitPieLabelPlacement labelPlacement;

  /// Null is `textTheme.labelMedium`.
  final TextStyle? labelStyle;

  /// Outside labels and the ink of inside ones' fallback; null is
  /// `ColorScheme.onSurface`.
  final Color? labelColor;

  /// Null is `ColorScheme.outline`.
  final Color? leaderColor;

  /// The selected section's index in [sections]; null keeps the chart's own.
  final ValueNotifier<int?>? selection;
  final ValueChanged<int?>? onSelect;

  /// Drawn in the hole of a donut, inside its inscribed square (the
  /// caller's widget: a total, a caption). Ignored for a pie.
  final WidgetBuilder? centerBuilder;

  /// What a screen reader says of section [index]; null falls back to the
  /// section's `semanticsLabel`, then its `label`.
  final String? Function(int index)? semanticsLabelOf;
  final ChartKitMotion motion;

  @override
  State<ChartKitPieChart> createState() => _ChartKitPieChartState();
}

final class _ChartKitPieChartState extends State<ChartKitPieChart> {
  final _own = ValueNotifier<int?>(null);
  ChartKitPieGeometry? _geometry;
  int? _hovered;

  ValueNotifier<int?> get _selection => widget.selection ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _select(int? index) {
    if (_selection.value == index) return;
    _selection.value = index;
    widget.onSelect?.call(index);
  }

  void _tap(Offset p) =>
      _select(_geometry?.hitTest(p, selected: _selection.value));

  void _hover(Offset p) {
    final hit = _geometry?.hitTest(p, selected: _selection.value);
    _hovered = hit ?? _hovered;
    if (hit != null) _select(hit);
  }

  void _leave() {
    if (_hovered != null && _selection.value == _hovered) _select(null);
    _hovered = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = widget.labelColor ?? scheme.onSurface;
    final labelStyle =
        widget.labelStyle ?? theme.textTheme.labelMedium ?? const TextStyle();
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final motion = widget.motion.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 300.0;
        final h = c.maxHeight.isFinite ? c.maxHeight : w;
        final size = Size(w, h);
        final next = ChartKitPieGeometry(
          size: size,
          sections: widget.sections,
          holeRadiusFraction: widget.holeRadiusFraction,
          startAngle: widget.startAngle,
          clockwise: widget.clockwise,
          style:
              widget.style ??
              ChartKitTheme.of(context).pieStyle ??
              const ChartKitPieStyle(),
          placement: widget.labelPlacement,
          labelStyle: labelStyle,
          inkA: scheme.onSurface,
          inkB: scheme.surface,
          textDirection: direction,
          textScaler: scaler,
        );
        // Equal inputs keep the old instance, so its paths and labels are
        // reused and the painters see no change.
        final g = _geometry = _geometry == next ? _geometry! : next;
        final hole = g.innerRadius * math.sqrt1_2;
        final child = SizedBox(
          width: w,
          height: h,
          child: MouseRegion(
            onHover: (e) => e.kind == PointerDeviceKind.mouse
                ? _hover(e.localPosition)
                : null,
            onExit: (_) => _leave(),
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => _tap(d.localPosition),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: ChartKitPieSectionsPainter(
                                geometry: g,
                                leaderColor:
                                    widget.leaderColor ?? scheme.outline,
                                labelColor: ink,
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: ChartKitPieSelectionPainter(
                                geometry: g,
                                selection: _selection,
                                labelColor: ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.centerBuilder != null && hole > 0)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: g.center,
                      width: hole * 2,
                      height: hole * 2,
                    ),
                    child: Center(child: widget.centerBuilder!(context)),
                  ),
                Positioned.fill(
                  child: ChartKitPieSemantics(
                    geometry: g,
                    labelOf: (i) =>
                        widget.semanticsLabelOf?.call(i) ??
                        widget.sections[i].semanticsLabel ??
                        widget.sections[i].label,
                    onSelect: _select,
                  ),
                ),
              ],
            ),
          ),
        );
        return ChartKitFadeIn(
          motion: motion,
          duration: motion.arrive,
          builder: (context, t) =>
              t >= 1 ? child : Opacity(opacity: t, child: child),
        );
      },
    );
  }
}
