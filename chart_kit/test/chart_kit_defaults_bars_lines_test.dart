import 'package:chart_kit/chart_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';
import 'support_canvas.dart';

// The three logs below were recorded from the painters as they were before
// curves, gaps, groups and stacks existed: a chart built without any of
// those parameters must still draw exactly these calls.
void main() {
  const size = Size(200, 100);
  final layout = layoutOf(
    size,
    axes: const ChartKitAxes(yLabelWidth: 20, xLabelHeight: 10),
    minX: -.5,
    maxX: 3.5,
    maxY: 10,
    inset: 2,
  );

  test('bars without the new parameters draw the same calls', () {
    final rec = RecordingCanvas();
    ChartKitBarPainter(
      bars: const [
        ChartKitBar(value: 3, color: Color(0xFF112233)),
        ChartKitBar(value: 0, color: Color(0xFF112233)),
        ChartKitBar(
          value: 7,
          color: Color(0xFF445566),
          outlineColor: Color(0xFFFF0000),
        ),
        ChartKitBar(value: 10, color: Color(0xFF112233)),
      ],
      layout: layout,
      barWidth: 20,
      topRadius: 4,
      bottomRadius: 1,
      outlineWidth: 2,
      trackColor: const Color(0x11000000),
    ).paint(rec, size);
    expect(rec.log.join('\n'), _bars.trim());
  });

  test('range without the new parameters draws the same calls', () {
    final rec = RecordingCanvas();
    ChartKitRangePainter(
      series: const ChartKitRangeSeries(
        points: [
          ChartKitRangePoint(0, 2, 8),
          ChartKitRangePoint(1, 3, 5),
          ChartKitRangePoint(3, 1, 9),
        ],
        color: Color(0xFF2266CC),
      ),
      layout: layout,
      width: 8,
      selection: ValueNotifier<int?>(1),
    ).paint(rec, size);
    expect(rec.log.join('\n'), _range.trim());
  });

  test('lines with fill, dash, hollow and a lone point draw the same', () {
    final rec = RecordingCanvas();
    final l2 = layoutOf(size, maxX: 4, maxY: 10, inset: 3);
    ChartKitLinePainter(
      series: [
        ChartKitLineSeries(
          points: [
            for (final (x, y) in [
              (0.0, 1.0),
              (1.0, 6.0),
              (2.0, 3.0),
              (4.0, 9.0),
            ])
              ChartKitPoint(x, y),
          ],
          color: const Color(0xFF2266CC),
          strokeWidth: 2,
          dotRadius: 3,
          dotStrokeWidth: 1,
          dotStrokeColor: const Color(0xFFFFFFFF),
          dotColor: const Color(0xFF2266CC),
          fill: const LinearGradient(
            colors: [Color(0x552266CC), Color(0x002266CC)],
          ),
          dash: const [],
        ),
        ChartKitLineSeries(
          points: [
            for (final (x, y) in [(0.0, 2.0), (2.0, 4.0), (4.0, 5.0)])
              ChartKitPoint(x, y),
          ],
          color: const Color(0xFFCC6622),
          strokeWidth: 1.5,
          dotRadius: 2,
          hollow: true,
          dotStrokeColor: const Color(0xFFFFFFFF),
          dash: const [5, 3],
        ),
        const ChartKitLineSeries(
          points: [ChartKitPoint(2, 5)],
          color: Color(0xFF000000),
          strokeWidth: 2,
          dash: [],
        ),
      ],
      layout: l2,
    ).paint(rec, size);
    expect(rec.log.join('\n'), _lines.trim());
  });
}

const _bars = '''
Symbol("drawRRect")(RRect.fromLTRBAndCorners(34.0, 2.0, 54.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(285212672,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(34.0, 62.2, 54.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(4279312947,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(78.0, 2.0, 98.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(285212672,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(122.0, 2.0, 142.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(285212672,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(122.0, 27.8, 142.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(4282668390,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(122.0, 27.8, 142.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(4294901760,2.0,PaintingStyle.stroke,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(166.0, 2.0, 186.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(285212672,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBAndCorners(166.0, 2.0, 186.0, 88.0, topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0), bottomRight: Radius.circular(1.0), bottomLeft: Radius.circular(1.0)),Paint(4279312947,0.0,PaintingStyle.fill,))''';
const _range = '''
Symbol("drawRRect")(RRect.fromLTRBR(40.0, 19.2, 48.0, 70.8, 4.0),Paint(2351064780,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBR(84.0, 45.0, 92.0, 62.2, 4.0),Paint(4280444620,0.0,PaintingStyle.fill,))
Symbol("drawRRect")(RRect.fromLTRBR(172.0, 10.6, 180.0, 79.4, 4.0),Paint(2351064780,0.0,PaintingStyle.fill,))''';
const _lines = '''
Symbol("drawPath")(PathRect.fromLTRB(3.0, 12.4, 197.0, 97.0),Paint(4278190080,0.0,PaintingStyle.fill,shader))
Symbol("drawPath")(PathRect.fromLTRB(3.0, 12.4, 197.0, 87.6),Paint(4280444620,2.0,PaintingStyle.stroke,))
Symbol("drawRawPoints")(PointMode.points,[3.0, 87.5999984741211, 51.5, 40.599998474121094, 100.0, 68.80000305175781, 197.0, 12.399999618530273],Paint(4294967295,8.0,PaintingStyle.fill,))
Symbol("drawRawPoints")(PointMode.points,[3.0, 87.5999984741211, 51.5, 40.599998474121094, 100.0, 68.80000305175781, 197.0, 12.399999618530273],Paint(4280444620,6.0,PaintingStyle.fill,))
Symbol("drawPath")(PathRect.fromLTRB(3.0, 50.0, 197.0, 78.2),Paint(4291585570,1.5,PaintingStyle.stroke,))
Symbol("drawRawPoints")(PointMode.points,[3.0, 78.19999694824219, 100.0, 59.400001525878906, 197.0, 50.0],Paint(4291585570,4.0,PaintingStyle.fill,))
Symbol("drawPoints")(PointMode.points,[Offset(100.0, 50.0)],Paint(4278190080,2.0,PaintingStyle.stroke,))''';
