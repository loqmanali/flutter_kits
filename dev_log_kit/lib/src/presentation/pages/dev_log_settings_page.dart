import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../sheets/dev_log_choice_sheet.dart';
import '../sheets/dev_log_facts_sheet.dart';
import '../widgets/dev_log_code_swatch.dart';
import '../widgets/dev_log_page_frame.dart';
import '../widgets/dev_log_setting_group.dart';
import '../widgets/dev_log_setting_row.dart';

/// How a call's page is drawn. Everything but "show secrets" is kept.
class DevLogSettingsPage extends StatelessWidget {
  const DevLogSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.devLog;
    final s = context.devStrings;
    return DevLogPageFrame(
      title: s.settingsTitle,
      body: ListenableBuilder(
        listenable: Listenable.merge([
          controller.settings,
          controller.revealSecrets,
        ]),
        builder: (context, _) => _Settings(controller: controller),
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.controller});

  final DevLogController controller;

  /// Changes the settings as they are now, not as this build drew them.
  void _set(DevLogViewSettings Function(DevLogViewSettings) change) =>
      controller.updateSettings(change(controller.settings.value));

  Future<void> _choose<T>(
    BuildContext context, {
    required String title,
    required Map<T, String> options,
    required T current,
    required DevLogViewSettings Function(DevLogViewSettings, T) apply,
    Map<T, Widget> leading = const {},
  }) async {
    final chosen = await DevLogChoiceSheet.show<T>(
      context,
      title: title,
      options: options,
      current: current,
      leading: leading,
    );
    if (chosen != null) {
      _set((now) => apply(now, chosen));
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    final v = controller.settings.value;
    final reveal = controller.revealSecrets;
    final sides = {false: s.tabRequest, true: s.tabResponse};
    final depths = {
      for (final d in DevLogViewSettings.depths)
        d: d == DevLogViewSettings.allLevels ? s.depthAll : '$d',
    };
    final sizes = {for (final z in DevLogViewSettings.textSizes) z: '$z'};
    final palettes = {
      DevLogCodePalette.light: s.paletteLight,
      DevLogCodePalette.navy: s.paletteNavy,
      DevLogCodePalette.black: s.paletteBlack,
    };
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        look.theme.spaceMd,
        0,
        look.theme.spaceMd,
        look.theme.spaceXl,
      ),
      children: [
        DevLogSettingGroup(
          title: s.groupTop,
          rows: [
            DevLogSettingRow.choice(
              key: const ValueKey('dev-log-setting-facts'),
              label: s.topFacts,
              value: s.ofTotal(v.facts.length, DevLogCallFact.values.length),
              onTap: () => unawaited(DevLogFactsSheet.show(context)),
            ),
          ],
        ),
        DevLogSettingGroup(
          title: s.groupOpening,
          rows: [
            DevLogSettingRow.choice(
              key: const ValueKey('dev-log-setting-side'),
              label: s.opensOn,
              value: sides[v.openResponse]!,
              onTap: () => unawaited(
                _choose<bool>(
                  context,
                  title: s.opensOn,
                  options: sides,
                  current: v.openResponse,
                  apply: (now, x) => now.copyWith(openResponse: x),
                ),
              ),
            ),
            DevLogSettingRow.toggle(
              key: const ValueKey('dev-log-setting-headers'),
              label: s.headersAuto,
              on: v.headersOpen,
              onTap: () => _set((n) => n.copyWith(headersOpen: !n.headersOpen)),
            ),
            DevLogSettingRow.choice(
              key: const ValueKey('dev-log-setting-depth'),
              label: s.jsonDepth,
              value: depths[v.jsonDepth]!,
              onTap: () => unawaited(
                _choose<int>(
                  context,
                  title: s.jsonDepth,
                  options: depths,
                  current: v.jsonDepth,
                  apply: (now, x) => now.copyWith(jsonDepth: x),
                ),
              ),
            ),
          ],
        ),
        DevLogSettingGroup(
          title: s.groupText,
          rows: [
            DevLogSettingRow.choice(
              key: const ValueKey('dev-log-setting-palette'),
              label: s.codeColours,
              value: palettes[v.palette]!,
              onTap: () => unawaited(
                _choose<DevLogCodePalette>(
                  context,
                  title: s.codeColours,
                  options: palettes,
                  current: v.palette,
                  apply: (now, x) => now.copyWith(palette: x),
                  leading: {
                    for (final p in DevLogCodePalette.values)
                      p: DevLogCodeSwatch(look.theme.codeOf(p)),
                  },
                ),
              ),
            ),
            DevLogSettingRow.choice(
              key: const ValueKey('dev-log-setting-size'),
              label: s.textSize,
              value: sizes[v.textSize]!,
              onTap: () => unawaited(
                _choose<int>(
                  context,
                  title: s.textSize,
                  options: sizes,
                  current: v.textSize,
                  apply: (now, x) => now.copyWith(textSize: x),
                ),
              ),
            ),
            DevLogSettingRow.toggle(
              key: const ValueKey('dev-log-setting-wrap'),
              label: s.wrapLines,
              on: v.wrap,
              onTap: () => _set((n) => n.copyWith(wrap: !n.wrap)),
            ),
          ],
        ),
        DevLogSettingGroup(
          title: s.groupSession,
          rows: [
            DevLogSettingRow.toggle(
              key: const ValueKey('dev-log-setting-reveal'),
              label: s.revealSecrets,
              on: reveal.value,
              onTap: () => reveal.value = !reveal.value,
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.all(look.theme.spaceXs),
          child: Text(s.notSaved, style: look.meta.copyWith(fontSize: 13)),
        ),
      ],
    );
  }
}
