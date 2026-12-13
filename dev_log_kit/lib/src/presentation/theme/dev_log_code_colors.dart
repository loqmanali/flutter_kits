import 'dart:ui';

/// The code blocks of a call, the same in a light and a dark app. A
/// `ColorScheme` has no syntax roles, so these are the log's own. The tester
/// picks one of three. Contrast on each ground (ink, key, string, number,
/// masked, punctuation), held by `theme_contrast_test.dart`, which also holds
/// 4.5:1 on [found], the line a search is on:
///
/// * navy: 16.90, 9.95, 10.82, 11.78, 9.19, 9.26
/// * black: 21.00, 12.37, 13.44, 14.64, 11.42, 11.50
/// * light: 17.91, 11.43, 6.37, 6.50, 6.58, 7.24
final class DevLogCodeColors {
  /// The navy block, the default.
  const DevLogCodeColors({
    this.ground = const Color(0xFF0B1B3F),
    this.found = const Color(0xFF24396B),
    this.rule = const Color(0xFF33425F),
    this.edge,
    this.ink = const Color(0xFFFFFFFF),
    this.key = const Color(0xFFA8C8FF),
    this.string = const Color(0xFF8FE0AE),
    this.number = const Color(0xFFFFD08A),
    this.masked = const Color(0xFFFFA8A8),
    this.punctuation = const Color(0xFFB7C0D4),
  });

  static const black = DevLogCodeColors(
    ground: Color(0xFF000000),
    found: Color(0xFF2B3040),
    rule: Color(0xFF2E2E2E),
  );

  static const light = DevLogCodeColors(
    ground: Color(0xFFF8FAFC),
    found: Color(0xFFDCE7FF),
    rule: Color(0xFFE2E8F0),
    edge: Color(0xFFCBD5E1),
    ink: Color(0xFF121212),
    key: Color(0xFF002F87),
    string: Color(0xFF056B2E),
    number: Color(0xFF8A4B00),
    masked: Color(0xFFB01E1E),
    punctuation: Color(0xFF475569),
  );

  final Color ground;
  final Color found;

  /// The hairline between rows (decoration only).
  final Color rule;

  /// The outline of the block; null for a ground that needs none.
  final Color? edge;
  final Color ink;
  final Color key;
  final Color string;
  final Color number;

  /// A masked credential.
  final Color masked;
  final Color punctuation;

  /// Every colour text is drawn in.
  List<Color> get inks => [ink, key, string, number, masked, punctuation];
}
