import 'package:material_ui/material_ui.dart';

import 'chip_kit_metrics.dart';

/// The one chip this kit draws: `Material` + `InkWell` + `Semantics`, sized
/// and coloured from [metrics] and the ambient `ColorScheme` alone.
///
/// **One primitive, not one per role.** A choice chip, a filter chip, an
/// action chip and a static label are the same shape wearing different
/// behaviour: [selected] on or off, [onTap] present or null.
///
/// Selection is carried by fill, weight and `Semantics.selected` together,
/// so it survives a greyscale screen: the filled chip is never the only
/// telling of which one is chosen.
///
/// **The tap-target floor is for a finger, not a fact.** [ChipKitMetrics
/// .contentHeight] only applies when this chip can be tapped — [onTap] or
/// [onRemove] is set. A status word or a count sitting beside a heading has
/// nobody's thumb aimed at it, so it is measured by its own content instead
/// of being padded out to the floor a *tap* target needs.
final class ChipKitChip extends StatelessWidget {
  const ChipKitChip({
    required this.metrics,
    this.label,
    this.labelSpan,
    required this.selected,
    required this.onTap,
    this.chipKey,
    this.icon,
    this.badge,
    this.inMutuallyExclusiveGroup = false,
    this.onRemove,
    this.removeSemanticsLabel,
    this.background,
    this.foreground,
    this.border,
    this.borderWidth,
    this.labelStyle,
    this.maxLines,
    super.key,
  }) : assert(
         onRemove == null || removeSemanticsLabel != null,
         'A removable chip must name the act for assistive technology.',
       ),
       assert(
         (label == null) != (labelSpan == null),
         'Give exactly one of label or labelSpan.',
       ),
       assert(
         badge == null || label != null,
         'A badge needs a plain label to speak its sentence.',
       );

  final ChipKitMetrics metrics;

  /// The chip's word, as plain text. Exactly one of this and [labelSpan] is
  /// given.
  final String? label;

  /// The chip's word as runs of independently styled text — a quiet lead-in
  /// around an emphasised value — where one [TextStyle] cannot say the
  /// phrase. Renders through `Text.rich`, wrapping inside the pill the same
  /// way [label] does.
  final InlineSpan? labelSpan;

  /// Whether this chip currently carries the fact it names — chosen out of a
  /// list, present in a filter set. An action chip or a static label is
  /// never selected: it stays unfilled at rest.
  final bool selected;

  /// Null draws the chip inert — a static label with nothing to tap.
  final VoidCallback? onTap;

  /// Carried on the tappable node itself, so a widget test can find a chip
  /// it knows by name.
  final Key? chipKey;

  /// A mark drawn before the label. Null for a chip that stays words.
  final Widget? icon;

  /// A count beside the label: the figure as the host writes its numbers,
  /// and the sentence a screen reader hears after the label — a bare number
  /// read aloud names nothing.
  final ({String count, String semantics})? badge;

  /// True for one of several mutually exclusive options — a single choice
  /// out of a list — so assistive technology reads it as belonging to that
  /// group rather than as an independent toggle. A filter chip leaves this
  /// false: several may be selected at once.
  final bool inMutuallyExclusiveGroup;

  /// Drawn as a trailing "x" beside the label, its own tap target
  /// independent of [onTap]. Null draws no remove affordance.
  final VoidCallback? onRemove;

  /// What a screen reader says the "x" does. Required together with
  /// [onRemove] — a glyph with no name is not an accessible control.
  final String? removeSemanticsLabel;

  /// The pill's own fill. Null reads the selection/rest fill computed from
  /// [metrics] and the ambient scheme. A host that resolves its own ground (a
  /// status palette, an accent hue) passes it here.
  final Color? background;

  /// The label's ink, and nothing else — [icon] and [badge] stay coloured
  /// however the host built them. Null reads the same selection-driven ink
  /// this primitive always has.
  final Color? foreground;

  /// The pill's edge. Null reads the outline [metrics] states. A host with
  /// no border at all pairs this with a [borderWidth] of zero rather than
  /// leaving it out, since this primitive always states one edge or another.
  final Color? border;

  /// The edge's own weight. Null reads `1.0`; `0` draws no edge.
  final double? borderWidth;

  /// The label's own type — weight, line height, numeral features —
  /// distinct from [foreground], which carries only colour. Null reads the
  /// primitive's own default label style.
  final TextStyle? labelStyle;

