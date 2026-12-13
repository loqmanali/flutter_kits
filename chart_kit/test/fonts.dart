import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the Roboto that ships with the Flutter SDK so a layout test measures
/// real Latin glyph widths (the default test font draws every glyph one em
/// wide). No Arabic face is loaded.
Future<void> loadRealFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final sdk = Platform.environment['FLUTTER_ROOT'];
  final bytes = await File(
    '$sdk/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  ).readAsBytes();
  await (FontLoader(
    'Roboto',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}
