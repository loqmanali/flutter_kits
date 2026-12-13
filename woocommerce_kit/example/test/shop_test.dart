// spec: WOO-7, WOO-11, WOO-13
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/support/fixtures.dart';
import 'pump_app.dart';
import 'route_store.dart';

const emptyCart = <String, Object?>{'items': <Object?>[]};

/// The variation that `variableProduct` lists, as `GET products/91` sends it.
final variation = Map<String, Object?>.of(product)
  ..addAll({'id': 91, 'type': 'variation'});

RouteStore shop() => RouteStore()
  ..routes.addAll({
    'GET products': [variableProduct],
    'GET products/91': variation,
    'GET cart': emptyCart,
    'POST cart/add-item': cart,
    'POST cart/update-item': cart,
    'POST cart/remove-item': emptyCart,
    'POST cart/apply-coupon': (
      400,
      {'code': 'woocommerce_rest_cart_coupon_error', 'message': 'No such code'},
    ),
    'POST cart/update-customer': cart,
    'POST checkout': checkout,
  });

Future<void> openShop(WidgetTester tester, RouteStore store) async {
  await pumpApp(tester, store);
  await tapAndSettle(tester, find.text('Open shop'));
}

Future<void> addShirt(WidgetTester tester) async {
  await tapAndSettle(tester, find.text('Shirt'));
  // Blue is the store's default; the second attribute is still to choose.
  expect(find.text('Choose the options'), findsOneWidget);
  await tapAndSettle(tester, find.text('Slim'));
  await tapAndSettle(tester, find.text('Add to cart'));
}

Future<void> fillCheckout(WidgetTester tester) async {
  await tapAndSettle(tester, find.byTooltip('Cart'));
  await tapAndSettle(tester, find.text('Checkout'));
  for (final name in ['first', 'last', 'email', 'phone', 'address', 'city']) {
    await tester.enterText(find.byKey(ValueKey(name)), 'x@example.com');
  }
  await tester.enterText(find.byKey(const ValueKey('country')), 'us');
}

void main() {
  testWidgets('variation, cart, then a cash on delivery order', (tester) async {
    final store = shop();
    await openShop(tester, store);
    expect(find.text(r'$15.00 – $25.00'), findsOneWidget);

    await addShirt(tester);
    expect(store.sent('POST cart/add-item').data, {
      'id': 91,
      'quantity': 1,
      'variation': [
        {'attribute': 'pa_color', 'value': 'blue'},
        {'attribute': 'Fit', 'value': 'Slim'},
      ],
    });

    await fillCheckout(tester);
    expect(find.text(r'$32.40'), findsOneWidget);
    await tapAndSettle(tester, find.text('Place order (cash on delivery)'));

    final body = store.sent('POST checkout').data as Map;
    expect(body['payment_method'], 'cod');
    expect(body['expected_total'], '3240');
    expect((body['billing_address'] as Map)['country'], 'US');
    expect(find.text('Order 146'), findsOneWidget);
  });

  testWidgets('a changed total is shown and nothing is ordered', (
    tester,
  ) async {
    final store = shop()
      ..routes['POST cart/update-customer'] = {
        ...cart,
        'totals': {...money, 'total_price': '4540'},
      };
    await openShop(tester, store);
    await addShirt(tester);
    await fillCheckout(tester);
    await tapAndSettle(tester, find.text('Place order (cash on delivery)'));

    expect(store.wasSent('POST checkout'), isFalse);
    expect(find.text(r'$45.40'), findsOneWidget);
    expect(find.textContaining('The cart changed'), findsOneWidget);
  });

  testWidgets('quantity, coupon error, remove, empty cart', (tester) async {
    final store = shop()..routes['GET cart'] = cart;
    await openShop(tester, store);
    await tapAndSettle(tester, find.byTooltip('Cart'));

    await tapAndSettle(tester, find.byTooltip('More'));
    expect(store.sent('POST cart/update-item').data, {
      'key': cartItem['key'],
      'quantity': 3,
    });

    await tester.enterText(find.byKey(const ValueKey('code')), 'nope');
    await tapAndSettle(tester, find.text('Apply coupon'));
    expect(find.text('No such code'), findsOneWidget);
    expect(find.text('Beanie – Red'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Remove'));
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('a failed list shows the typed message and retries', (
    tester,
  ) async {
    final store = shop()
      ..routes['GET products'] = (500, {'message': 'database'});
    await openShop(tester, store);
    expect(
      find.text('The store has a problem. Try again later.'),
      findsOneWidget,
    );

    store.routes['GET products'] = <Object?>[];
    await tapAndSettle(tester, find.text('Retry'));
    expect(find.text('No products'), findsOneWidget);
  });
}
