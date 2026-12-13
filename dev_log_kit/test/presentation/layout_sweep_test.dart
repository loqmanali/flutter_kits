// The screens at 360, 390 and 412 dp, in English and Arabic, at text scale
// 1.0 and 2.0, light and dark: nothing overflows, no text is cut or ends in
// an ellipsis, every touch target is at least 48 dp.
import 'dart:async';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dev_log_kit/src/presentation/pages/dev_log_call_page.dart';
import 'package:dev_log_kit/src/presentation/pages/dev_log_event_page.dart';
import 'package:dev_log_kit/src/presentation/pages/dev_log_settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/layout_checks.dart';
import 'support/ui_rig.dart';

void main() {
  for (final width in [360.0, 390.0, 412.0]) {
    for (final locale in ['en', 'ar']) {
      for (final scale in [1.0, 2.0]) {
        for (final brightness in Brightness.values) {
          // Dark is the same layout with other colours: one width of it.
          if (brightness == Brightness.dark && width != 360) {
            continue;
          }
          final name = '$width dp, $locale, x$scale, ${brightness.name}';
          testWidgets(name, (tester) async {
            final ui = UiRig();
            addTearDown(ui.dispose);
            usePhone(tester, width, height: 740);
            await tester.pumpWidget(
              ui.app(
                locale: Locale(locale),
                scale: scale,
                brightness: brightness,
              ),
            );
            ui.addVariety();
            await ui.settle(tester);

            Future<void> check(String where) async {
              await tester.pump();
              expectCleanLayout(tester, '$name, $where');
            }

            await check('app with the bubble and its badge');
            await openLog(tester);
            await check('list, top');
            await tester.scrollUntilVisible(
              find.byKey(const ValueKey(1)),
              300,
              scrollable: find.byType(Scrollable).last,
              maxScrolls: 80,
            );
            await check('list, bottom');

            await tester.scrollUntilVisible(
              find.text(ui.strings(locale).filterButton),
              -300,
              scrollable: find.byType(Scrollable).last,
            );
            await tester.ensureVisible(
              find.text(ui.strings(locale).filterButton),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.text(ui.strings(locale).filterButton));
            await tester.pumpAndSettle();
            await check('filter sheet');
            await tester.tap(
              find.descendant(
                of: find.byType(BottomSheet),
                matching: find.text(ui.strings(locale).filterAll),
              ),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byTooltip(ui.strings(locale).export));
            await tester.pumpAndSettle();
            await check('export sheet');
            await tester.tapAt(const Offset(5, 5));
            await tester.pumpAndSettle();
            await tester.tap(find.text(ui.strings(locale).clear));
            await tester.pumpAndSettle();
            await check('confirm dialog');
            await tester.tap(find.text(ui.strings(locale).cancel));
            await tester.pumpAndSettle();

            Future<void> push(Widget page) async {
              unawaited(
                ui.nav.currentState!.push(
                  MaterialPageRoute<void>(builder: (_) => page),
                ),
              );
              await tester.pumpAndSettle();
            }

            Future<void> back() async {
              await tester.tap(find.byTooltip(ui.strings(locale).back));
              await tester.pumpAndSettle();
            }

            Future<void> pages(String drawn) async {
              for (final (label, page) in [
                ('call 404', const DevLogCallPage(id: 4)),
                ('call 500', const DevLogCallPage(id: 5)),
                ('transport failure', const DevLogCallPage(id: 6)),
                ('waiting call', const DevLogCallPage(id: 7)),
                ('event', const DevLogEventPage(id: 12)),
                ('bluetooth', const DevLogEventPage(id: 11)),
                ('gone', const DevLogCallPage(id: 999)),
              ]) {
                await push(page);
                await check('$label, $drawn');
                if (page is DevLogCallPage && page.id != 999) {
                  await tester.tap(
                    find.byKey(const ValueKey('dev-log-side-request')),
                  );
                  await tester.pumpAndSettle();
                  await check('$label request, $drawn');
                  await tester.tap(find.byTooltip(ui.strings(locale).find));
                  await tester.pumpAndSettle();
                  await tester.enterText(
                    find.byKey(const ValueKey('dev-log-find')),
                    'a',
                  );
                  await tester.pumpAndSettle();
                  await check('$label search, $drawn');
                }
                await back();
              }
            }

            await pages('defaults');
            ui.controller.updateSettings(
              DevLogViewSettings(
                facts: DevLogCallFact.values.toSet(),
                headersOpen: true,
                textSize: 15,
                wrap: false,
                palette: DevLogCodePalette.light,
              ),
            );
            await pages('every fact, headers, 15, no wrap');

            await push(const DevLogSettingsPage());
            await check('settings');
            for (final name in ['facts', 'side', 'depth', 'palette', 'size']) {
              final row = find.byKey(ValueKey('dev-log-setting-$name'));
              await tester.ensureVisible(row);
              await tester.pumpAndSettle();
              await tester.tap(row);
              await tester.pumpAndSettle();
              await check('$name sheet');
              await tester.tapAt(const Offset(5, 5));
              await tester.pumpAndSettle();
            }
            await tester.drag(
              find.byType(ListView).last,
              const Offset(0, -900),
            );
            await tester.pumpAndSettle();
            await check('settings, bottom');
          });
        }
      }
    }
  }
}
