import 'package:material_ui/material_ui.dart';

import 'photo_picker_config.dart';

/// The square that opens the camera/gallery choice.
///
/// Dashed rather than solid: a dashed outline reads as a slot waiting to be
/// filled, where a solid one reads as a control that is already something. The
/// camera glyph carries the meaning a bare "+" leaves to the title above it.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({
    required this.label,
    required this.config,
    required this.colors,
    required this.onTap,
    super.key,
  });

  final String label;
  final PhotoPickerConfig config;
  final PhotoPickerColors colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: config.tileSize,
      height: config.tileSize,
      child: CustomPaint(
        painter: _DashedBorder(color: colors.border, radius: config.tileRadius),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(config.tileRadius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Semantics(
              button: true,
              label: label,
              child: Icon(
                Icons.add_a_photo_outlined,
                size: 26,
                color: colors.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A dashed rounded outline. Flutter has no dashed [BorderSide], and walking
/// the path once is smaller than a package for the one place this appears.
class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const double _dash = 5;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
