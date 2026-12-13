import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// The chosen photos, full screen, over a near-black scrim — opened on the one
/// that was tapped and swiped through from there.
///
/// A gallery rather than a single photo: closing and reopening to compare two
/// shots is the kind of work a swipe does for free. The dots say how
/// many there are and which one this is, so the set is legible without
/// counting taps.
///
/// A dialog rather than a route: it is a look, not a place — back, a tap on
/// the backdrop, or the close button all end it, and nothing underneath is
/// disturbed. [InteractiveViewer] is there because the detail that
/// matters in a photo is often only legible zoomed in.
class PhotoPreview extends StatefulWidget {
  const PhotoPreview({required this.paths, this.initialIndex = 0, super.key});

  final List<String> paths;
  final int initialIndex;

  static Future<void> show(
    BuildContext context, {
    required List<String> paths,
    int initialIndex = 0,
  }) {
    if (paths.isEmpty) return Future<void>.value();
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (_) => PhotoPreview(paths: paths, initialIndex: initialIndex),
    );
  }

  @override
  State<PhotoPreview> createState() => _PhotoPreviewState();
}

class _PhotoPreviewState extends State<PhotoPreview> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );

  /// One per photo, so a zoom is remembered per page and — more importantly —
  /// so the page view can tell when a horizontal drag belongs to the photo
  /// rather than to the gallery.
  late final List<TransformationController> _zoom = [
    for (final _ in widget.paths) TransformationController(),
  ];

  late final ValueNotifier<int> _index = ValueNotifier(widget.initialIndex);
  final ValueNotifier<bool> _isZoomed = ValueNotifier(false);

  @override
  void dispose() {
    _pages.dispose();
    _index.dispose();
    _isZoomed.dispose();
    for (final controller in _zoom) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onPageChanged(int index) {
    // Leaving a photo zoomed means coming back to a crop nobody chose.
    _zoom[_index.value].value = Matrix4.identity();
    _index.value = index;
    _isZoomed.value = false;
  }

  void _syncZoom(int index) {
    _isZoomed.value = _zoom[index].value.getMaxScaleOnAxis() > 1.01;
  }

  @override
  Widget build(BuildContext context) {
    final many = widget.paths.length > 1;

    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isZoomed,
              builder: (context, isZoomed, _) => PageView.builder(
                controller: _pages,
                itemCount: widget.paths.length,
                onPageChanged: _onPageChanged,
                // A zoomed photo owns its horizontal drags: panning into a
                // detail should not flick to the next picture.
                physics: isZoomed
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                itemBuilder: (context, index) => GestureDetector(
                  // The backdrop closes it; the photo keeps its own gestures, so
                  // a pinch to zoom is not a dismiss.
                  onTap: () => Navigator.of(context).pop(),
                  child: InteractiveViewer(
                    transformationController: _zoom[index],
                    maxScale: 4,
                    onInteractionEnd: (_) => _syncZoom(index),
                    child: Center(
                      child: Hero(
                        // Only the photo that was tapped has a twin on the form
                        // behind; the rest simply fade in with the dialog.
                        tag: widget.paths[index],
                        child: Image.file(
                          File(widget.paths[index]),
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.broken_image_outlined,
                            size: 48,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                color: Colors.white,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              ),
            ),
          ),
          if (many)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: ValueListenableBuilder<int>(
                    valueListenable: _index,
                    builder: (context, index, _) => _PageIndicator(
                      count: widget.paths.length,
                      index: index,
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

/// Where you are in the set: dots while they stay countable at a glance, a
/// plain "3 / 12" once they do not.
class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.index});

  final int count;
  final int index;

  /// Past this, dots become a row of specks nobody counts.
  static const int _maxDots = 8;

  @override
  Widget build(BuildContext context) {
    if (count > _maxDots) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            '${index + 1} / $count',
            // A position is left-to-right data whatever the language is.
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 20 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: i == index ? 1 : 0.4),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
      ],
    );
  }
}
