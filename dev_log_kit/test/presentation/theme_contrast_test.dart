// Every text and glyph pair the log draws holds its contrast, in light and
// dark, for more than one seed.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dev_log_kit/src/presentation/theme/dev_log_contrast.dart';
import 'package:dev_log_kit/src/presentation/theme/dev_log_look.dart';
import 'package:dev_log_kit/src/presentation/theme/dev_log_tone_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/ui_rig.dart';

void main() {
  const seeds = [0xFF1565C0, 0xFF6750A4, 0xFFB3261E, 0xFF00796B, 0xFFFFB300];
  final schemes = {
    for (final seed in seeds)
      for (final b in Brightness.values)
        '${seed.toRadixString(16)} ${b.name}': ColorScheme.fromSeed(
          seedColor: Color(seed),
          brightness: b,
        ),
  };

  void atLeast(String what, Color a, Color b, double min) => expect(
    DevLogContrast.ratio(a, b),
    greaterThanOrEqualTo(min),
    reason: what,
  );

  group('text 4.5:1, glyphs 3:1', () {
    schemes.forEach((name, scheme) {
      test(name, () {
        final look = DevLogLook.resolve(scheme, DevLogTheme.defaults);
        for (final kind in DevLogToneKind.values) {
          final tone = look.tone(kind);
          atLeast('$kind tile', tone.foreground, tone.background, 4.5);
          for (final ground in [
            scheme.surface,
            scheme.surfaceContainerHighest,
          ]) {
            atLeast('$kind as a line', tone.foreground, ground, 4.5);
          }
        }
        for (final ground in [
          scheme.surface,
          scheme.surfaceContainerHighest,
          scheme.surfaceContainer,
        ]) {
          atLeast('meta', scheme.onSurfaceVariant, ground, 4.5);
          atLeast('body', scheme.onSurface, ground, 4.5);
        }
        atLeast('warning line', look.warningText, scheme.surface, 4.5);
        atLeast('problem line', look.problemText, scheme.surface, 4.5);
        atLeast('badge text', scheme.onError, scheme.error, 4.5);
        atLeast(
          'bubble glyph',
          scheme.onInverseSurface,
          scheme.inverseSurface,
          3,
        );
        atLeast('selected chip', scheme.onPrimary, scheme.primary, 4.5);
        atLeast(
          'outlined button',
          scheme.primary,
          scheme.surfaceContainer,
          4.5,
        );
        atLeast(
          'destructive button',
          scheme.error,
          scheme.surfaceContainer,
          4.5,
        );
        atLeast('filled destructive', look.bandInk, look.dangerBand, 4.5);
        atLeast('check mark', scheme.primary, scheme.surface, 3);
      });
    });
  });

  test('every code palette holds 4.5:1, also on a search hit', () {
    final recorded = {
      DevLogCodePalette.navy: '16.90 9.95 10.82 11.78 9.19 9.26',
      DevLogCodePalette.black: '21.00 12.37 13.44 14.64 11.42 11.50',
      DevLogCodePalette.light: '17.91 11.43 6.37 6.50 6.58 7.24',
    };
    for (final palette in DevLogCodePalette.values) {
      final colors = DevLogTheme.defaults.codeOf(palette);
      for (final ground in [colors.ground, colors.found]) {
        for (final ink in colors.inks) {
          atLeast('${palette.name}: $ink on $ground', ink, ground, 4.5);
        }
      }
      // The ratios the theme records.
      expect(
        [
          for (final ink in colors.inks)
            DevLogContrast.ratio(ink, colors.ground).toStringAsFixed(2),
        ].join(' '),
        recorded[palette],
        reason: palette.name,
      );
    }
  });

  test('a switch that is off: edge and thumb 3:1 on its track and sheet', () {
    schemes.forEach((name, scheme) {
      final off = DevLogLook.resolve(scheme, DevLogTheme.defaults).switchOff;
      atLeast('$name track', off, scheme.surface, 3);
      atLeast('$name sheet', off, scheme.surfaceContainerLow, 3);
    });
  });

  test('a chip is not a cluster of colours alone', () {
    // The tones differ from one another, so no two classes share a tile.
    final look = DevLogLook.resolve(schemes.values.first, DevLogTheme.defaults);
    final seen = <Color>{};
    for (final kind in [
      DevLogToneKind.ok,
      DevLogToneKind.clientError,
      DevLogToneKind.serverError,
      DevLogToneKind.info,
    ]) {
      expect(seen.add(look.tone(kind).background), isTrue, reason: '$kind');
    }
  });

  test('1xx is information, never success', () {
    final rig = UiRig();
    addTearDown(rig.dispose);
    DevLogToneKind kind(
      int? status, {
      CallPhase phase = CallPhase.done,
      bool cancelled = false,
    }) {
      final id = rig.addCall(
        status: status,
        phase: phase,
        cancelled: cancelled,
      );
      return DevLogToneKind.ofCall(rig.rig.store[id]! as ApiCall);
    }

    expect(kind(101), DevLogToneKind.info);
    expect(kind(204), DevLogToneKind.ok);
    expect(kind(302), DevLogToneKind.redirect);
    expect(kind(404), DevLogToneKind.clientError);
    expect(kind(503), DevLogToneKind.serverError);
    expect(kind(null, phase: CallPhase.failed), DevLogToneKind.failed);
    expect(kind(null, phase: CallPhase.sent), DevLogToneKind.info);
    expect(kind(null, cancelled: true), DevLogToneKind.cancelled);
    AppEvent event(DevEventKind k) =>
        AppEvent(id: 1, at: DateTime(2026), kind: k, message: 'm');
    expect(
      DevLogToneKind.ofEvent(event(DevEventKind.bluetooth)),
      DevLogToneKind.bluetooth,
    );
    expect(
      DevLogToneKind.ofEvent(event(DevEventKind.error)),
      DevLogToneKind.serverError,
    );
    expect(
      DevLogToneKind.ofEvent(event(DevEventKind.failure)),
      DevLogToneKind.failed,
    );
    expect(
      DevLogToneKind.ofEvent(event(DevEventKind.navigation)),
      DevLogToneKind.info,
    );
  });

  test('a host can override the geometry and the base hues', () {
    final scheme = schemes.values.first;
    final look = DevLogLook.resolve(
      scheme,
      DevLogTheme.defaults.copyWith(success: const Color(0xFF00AA00)),
    );
    final tone = look.tone(DevLogToneKind.ok);
    atLeast('custom success', tone.foreground, tone.background, 4.5);
  });
}
