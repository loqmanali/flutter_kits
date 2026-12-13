import 'package:flutter/widgets.dart';

import 'dev_log_contrast.dart';
import 'dev_log_tone.dart';
import 'dev_log_tone_kind.dart';

/// The status tiles' colours, derived from the ambient scheme: a tint of a
/// base colour over the surface, and a foreground moved towards the scheme's
/// own text colour until it holds 4.5:1 on that tint, on the page and on a
/// card, in light and in dark.
@immutable
final class DevLogTones {
  const DevLogTones._(this._tones);

  /// Derives every tone. [success] and [warning] have no role in a
  /// `ColorScheme`; the rest come from it (`primary`, `error`, `tertiary`,
  /// `outline`, `onSurfaceVariant`).
  factory DevLogTones.derive({
    required Brightness brightness,
    required Color surface,
    required Color card,
    required Color onSurface,
    required Map<DevLogToneKind, Color> bases,
  }) {
    // A touch stronger on dark, where a tint of the same alpha reads weaker.
    final alpha = brightness == Brightness.dark ? 0.24 : 0.16;
    return DevLogTones._({
      for (final entry in bases.entries)
        entry.key: _tone(entry.value, surface, card, onSurface, alpha),
    });
  }

  static DevLogTone _tone(
    Color base,
    Color surface,
    Color card,
    Color text,
    double a,
  ) {
    final background = Color.alphaBlend(base.withValues(alpha: a), surface);
    return DevLogTone(
      background: background,
      // Readable on its own tile, and as a line of text on the page and on
      // the cards of the detail screens.
      foreground: DevLogContrast.ensure(base, [
        background,
        surface,
        card,
      ], text),
    );
  }

  final Map<DevLogToneKind, DevLogTone> _tones;

  /// The tone of [kind].
  DevLogTone operator [](DevLogToneKind kind) => _tones[kind]!;
}
