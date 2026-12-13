import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'photo_picker_config.dart';

/// The tap area for the remove badge. Fixed, not scaled with the tile: a thumb
/// is the same size whatever the design.
///
/// 36 rather than the 44 a standalone control would get. On an 80pt tile a
/// 44pt corner reaches past the middle of the photo, so a tap meant to open
/// the preview deleted it instead — the two targets were fighting over the
/// same pixels. 36 leaves the centre to the photo, and the undo bar is what
/// makes the smaller badge safe: a mis-hit costs one tap to reverse.
const double _removeHit = 36;

/// One chosen photo: tap it to see it full size, tap the corner to take it
/// back out.
class PhotoThumbnail extends StatelessWidget {
  const PhotoThumbnail({
    required this.path,
    required this.labels,
    required this.config,
    required this.colors,
    required this.onView,
    required this.onRemove,
    super.key,
  });

  final String path;
  final PhotoPickerLabels labels;
  final PhotoPickerConfig config;
  final PhotoPickerColors colors;
  final VoidCallback onView;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: config.tileSize,
      height: config.tileSize,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: labels.viewPhoto,
              child: GestureDetector(
                onTap: onView,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(config.tileRadius),
                    border: Border.all(color: colors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Hero(
                    tag: path,
                    child: Image.file(
                      File(path),
                      fit: BoxFit.cover,
                      // A file picked a moment ago can still be gone — a
                      // shared cache entry the OS reclaimed, most often.
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: colors.placeholder,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: colors.hint,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: labels.removePhoto,
              child: GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                // A corner of the tile, not just the badge: the mark stays 22
                // and small enough to leave the photo readable, while the area
                // that answers a thumb is the square around it.
                child: SizedBox(
                  width: _removeHit,
                  height: _removeHit,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(top: 4, end: 4),
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.remove,
                          border: Border.all(
                            color: colors.onRemove,
                            width: 1.5,
                          ),
                        ),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: Icon(
                            Icons.close_rounded,
                            size: 13,
                            color: colors.onRemove,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
