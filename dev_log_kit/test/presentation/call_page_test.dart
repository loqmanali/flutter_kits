// The call page: folding, search inside folded nodes, a large body built
// lazily, and the settings that draw it.
import 'dart:convert';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dev_log_kit/src/presentation/call/dev_log_code_doc.dart';
import 'package:dev_log_kit/src/presentation/call/dev_log_code_line.dart';
import 'package:dev_log_kit/src/presentation/theme/dev_log_code_colors.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_code_swatch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

const _pretty = JsonEncoder.withIndent('  ');

void main() {
  late UiRig ui;
  setUp(() => ui = UiRig());
  tearDown(() => ui.dispose());

  Future<void> open(WidgetTester tester, String body) async {
    usePhone(tester, 390);
    ui.addCall(body: body);
    await tester.pumpWidget(ui.app());
    await ui.settle(tester);
    await openLog(tester);
    await openEntry(tester, 1);
  }

  final nested = _pretty.convert({
    'a': {
      'b': {
        'c': {'deep': 'needle'},
      },
    },
    'empty': <String, Object?>{},
  });

  test('folding follows the depth, and a cut body still folds', () {
    final doc = DevLogCodeDoc.parse(nested);
    String shown(int depth) =>
        doc.visible(depth, const {}).map((i) => doc.lines[i].trim()).join('|');
    expect(shown(1), '{|"a": {|"empty": {}|}');
    expect(shown(3), contains('"c": {|}'.split('|').first));
    expect(shown(3), isNot(contains('needle')));
    expect(shown(0), contains('"deep": "needle"'));
    expect(doc.foldTail(1), ' … },');

    final cut = DevLogCodeDoc.parse('{\n  "a": {\n    "b": 1');
    expect(cut.visible(1, const {}), [0, 1]);
    expect(cut.foldTail(1), ' …');
  });

  testWidgets('a node folds and unfolds on its line', (tester) async {
    await open(tester, nested);
    expect(find.textContaining('needle', findRichText: true), findsNothing);
    final c = find.textContaining('"c": { … }', findRichText: true);
    await tester.tap(c);
    await tester.pumpAndSettle();
    expect(find.textContaining('needle', findRichText: true), findsOneWidget);
    await tester.tap(find.textContaining('"c": {', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('needle', findRichText: true), findsNothing);
  });

  testWidgets('a large body is built lazily; search opens to the hit', (
    tester,
  ) async {
    final body = _pretty.convert({
      'items': [
        for (var i = 0; i < 1500; i++)
          {
            'id': i,
            'meta': {
              'tag': {'name': i == 1400 ? 'needle-1400' : 'item $i'},
            },
          },
      ],
    });
    expect(body.split('\n').length, greaterThan(9000));
    await open(tester, body);
    expect(find.byType(DevLogCodeLine).evaluate().length, lessThan(60));
    expect(find.textContaining('needle', findRichText: true), findsNothing);

    await tester.tap(find.byTooltip('Search this page'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('dev-log-find')),
      'NEEDLE',
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('needle-1400', findRichText: true).hitTestable(),
      findsOneWidget,
    );
    expect(find.textContaining('1/1'), findsOneWidget);
    expect(find.byType(DevLogCodeLine).evaluate().length, lessThan(80));
    await tester.tap(find.byKey(const ValueKey('dev-log-side-request')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dev-log-find')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings are changed on their screen and drawn', (tester) async {
    await open(tester, nested);
    await tester.tap(find.byKey(const ValueKey('dev-log-settings')));
    await tester.pumpAndSettle();
    expect(find.text('3 of 8'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('dev-log-setting-facts')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dev-log-fact-requestId')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('dev-log-setting-depth')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dev-log-setting-size')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dev-log-setting-headers')));
    await tester.tap(find.byKey(const ValueKey('dev-log-setting-wrap')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Request ID: req-1'), findsOneWidget);
    expect(find.text('Content-Type'), findsOneWidget);
    final line = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('dev-log-line-4')),
        matching: find.byType(Text),
      ),
    );
    expect(line.style!.fontSize, 15);
    expect(line.softWrap, isFalse);
    expect(line.textSpan!.toPlainText(), '"deep": "needle"');
    final stored = ui.controller.loadSetting(DevLogPersistence.viewKey);
    expect(DevLogViewSettings.decode(stored).jsonDepth, 0);
  });

  testWidgets('the block is the theme\'s dark ground, syntax coloured', (
    tester,
  ) async {
    await open(tester, '{\n  "n": 2\n}');
    final colors = DevLogTheme.defaults.code;
    final ground = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('dev-log-line-1')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(ground.color, colors.ground);
    final spans =
        tester
                .widget<Text>(
                  find.descendant(
                    of: find.byKey(const ValueKey('dev-log-line-1')),
                    matching: find.byType(Text),
                  ),
                )
                .textSpan!
            as TextSpan;
    expect(
      [for (final s in spans.children!.cast<TextSpan>()) s.style!.color],
      [colors.key, colors.punctuation, colors.number],
    );
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('a setting value ends the row, in line with the switches, '
        '$locale', (tester) async {
      usePhone(tester, 360);
      await tester.pumpWidget(ui.app(locale: Locale(locale)));
      await openLog(tester);
      await tester.tap(find.byKey(const ValueKey('dev-log-settings')));
      await tester.pumpAndSettle();
      // The distance from the row's end edge to [part].
      double gap(String row, Finder part) {
        final box = find.byKey(ValueKey('dev-log-setting-$row'));
        final outer = tester.getRect(box);
        final inner = tester.getRect(find.descendant(of: box, matching: part));
        return locale == 'ar'
            ? inner.left - outer.left
            : outer.right - inner.right;
      }

      expect(gap('facts', find.byType(Icon)), 12);
      expect(gap('headers', find.byType(Switch)), 12);
    });
  }

  testWidgets('the code colours are picked from swatches and drawn', (
    tester,
  ) async {
    await open(tester, nested);
    await tester.tap(find.byKey(const ValueKey('dev-log-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dev-log-setting-palette')));
    await tester.pumpAndSettle();
    expect(find.byType(DevLogCodeSwatch), findsNWidgets(3));
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    final ground = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('dev-log-line-1')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(ground.color, DevLogCodeColors.light.ground);
    final stored = ui.controller.loadSetting(DevLogPersistence.viewKey);
    expect(DevLogViewSettings.decode(stored).palette, DevLogCodePalette.light);
  });
}
