import 'package:material_ui/material_ui.dart';

@immutable
class ReaderPalette extends ThemeExtension<ReaderPalette> {
  const ReaderPalette({
    required this.paper,
    required this.reverse,
    required this.frame,
  });
  final Color paper, reverse, frame;
  static const light = ReaderPalette(
    paper: Color(0xfff8f5e8),
    reverse: Color(0xfff4f3ed),
    frame: Color(0xff82907a),
  );
  static const dark = ReaderPalette(
    paper: Color(0xff26382f),
    reverse: Color(0xff35453c),
    frame: Color(0xff9ca991),
  );
  @override
  ReaderPalette copyWith({Color? paper, Color? reverse, Color? frame}) =>
      ReaderPalette(
        paper: paper ?? this.paper,
        reverse: reverse ?? this.reverse,
        frame: frame ?? this.frame,
      );
  @override
  ReaderPalette lerp(ReaderPalette? other, double t) => other == null
      ? this
      : ReaderPalette(
          paper: Color.lerp(paper, other.paper, t)!,
          reverse: Color.lerp(reverse, other.reverse, t)!,
          frame: Color.lerp(frame, other.frame, t)!,
        );
}
