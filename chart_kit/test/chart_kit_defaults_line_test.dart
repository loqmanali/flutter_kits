import 'package:chart_kit/chart_kit.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Records every canvas call as text, so a chart built with no new parameter
/// can be shown to draw exactly what it drew before the features existed.
final class _Recorder implements Canvas {
  final log = <String>[];

  String _arg(Object? a) {
    if (a is Paint) {
      return 'Paint(${a.color.toARGB32()},${a.strokeWidth},${a.style})';
    }
    if (a is Path) return 'Path${a.getBounds()}';
    return '$a';
  }

  @override
  dynamic noSuchMethod(Invocation i) {
    final name = i.memberName.toString();
    log.add('$name(${i.positionalArguments.map(_arg).join(',')})');
    return null;
  }
}

void main() {
  test('a chart built without any new parameter draws what it drew before', () {
    const size = Size(200, 100);
    final layout = layoutOf(
      size,
      axes: const ChartKitAxes(
        yValues: [0, 5, 10],
        yLabelWidth: 20,
        xLabelHeight: 10,
        xRules: [2],
        xRuleDash: [2, 2],
      ),
      maxX: 4,
      maxY: 10,
      inset: 2,
    );
    final rec = _Recorder();
    ChartKitGridPainter(
      layout: layout,
      color: const Color(0xFF888888),
      width: 1,
      dash: const [4, 4],
    ).paint(rec, size);
    ChartKitLinePainter(
      series: [
        line([(0, 1), (2, 8), (4, 3)], dotRadius: 3),
      ],
      layout: layout,
    ).paint(rec, size);
    expect(rec.log.join('\n'), _expected); // the recorded calls
  });
}

const _expected = '''
Symbol("drawPath")(PathRect.fromLTRB(20.0, 2.0, 200.0, 88.0),Paint(4287137928,1.0,PaintingStyle.stroke))
Symbol("drawPath")(PathRect.fromLTRB(110.0, 0.0, 110.0, 90.0),Paint(4287137928,1.0,PaintingStyle.stroke))
Symbol("drawPath")(PathRect.fromLTRB(22.0, 19.2, 198.0, 79.4),Paint(4278190080,2.0,PaintingStyle.stroke))
Symbol("drawRawPoints")(PointMode.points,[22.0, 79.4000015258789, 110.0, 19.200000762939453, 198.0, 62.20000076293945],Paint(4278190080,6.0,PaintingStyle.fill))''';
