import 'dart:math' as math;

import 'package:chart_kit/src/chart_kit_pie_geometry.dart';
import 'package:chart_kit/src/chart_kit_pie_section.dart';
import 'package:chart_kit/src/chart_kit_pie_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fonts.dart';

ChartKitPieGeometry _pie(
  int count,
  Size size, {
  String family = 'Roboto',
  double Function(int)? value,
}) => ChartKitPieGeometry(
  size: size,
  sections: [
    for (var i = 0; i < count; i++)
      ChartKitPieSection(
        value: value?.call(i) ?? 1,
        color: const Color(0xFF204080),
        label: 'Section number ${i + 1}',
      ),
  ],
  holeRadiusFraction: 0,
  startAngle: -math.pi / 2,
  clockwise: true,
  style: const ChartKitPieStyle(),
  placement: ChartKitPieLabelPlacement.outside,
  labelStyle: TextStyle(fontFamily: family, fontSize: 12),
  inkA: const Color(0xFF000000),
  inkB: const Color(0xFFFFFFFF),
);

void main() {
  setUpAll(loadRealFonts);

  test('a lopsided pie moves labels to the side with room', () {
    // Fourteen thin slices all on the right, one big slice on the left.
    final g = _pie(15, const Size(360, 240), value: (i) => i < 14 ? 1 : 14);
    final box = Offset.zero & g.size;
    expect(g.labels.map((l) => l.rect.center.dx < 180).toSet(), {true, false});
    for (final a in g.labels) {
      expect(a.rect.top, greaterThanOrEqualTo(0));
      expect(a.rect.bottom, lessThanOrEqualTo(box.bottom + 1e-6));
      for (final b in g.labels) {
        if (a.index < b.index) expect(a.rect.overlaps(b.rect), false);
      }
    }
  });

  for (final (count, size) in const [
    (16, Size(360, 300)),
    (24, Size(360, 300)),
    (16, Size(360, 240)),
    (24, Size(360, 240)),
  ]) {
    test('outside labels: $count sections at ${size.width}x${size.height} '
        'stay inside, apart, and joined by their leaders', () {
      final g = _pie(count, size);
      final box = Offset.zero & g.size;
      expect(g.labels, hasLength(count));
      expect(g.outerRadius, greaterThan(0));
      for (final a in g.labels) {
        expect(
          box.inflate(1e-6).contains(a.rect.topLeft) &&
              box.inflate(1e-6).contains(a.rect.bottomRight),
          true,
          reason: '${a.text} ${a.rect} outside $box',
        );
        for (final b in g.labels) {
          if (a.index < b.index) {
            expect(
              a.rect.overlaps(b.rect),
              false,
              reason: '${a.text} ${a.rect} / ${b.text} ${b.rect}',
            );
          }
        }
        final arc = g.arcOf(a.index)!;
        final from = a.leader.first - g.center;
        expect(from.distance, closeTo(g.outerRadius, 1e-6));
        expect(math.atan2(from.dy, from.dx), closeTo(_wrap(arc.mid), 1e-6));
        final end = a.leader.last;
        expect(end.dy, inInclusiveRange(a.rect.top, a.rect.bottom));
        expect(
          (a.rect.left - end.dx).abs() < 8 || (end.dx - a.rect.right).abs() < 8,
          true,
          reason: '${a.text} leader ends at $end, label ${a.rect}',
        );
      }
    });
  }
}

double _wrap(double a) => math.atan2(math.sin(a), math.cos(a));
