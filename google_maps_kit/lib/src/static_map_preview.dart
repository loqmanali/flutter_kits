import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A non-interactive map with one marker, for cards and backgrounds. Gestures,
/// zoom controls and the toolbar are off; Android uses lite mode.
class StaticMapPreview extends StatelessWidget {
  const StaticMapPreview({
    super.key,
    required this.target,
    this.zoom = 15,
    this.style,
  });

  final LatLng target;
  final double zoom;

  /// Optional Google map style JSON.
  final String? style;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: target, zoom: zoom),
        style: style,
        markers: {Marker(markerId: const MarkerId('target'), position: target)},
        liteModeEnabled: defaultTargetPlatform == TargetPlatform.android,
        scrollGesturesEnabled: false,
        zoomGesturesEnabled: false,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        myLocationButtonEnabled: false,
        compassEnabled: false,
      ),
    );
  }
}
