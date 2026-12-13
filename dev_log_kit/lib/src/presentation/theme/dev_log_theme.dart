import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../controller/dev_log_view_settings.dart';
import 'dev_log_code_colors.dart';

/// The log's own geometry, motion and base hues. Optional: a host that adds
/// none to its `ThemeData` (or to `DevLogHost(theme:)`) gets [defaults].
/// Colours are not here: they come from the ambient `ColorScheme`, except the
/// two hues a scheme has no role for ([success], [warning]); the status tones
/// are derived from them with the contrast held (see `DevLogTones`).
@immutable
final class DevLogTheme extends ThemeExtension<DevLogTheme> {
  const DevLogTheme({
    this.spaceXs = 4,
    this.spaceSm = 8,
    this.spaceMd = 12,
    this.spaceLg = 16,
    this.spaceXl = 24,
    this.radiusSm = 8,
    this.radiusMd = 12,
    this.minTap = 48,
    this.dialogRadius = 24,
    this.dialogMaxWidth = 360,
    this.gutterWidth = 46,
    this.tileMinHeight = 26,
    this.bubbleSize = 52,
    this.bubbleDisc = 46,
    this.badgeMin = 20,
    this.monoSize = 12,
    this.metaSize = 11,
    this.revealDuration = const Duration(milliseconds: 320),
    this.settleDuration = const Duration(milliseconds: 280),
    this.popDuration = const Duration(milliseconds: 240),
    this.success = const Color(0xFF2E7D32),
    this.warning = const Color(0xFFB26A00),
    this.code = const DevLogCodeColors(),
    this.codeLight = DevLogCodeColors.light,
    this.codeBlack = DevLogCodeColors.black,
  });

  /// The numbers the log uses when nothing else is stated.
  static const defaults = DevLogTheme();

  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double radiusSm;
  final double radiusMd;

  /// The least height of a row, a button and a sheet option.
  final double minTap;

  /// Corners and greatest width of a confirmation's card.
  final double dialogRadius;
  final double dialogMaxWidth;

  /// Width of the start column of a row (status tile and entry number).
  final double gutterWidth;

  /// The least height of a status tile; it grows with the text scale.
  final double tileMinHeight;

  /// The bubble's touch area, and the drawn disc inside it.
  final double bubbleSize;
  final double bubbleDisc;

  /// The least width and height of the unseen-problems badge.
  final double badgeMin;

  /// Font sizes of code-like text and of its small meta lines.
  final double monoSize;
  final double metaSize;

  /// The log opening from the bubble, and closing back.
  final Duration revealDuration;

  /// The bubble settling on an edge.
  final Duration settleDuration;

  /// The badge popping when the count grows.
  final Duration popDuration;

  /// Base hue of a 2xx answer.
  final Color success;

  /// Base hue of a 4xx answer and of a warning line.
  final Color warning;

  /// The Headers and Body blocks of a call: navy ([code]), light and black.
  final DevLogCodeColors code;
  final DevLogCodeColors codeLight;
  final DevLogCodeColors codeBlack;

  /// The colours of [palette].
  DevLogCodeColors codeOf(DevLogCodePalette palette) => switch (palette) {
    DevLogCodePalette.light => codeLight,
    DevLogCodePalette.navy => code,
    DevLogCodePalette.black => codeBlack,
  };

  @override
  DevLogTheme copyWith({
    Color? success,
    Color? warning,
    DevLogCodeColors? code,
    DevLogCodeColors? codeLight,
    DevLogCodeColors? codeBlack,
  }) => DevLogTheme(
    spaceXs: spaceXs,
    spaceSm: spaceSm,
    spaceMd: spaceMd,
    spaceLg: spaceLg,
    spaceXl: spaceXl,
    radiusSm: radiusSm,
    radiusMd: radiusMd,
    minTap: minTap,
    dialogRadius: dialogRadius,
    dialogMaxWidth: dialogMaxWidth,
    gutterWidth: gutterWidth,
    tileMinHeight: tileMinHeight,
    bubbleSize: bubbleSize,
    bubbleDisc: bubbleDisc,
    badgeMin: badgeMin,
    monoSize: monoSize,
    metaSize: metaSize,
    revealDuration: revealDuration,
    settleDuration: settleDuration,
    popDuration: popDuration,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    code: code ?? this.code,
    codeLight: codeLight ?? this.codeLight,
    codeBlack: codeBlack ?? this.codeBlack,
  );

  @override
  DevLogTheme lerp(ThemeExtension<DevLogTheme>? other, double t) {
    if (other is! DevLogTheme) {
      return this;
    }
    double mix(double a, double b) => lerpDouble(a, b, t)!;
    return DevLogTheme(
      spaceXs: mix(spaceXs, other.spaceXs),
      spaceSm: mix(spaceSm, other.spaceSm),
      spaceMd: mix(spaceMd, other.spaceMd),
      spaceLg: mix(spaceLg, other.spaceLg),
      spaceXl: mix(spaceXl, other.spaceXl),
      radiusSm: mix(radiusSm, other.radiusSm),
      radiusMd: mix(radiusMd, other.radiusMd),
      minTap: mix(minTap, other.minTap),
      dialogRadius: mix(dialogRadius, other.dialogRadius),
      dialogMaxWidth: mix(dialogMaxWidth, other.dialogMaxWidth),
      gutterWidth: mix(gutterWidth, other.gutterWidth),
      tileMinHeight: mix(tileMinHeight, other.tileMinHeight),
      bubbleSize: mix(bubbleSize, other.bubbleSize),
      bubbleDisc: mix(bubbleDisc, other.bubbleDisc),
      badgeMin: mix(badgeMin, other.badgeMin),
      monoSize: mix(monoSize, other.monoSize),
      metaSize: mix(metaSize, other.metaSize),
      revealDuration: t < 0.5 ? revealDuration : other.revealDuration,
      settleDuration: t < 0.5 ? settleDuration : other.settleDuration,
      popDuration: t < 0.5 ? popDuration : other.popDuration,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      code: t < 0.5 ? code : other.code,
      codeLight: t < 0.5 ? codeLight : other.codeLight,
      codeBlack: t < 0.5 ? codeBlack : other.codeBlack,
    );
  }
}
