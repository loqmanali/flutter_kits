import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toast_kit/toast_kit.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('nothing around a toast clips its card shadow', (tester) async {
    final host = await pumpToastApp(tester, home: const SizedBox());
    host.currentState!.show(const ToastRequest(title: 'Saved', duration: null));
    await pumpUntilShown(tester);

    final card = find.ancestor(
      of: find.text('Saved'),
      matching: find.byType(Material),
    );
    // Only the clips between the card and the host matter: a clip that hugs
    // the card cuts off everything its elevation paints outside it.
    expect(
      find.ancestor(of: card.first, matching: find.byType(ClipRect)),
      findsNothing,
    );
  });

  testWidgets('the toast still grows in from no height', (tester) async {
    final host = await pumpToastApp(tester, home: const SizedBox());
    host.currentState!.show(const ToastRequest(title: 'Saved', duration: null));
    double height() => tester
        .getSize(
          find
              .ancestor(
                of: find.text('Saved'),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .height;
    await tester.pump();
    final start = height();
    await tester.pump(const Duration(milliseconds: 250));
    expect(start, lessThan(height()));
  });
}
