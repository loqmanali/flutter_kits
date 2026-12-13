// spec: WOO-7, WOO-20, WOO-21
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';
import 'route_store.dart';

const order = <String, Object?>{
  'id': 12,
  'number': '12',
  'status': 'processing',
  'total': '32.40',
  'currency': 'USD',
  'billing': {'first_name': 'Test', 'last_name': 'Shopper'},
};

void main() {
  testWidgets('typed keys list orders and change a status', (tester) async {
    final store = RouteStore()
      ..routes.addAll({
        'GET orders': [order],
        'PUT orders/12': {...order, 'status': 'completed'},
      });
    await pumpApp(tester, store);
    await tapAndSettle(tester, find.text('Store owner: admin'));
    await tester.enterText(find.byKey(const ValueKey('key')), 'ck_test_0000');
    await tester.enterText(
      find.byKey(const ValueKey('secret')),
      'cs_test_0000',
    );
    await tapAndSettle(tester, find.text('Connect'));

    expect(find.textContaining('store owner’s app only'), findsOneWidget);
    expect(find.text('32.40 USD · processing'), findsOneWidget);
    expect(
      store.sent('GET orders').headers['Authorization'],
      'Basic ${base64Encode(utf8.encode('ck_test_0000:cs_test_0000'))}',
    );

    await tapAndSettle(tester, find.byTooltip('Change status'));
    await tapAndSettle(tester, find.text('completed'));
    expect(store.sent('PUT orders/12').data, {'status': 'completed'});
    expect(find.text('32.40 USD · completed'), findsOneWidget);
  });
}