  /// Clips [label] to this many lines. Null leaves it unbounded, wrapping
  /// inside the pill.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final corner = BorderRadius.circular(metrics.radius);
    final badge = this.badge;
    final label = this.label;
    final labelSpan = this.labelSpan;

    // A tap target's floor is stated for a finger; a chip nobody taps is
    // measured by its own content instead.
    final requiresTapTarget = onTap != null || onRemove != null;

    final resolvedForeground =
        foreground ?? (selected ? scheme.onPrimary : scheme.onSurface);
    final resolvedLabelStyle =
        (labelStyle ??
                theme.textTheme.labelMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ))
            ?.copyWith(color: resolvedForeground);

    // Only the rest state ever casts one; the selected chip is already a
    // bold primary-filled plate and stays flat.
    final shadow = selected ? const <BoxShadow>[] : metrics.restShadow;

    final chip = Material(
      key: chipKey,
      color:
          background ??
          (selected
              ? scheme.primary
              : scheme.surface.withValues(alpha: metrics.restFillOpacity)),
      // Material 3 tints an elevated surface with `colorScheme.surfaceTint`
      // by default. This `Material` never elevates itself — the shadow
      // below paints behind it instead — but a null `surfaceTintColor`
      // already resolves to no tint; this states that as a fact rather
      // than leaving it as an accident of the default.
      surfaceTintColor: Colors.transparent,
      borderRadius: corner,
      child: InkWell(
        borderRadius: corner,
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : metrics.fillDuration,
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: metrics.horizontalPadding,
            vertical: metrics.verticalPadding,
          ),
          decoration: BoxDecoration(
            borderRadius: corner,
            // **A zero width is a hairline, not an absent edge.** Flutter
            // paints a `BorderSide` of width 0 as one physical pixel; only
            // `BorderStyle.none` omits it, so a host that asks for no edge
            // gets none.
            //
            // The rest (unselected) edge is the primary colour, not
            // `outlineVariant`: a neutral hairline can fall under 2:1 on a
            // light page and stop reading as an edge.
            border: Border.fromBorderSide(
              (borderWidth ?? 1.0) == 0
                  ? BorderSide.none
                  : BorderSide(
                      color:
                          border ??
                          (selected
                              ? scheme.primary
                              : scheme.primary.withValues(
                                  alpha: metrics.restOutlineOpacity,
                                )),
                      width: borderWidth ?? 1.0,
                    ),
            ),
          ),
          // **The floor is a floor, not a width.** A `Container` given an
          // alignment grows to whatever room it is offered, so inside a
          // `Wrap` every chip took the full line. The height a finger needs
          // is stated around the word instead, and the row is what centres
          // it. The label is `Flexible` so a long word at a large text
          // scale wraps inside the chip instead of pushing past its edge.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: metrics.contentWidth ?? 0,
              minHeight: requiresTapTarget ? metrics.contentHeight : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon!, SizedBox(width: metrics.iconGap)],
                Flexible(
                  child: label != null
                      ? Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: maxLines,
                          style: resolvedLabelStyle,
                        )
                      : Text.rich(labelSpan!),
                ),
                if (badge case final mark?) ...[
                  SizedBox(width: metrics.iconGap),
                  Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: metrics.badgeInsetHorizontal,
                      vertical: metrics.badgeInsetVertical,
                    ),
                    decoration: BoxDecoration(
                      // The count sits on the ink it is written against, so
                      // it reads on the filled chip and off it alike.
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                      borderRadius: BorderRadius.circular(metrics.badgeRadius),
                    ),
                    child: Text(
                      mark.count,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? scheme.primary : scheme.surface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                if (onRemove case final remove?) ...[
                  SizedBox(width: metrics.iconGap),
                  Semantics(
                    button: true,
                    label: removeSemanticsLabel,
                    child: InkWell(
                      onTap: remove,
                      borderRadius: corner,
                      child: Icon(
                        Icons.close,
                        color: selected ? scheme.onPrimary : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
      label: badge == null ? null : '$label. ${badge.semantics}',
      // A badged chip excludes its children to read as one sentence, which
      // drops the InkWell's tap action with them — so the node carries it.
      onTap: badge == null ? null : onTap,
      excludeSemantics: badge != null,
      // The rest shadow paints behind the Material on a `DecoratedBox`
      // rather than through the Material's own elevation, so the pill casts
      // exactly the numbers a host states. Skipped when there is none.
      child: shadow.isEmpty
          ? chip
          : DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: corner,
                boxShadow: shadow,
              ),
              child: chip,
            ),
    );
  }
}
