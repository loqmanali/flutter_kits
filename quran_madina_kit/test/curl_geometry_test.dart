import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_madina_kit/src/page_turn/curl_geometry.dart';

void main() {
  const size = Size(354, 570);
  test('stationary corner keeps the live page without a folded mesh', () {
    expect(curlStrips(size, Offset.zero, Offset.zero), isEmpty);
  });
  test(
      'diagonal curl partitions the complete source page without losing text area',
      () {
    final strips = curlStrips(size, Offset.zero, const Offset(145, 170));
    double area = 0;
    for (final strip in strips) {
      final p = strip.source;
      double cross = 0;
      for (var i = 0; i < p.length; i++) {
        final a = p[i], b = p[(i + 1) % p.length];
        cross += a.dx * b.dy - b.dx * a.dy;
      }
      area += cross.abs() / 2;
      for (final p in [...strip.source, ...strip.projected]) {
        expect(p.dx.isFinite && p.dy.isFinite, isTrue);
      }
    }
    expect(area, closeTo(size.width * size.height, .001));
    expect(strips.any((s) => s.back), isTrue);
    expect(strips.any((s) => !s.back), isTrue);
  });
  test('top and bottom gestures produce mirrored folds', () {
    final top = curlStrips(size, Offset.zero, const Offset(160, 190));
    final bottom =
        curlStrips(size, const Offset(0, 570), const Offset(160, 380));
    final topArea = top
        .where((s) => s.back)
        .expand((s) => s.projected)
        .map((p) => p.dy)
        .toList()
      ..sort();
    final bottomArea = bottom
        .where((s) => s.back)
        .expand((s) => s.projected)
        .map((p) => 570 - p.dy)
        .toList()
      ..sort();
    expect(topArea.length, bottomArea.length);
    for (var i = 0; i < topArea.length; i++) {
      expect(topArea[i], closeTo(bottomArea[i], .001));
    }
  });
}
