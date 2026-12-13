import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_madina_kit/quran_madina_kit.dart';

@immutable
class ReaderSettings {
  const ReaderSettings({
    this.page = 3,
    this.font = 'Hafs',
    this.themeMode = ThemeMode.system,
  });
  final int page;
  final String font;
  final ThemeMode themeMode;
  ReaderSettings copyWith({int? page, String? font, ThemeMode? themeMode}) =>
      ReaderSettings(
        page: page ?? this.page,
        font: font ?? this.font,
        themeMode: themeMode ?? this.themeMode,
      );
}

final readerProvider = NotifierProvider<_ReaderNotifier, ReaderSettings>(
  _ReaderNotifier.new,
);

class _ReaderNotifier extends Notifier<ReaderSettings> {
  @override
  ReaderSettings build() => const ReaderSettings();
  void page(int value) => state = state.copyWith(page: value.clamp(1, 604));
  void font(String value) => state = state.copyWith(font: value);
  void mode(ThemeMode value) => state = state.copyWith(themeMode: value);
}

final readerManifestProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final data = await MadinaAssetSource().loadJson(
    'db/Madina05-Hafs-16px/manifest.json',
  );
  if (data == null) throw StateError('تعذّر تحميل بيانات المصحف');
  return data;
});
String arabicNumber(int value) => value.toString().replaceAllMapped(
  RegExp('[0-9]'),
  (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);
