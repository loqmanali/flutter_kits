import 'dart:ui';

/// A tinted tile: [foreground] text or glyph on [background].
final class DevLogTone {
  const DevLogTone({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
