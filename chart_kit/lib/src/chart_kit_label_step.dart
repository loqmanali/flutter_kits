import 'dart:ui' show Rect;

/// Which of [rects] (the bottom-axis labels, left to right) stay, so that
/// neighbours keep at least [gap] between them: every label if they fit,
/// else every 2nd, 3rd, ... counted back from the last, which is always
/// kept. Nothing is ever shortened; a label is shown whole or not at all.
List<int> chartKitLabelStep(List<Rect> rects, double gap) {
  if (rects.length < 2) return [for (var i = 0; i < rects.length; i++) i];
  for (var step = 1; step < rects.length; step++) {
    final picks = [for (var i = rects.length - 1; i >= 0; i -= step) i].reversed
        .toList();
    var fits = true;
    for (var k = 1; k < picks.length && fits; k++) {
      fits = rects[picks[k - 1]].right + gap <= rects[picks[k]].left;
    }
    if (fits) return picks;
  }
  return [rects.length - 1];
}
