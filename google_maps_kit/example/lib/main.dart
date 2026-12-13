// Run `flutter create .` here once to add the platform folders, then place your
// own Maps API key as the kit's README describes. Without one the map is grey.
import 'dart:async';

import 'package:google_maps_kit/google_maps_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(home: _Demo()));
  unawaited(warmUpGoogleMaps());
}

const _start = LatLng(51.4779, -0.0015);

class _Demo extends StatefulWidget {
  const _Demo();

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  final ValueNotifier<LatLng> _centre = ValueNotifier(_start);

  @override
  void dispose() {
    _centre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('google_maps_kit')),
      body: Column(
        children: [
          Expanded(
            child: MapCenterPicker(
              initialTarget: _start,
              onCenterChanged: (centre) => _centre.value = centre,
            ),
          ),
          SizedBox(
            height: 160,
            child: ValueListenableBuilder<LatLng>(
              valueListenable: _centre,
              // A new key per centre: the preview's camera is set only once.
              builder: (context, centre, _) =>
                  StaticMapPreview(key: ValueKey(centre), target: centre),
            ),
          ),
        ],
      ),
    );
  }
}
