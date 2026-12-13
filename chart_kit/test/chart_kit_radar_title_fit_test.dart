import 'dart:math' as math;

import 'package:chart_kit/src/chart_kit_radar_data_set.dart';
import 'package:chart_kit/src/chart_kit_radar_geometry.dart';
import 'package:chart_kit/src/chart_kit_radar_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fonts.dart';

const _en = [
  'Delivery accuracy',
  'Performance',
  'Average order value today',
  'Response time',
  'Customer rating',
  'Cost',
  'Coverage',
  'Speed',
  'Conversion rate',
  'Monthly active users',
  'Repeat purchase rate',
  'Support satisfaction',
];

const _ar = [
  'دقة التسليم',
  'مستوى الأداء',
  'متوسط قيمة الطلب',
  'زمن الاستجابة',
  'تقييم العملاء',
  'التكلفة',
  'التغطية',
  'السرعة',
  'معدل التحويل',
  'المستخدمون النشطون',
  'معدل تكرار الشراء',
  'رضا الدعم',
];

ChartKitRadarGeometry _radar(
  List<String> titles,
  double width, {
  String family = 'Roboto',
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) => ChartKitRadarGeometry(
  size: Size(width, width),
  titles: titles,
  dataSets: [
    ChartKitRadarDataSet(
      values: List.filled(titles.length, 5),
      color: const Color(0xFFCC0000),
    ),
  ],
  min: 0,
  max: 10,
  ticks: 4,
  gridShape: ChartKitRadarGridShape.polygon,
  startAngle: -math.pi / 2,
  clockwise: true,
  style: const ChartKitRadarStyle(),
  // The repo ships no Arabic face. The default test font draws every code
  // point one em wide, about twice an Arabic letter, so the Arabic cases are
  // set at 7 to take roughly the room real text takes at 12.
  titleStyle: TextStyle(
    fontFamily: family,
    fontSize: family == 'FlutterTest' ? 7 : 12,
  ),
  textDirection: direction,
  textScaler: TextScaler.linear(scale),
);

void main() {
  setUpAll(loadRealFonts);

  for (final width in const [360.0, 390.0, 412.0]) {
    for (final count in const [8, 10, 12]) {
      for (final (name, titles, family, dir) in const [
        ('en', _en, 'Roboto', TextDirection.ltr),
        ('ar', _ar, 'FlutterTest', TextDirection.rtl),
      ]) {
        test('$count $name axes at ${width.toInt()} dp: every title is whole, '
            'inside the box and clear of the others', () {
          final g = _radar(
            titles.take(count).toList(),
            width,
            family: family,
            direction: dir,
          );
          final box = Offset.zero & g.size;
          expect(g.radius, greaterThan(0));
          expect(g.titleBoxes, hasLength(count));
          for (final a in g.titleBoxes) {
            expect(
              box.inflate(1e-6).contains(a.rect.topLeft) &&
                  box.inflate(1e-6).contains(a.rect.bottomRight),
              true,
              reason: '${a.text} ${a.rect} outside $box',
            );
            for (final b in g.titleBoxes) {
              if (a.text.compareTo(b.text) < 0) {
                expect(
                  a.rect.overlaps(b.rect),
                  false,
                  reason: '${a.text} ${a.rect} / ${b.text} ${b.rect}',
                );
              }
            }
          }
        });
      }
    }
  }
}
