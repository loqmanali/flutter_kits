import 'dart:math' as math;
import 'dart:ui';

/// WCAG contrast arithmetic for the log's own colours.
abstract final class DevLogContrast {
  /// Contrast ratio of [a] on [b], 1 to 21.
  static double ratio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  /// [color] moved towards [toward] in small steps until it reaches [minimum]
  /// against every one of [grounds]; [toward] itself when no step is enough.
  static Color ensure(
    Color color,
    List<Color> grounds,
    Color toward, {
    double minimum = 4.5,
  }) {
    for (var t = 0.0; t <= 1.0; t += 0.05) {
      final candidate = Color.lerp(color, toward, t)!;
      if (grounds.every((g) => ratio(candidate, g) >= minimum)) {
        return candidate;
      }
    }
    return toward;
  }
}
