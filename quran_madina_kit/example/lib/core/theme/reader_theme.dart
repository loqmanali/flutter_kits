import 'package:material_ui/material_ui.dart';
import 'reader_palette.dart';
import 'reader_space.dart';

abstract final class ReaderTheme {
  static ThemeData create(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff304d3f),
          brightness: brightness,
        ).copyWith(
          surface: dark ? const Color(0xff1d2b24) : const Color(0xffeeece0),
          onSurface: dark ? const Color(0xffedeedf) : const Color(0xff273b32),
          primary: dark ? const Color(0xffb8cfb4) : const Color(0xff304d3f),
          onPrimary: dark ? const Color(0xff1d2b24) : const Color(0xfffffdf2),
        );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      extensions: [dark ? ReaderPalette.dark : ReaderPalette.light],
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme.copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(96, ReaderSpace.target),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ReaderSpace.small),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(96, ReaderSpace.target),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(ReaderSpace.target),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
      ),
    );
  }
}
