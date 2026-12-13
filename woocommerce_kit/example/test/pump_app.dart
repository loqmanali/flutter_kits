import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit_example/main.dart';
import 'package:woocommerce_kit_example/shared/dio_provider.dart';

import 'route_store.dart';

Future<void> pumpApp(WidgetTester tester, RouteStore store) async {
  // Tall enough for the whole checkout form.
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ExampleApp(
      overrides: [
        dioProvider.overrideWithValue(Dio()..httpClientAdapter = store),
      ],
    ),
  );
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
