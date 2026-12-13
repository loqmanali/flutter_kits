import 'package:dev_log_kit/src/presentation/bubble/dev_log_bubble.dart';
import 'package:dev_log_kit/src/presentation/call/dev_log_side_switch.dart';
import 'package:dev_log_kit/src/presentation/sheets/dev_log_option_tile.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_button.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_icon_button.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_row_frame.dart';
import 'package:dev_log_kit/src/presentation/widgets/dev_log_setting_row.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// What is wrong with the screen as drawn, one line each: an exception, a
/// text cut by a line limit or an ellipsis, a touch target under 48 dp.
List<String> layoutProblems(WidgetTester tester) {
  final problems = <String>[];
  final exception = tester.takeException();
  if (exception != null) {
    problems.add('exception: ${exception.toString().split('\n').first}');
  }
  void visit(RenderObject node) {
    if (node is RenderOffstage && node.offstage) {
      return;
    }
    if (node is RenderParagraph && node.hasSize) {
      final text = node.text.toPlainText();
      final limited = node.maxLines != null || !node.softWrap;
      if (node.overflow == TextOverflow.ellipsis && limited) {
        problems.add('ellipsis on "$text"');
      }
      if (node.didExceedMaxLines) {
        problems.add('cut by maxLines: "$text"');
      }
      if (limited &&
          node.overflow != TextOverflow.visible &&
          node.getMaxIntrinsicWidth(double.infinity) > node.size.width + 0.5) {
        problems.add('single line wider than its box: "$text"');
      }
    }
    node.visitChildren(visit);
  }

  final root = tester.binding.rootElement?.renderObject;
  if (root != null) {
    visit(root);
  }
  void floor(String what, Finder finder, {bool width = true}) {
    for (final e in finder.evaluate()) {
      final size = tester.getSize(find.byWidget(e.widget));
      if (size.height < 47.99 || (width && size.width < 47.99)) {
        problems.add('$what is ${size.width}x${size.height}');
      }
    }
  }

  floor('button', find.byType(DevLogButton));
  floor('icon button', find.byType(DevLogIconButton));
  floor('option', find.byType(DevLogOptionTile));
  floor('bubble', find.byType(DevLogBubble));
  floor('setting', find.byType(DevLogSettingRow));
  floor(
    'side segment',
    find.descendant(
      of: find.byType(DevLogSideSwitch),
      matching: find.byType(InkWell),
    ),
  );
  for (final frame in find.byType(DevLogRowFrame).evaluate()) {
    final touch = find.descendant(
      of: find.byWidget(frame.widget),
      matching: find.byType(InkWell),
    );
    floor('row', touch.first);
  }
  return problems;
}

/// Fails with every problem of [where], so one run reports the lot.
void expectCleanLayout(WidgetTester tester, String where) {
  final problems = layoutProblems(tester);
  if (problems.isNotEmpty) {
    fail('$where:\n  ${problems.toSet().join('\n  ')}');
  }
}
