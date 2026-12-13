import 'package:material_ui/material_ui.dart';

import 'countries.dart';

/// A country's bundled flag PNG, used on web where the emoji font has no flag
/// glyphs.
class CountryFlagImage extends StatelessWidget {
  const CountryFlagImage({
    super.key,
    required this.country,
    required this.width,
    this.height,
    this.fit,
  });

  final Country country;
  final double width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/flags/${country.code.toLowerCase()}.png',
      package: 'widget_kit',
      width: width,
      height: height,
      fit: fit,
    );
  }
}
