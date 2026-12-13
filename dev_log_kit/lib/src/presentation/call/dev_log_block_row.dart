import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// One row of a code block: its ground, the round corners of the first and
/// last rows, the block's outline when the palette has one, and the space
/// under the block.
class DevLogBlockRow extends StatelessWidget {
  const DevLogBlockRow({
    super.key,
    required this.child,
    this.first = false,
    this.last = false,
    this.found = false,
  });

  final Widget child;
  final bool first;
  final bool last;

  /// The line the search is on.
  final bool found;

  @override
  Widget build(BuildContext context) {
    final theme = context.devLook.theme;
    final colors = context.devCode;
    final edge = colors.edge;
    final line = edge == null ? 0.0 : 1.0;
    BorderRadius corners(double radius) => BorderRadius.vertical(
      top: Radius.circular(first ? radius : 0),
      bottom: Radius.circular(last ? radius : 0),
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        theme.spaceSm,
        0,
        theme.spaceSm,
        last ? theme.spaceSm : 0,
      ),
      // The outline is the edge colour showing around the ground, so a block
      // built row by row still reads as one.
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: edge,
          borderRadius: corners(theme.radiusMd),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            line,
            first ? line : 0,
            line,
            last ? line : 0,
          ),
          child: Material(
            color: found ? colors.found : colors.ground,
            clipBehavior: first || last ? Clip.antiAlias : Clip.none,
            borderRadius: corners(theme.radiusMd - line),
            child: child,
          ),
        ),
      ),
    );
  }
}
