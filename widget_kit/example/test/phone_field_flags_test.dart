// Lives in the example app because only a consumer's bundle has the
// `packages/widget_kit/...` keys a real app resolves.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// ignore: implementation_imports
import 'package:widget_kit/src/inputs/phone_field/country_flag_image.dart';
import 'package:widget_kit/widget_kit.dart';

void main() {
  testWidgets('every country flag loads from the configured asset', (
    tester,
  ) async {
    final missing = <String>[];
    for (final country in countries) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CountryFlagImage(country: country, width: 24),
        ),
      );
      final key =
          (tester.widget<Image>(find.byType(Image)).image as AssetImage).keyName;
      await tester.runAsync(() async {
        try {
          await rootBundle.load(key);
        } on FlutterError {
          missing.add(key);
        }
      });
      tester.takeException();
    }
    expect(missing, isEmpty);
  });
}
