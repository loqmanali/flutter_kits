import 'dart:developer' as developer;

import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

/// Starts the Maps SDK's first-map-shown work (renderer load from Play
/// services) ahead of time so the first real map opens faster.
///
/// Android only; a no-op elsewhere. Safe to call more than once, never throws,
/// and does not need a key. Do not await it on a startup path.
///
/// `initializeWithRenderer` is deliberately not called: it throws if called
/// twice or after a map exists, and warm-up needs no renderer choice.
Future<void> warmUpGoogleMaps() => _warmup ??= _run();

Future<void>? _warmup;

Future<void> _run() async {
  final platform = GoogleMapsFlutterPlatform.instance;
  if (platform is! GoogleMapsFlutterAndroid) return;
  try {
    await platform.warmup();
  } on Object catch (error, stack) {
    developer.log(
      'Maps warm-up failed (ignored)',
      name: 'google_maps_kit',
      error: error,
      stackTrace: stack,
    );
  }
}
