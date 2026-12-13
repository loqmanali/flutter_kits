import 'package:material_ui/material_ui.dart';

import 'dev_log_contrast.dart';
import 'dev_log_theme.dart';
import 'dev_log_tone.dart';
import 'dev_log_tone_kind.dart';
import 'dev_log_tones.dart';

/// Everything a widget of the log draws with, resolved once per scheme and
/// theme: the geometry ([theme]), the colours ([scheme], [tone]) and the
/// text styles. Monospace is for URLs, headers, bodies and stack traces only.
@immutable
final class DevLogLook {
  const DevLogLook._(this.theme, this.scheme, this._tones);

  static DevLogLook? _last;

  /// The look for [scheme] under [theme] (the last one is reused).
  static DevLogLook resolve(ColorScheme scheme, DevLogTheme theme) {
    final last = _last;
    if (last != null && last.scheme == scheme && last.theme == theme) {
      return last;
    }
    return _last = DevLogLook._(
      theme,
      scheme,
      DevLogTones.derive(
        brightness: scheme.brightness,
        surface: scheme.surface,
        card: scheme.surfaceContainerHighest,
        onSurface: scheme.onSurface,
        bases: {
          DevLogToneKind.ok: theme.success,
          DevLogToneKind.redirect: scheme.outline,
          DevLogToneKind.clientError: theme.warning,
          DevLogToneKind.serverError: scheme.error,
          DevLogToneKind.failed: scheme.error,
          DevLogToneKind.cancelled: scheme.onSurfaceVariant,
          DevLogToneKind.info: scheme.primary,
          DevLogToneKind.bluetooth: scheme.tertiary,
        },
      ),
    );
  }

  final DevLogTheme theme;
  final ColorScheme scheme;
  final DevLogTones _tones;

  static const _fallback = ['Menlo', 'Courier New', 'Courier'];

  /// The tile colours of [kind].
  DevLogTone tone(DevLogToneKind kind) => _tones[kind];

  /// A warning line (amber), readable on the surface.
  Color get warningText => _tones[DevLogToneKind.clientError].foreground;

  /// A problem line, readable on the surface.
  Color get problemText => _tones[DevLogToneKind.serverError].foreground;

  /// The edge and thumb of a switch that is off: the accent mixed into the
  /// surface, only as faint as 3:1 allows.
  Color get switchOff => DevLogContrast.ensure(
    Color.lerp(scheme.surface, scheme.primary, 0.5)!,
    [scheme.surface, scheme.surfaceContainerLow],
    scheme.primary,
    minimum: 3,
  );

  /// White words and glyphs on [dangerBand], in light and in dark.
  Color get bandInk => const Color(0xFFFFFFFF);

  /// The solid red of a destructive confirmation: `scheme.error`, moved
  /// towards black only until [bandInk] holds 4.5:1 on it. A light error of
  /// #DC2626 needs no step (4.83:1).
  Color get dangerBand =>
      DevLogContrast.ensure(scheme.error, [bandInk], scheme.shadow);

  /// Body text of a code block, a URL, a header.
  TextStyle get mono => TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: _fallback,
    fontSize: theme.monoSize,
    height: 1.4,
    color: scheme.onSurface,
  );

  /// The headline of a row (`POST /path`).
  TextStyle get monoBold =>
      mono.copyWith(fontWeight: FontWeight.w700, height: 1.3);

  /// The small line under it: a label, never monospace.
  TextStyle get meta => TextStyle(
    fontSize: theme.metaSize,
    height: 1.35,
    color: scheme.onSurfaceVariant,
  );

  /// A short bold label (a status code, an event kind).
  TextStyle get label => TextStyle(
    fontSize: theme.monoSize,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: scheme.onSurface,
  );
}
