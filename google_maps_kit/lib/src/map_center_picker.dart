import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Lets the host move a [MapCenterPicker] camera.
class MapCenterPickerController {
  GoogleMapController? _map;
  ({LatLng target, double? zoom})? _pending;

  /// Animates the camera to [target] (keeping the current zoom unless [zoom]
  /// is given). A call made before the map exists is applied once it does; only
  /// the latest such call is kept.
  Future<void> animateTo(LatLng target, {double? zoom}) async {
    final map = _map;
    if (map == null) {
      _pending = (target: target, zoom: zoom);
      return;
    }
    await map.animateCamera(
      zoom == null
          ? CameraUpdate.newLatLng(target)
          : CameraUpdate.newLatLngZoom(target, zoom),
    );
  }

  /// Moves the camera to [target] at once, with no animation (use this for long
  /// hops, where an animation can be interrupted part-way and go idle on the
  /// way). Applied once the map exists, like [animateTo].
  Future<void> jumpTo(LatLng target, {double? zoom}) async {
    final map = _map;
    if (map == null) {
      _pending = (target: target, zoom: zoom);
      return;
    }
    await map.moveCamera(
      zoom == null
          ? CameraUpdate.newLatLng(target)
          : CameraUpdate.newLatLngZoom(target, zoom),
    );
  }

  void _attach(GoogleMapController map) {
    _map = map;
    final pending = _pending;
    _pending = null;
    if (pending != null) {
      map.moveCamera(
        pending.zoom == null
            ? CameraUpdate.newLatLng(pending.target)
            : CameraUpdate.newLatLngZoom(pending.target, pending.zoom!),
      );
    }
  }

  void _detach() {
    _map = null;
  }
}

/// A Google map with a fixed pin drawn over its centre. The map pans under the
/// pin; [onCenterChanged] reports the centre once the camera goes idle.
///
/// The [pin] is centred exactly on the map centre. A teardrop pin whose tip
/// should mark the centre must shift itself up by half its height.
class MapCenterPicker extends StatefulWidget {
  const MapCenterPicker({
    super.key,
    required this.initialTarget,
    this.initialZoom = 15,
    this.onCameraMoveStarted,
    this.onCenterChanged,
    this.pin = const DefaultMapPin(),
    this.myLocationEnabled = false,
    this.style,
    this.controller,
    this.padding = EdgeInsets.zero,
  });

  final LatLng initialTarget;
  final double initialZoom;

  /// The camera started moving (gesture or animation).
  final VoidCallback? onCameraMoveStarted;

  /// The camera settled after a move started. Not fired on every frame, and not
  /// fired for the initial camera position.
  final ValueChanged<LatLng>? onCenterChanged;

  final Widget pin;
  final bool myLocationEnabled;

  /// Optional Google map style JSON.
  final String? style;

  /// Map padding: the part of the map covered by host UI (top controls, a
  /// bottom sheet). Google treats the uncovered region as the viewport, so the
  /// camera target - and the [pin] - sit at the centre of that region, and the
  /// Google logo stays clear of the cover. Physical (left/right), as
  /// `GoogleMap.padding` is.
  final EdgeInsets padding;

  /// Must stay the same instance for the life of the widget.
  final MapCenterPickerController? controller;

  @override
  State<MapCenterPicker> createState() => _MapCenterPickerState();
}

class _MapCenterPickerState extends State<MapCenterPicker> {
  late CameraPosition _camera = CameraPosition(
    target: widget.initialTarget,
    zoom: widget.initialZoom,
  );
  bool _moved = false;
  GoogleMapController? _map;

  @override
  void dispose() {
    widget.controller?._detach();
    super.dispose();
  }

  void _onCameraIdle() {
    if (!_moved) return;
    _moved = false;
    widget.onCenterChanged?.call(_camera.target);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GoogleMap(
          initialCameraPosition: _camera,
          style: widget.style,
          padding: widget.padding,
          myLocationEnabled: widget.myLocationEnabled,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          onMapCreated: (map) {
            _map = map;
            widget.controller?._attach(map);
          },
          onCameraMoveStarted: () {
            _moved = true; // idle must follow every started move
            widget.onCameraMoveStarted?.call();
          },
          onCameraMove: (position) {
            _camera = position;
            _moved = true;
          },
          onCameraIdle: _onCameraIdle,
          onTap: (point) => _map?.animateCamera(CameraUpdate.newLatLng(point)),
        ),
        // Decorative; must not steal map gestures.
        // The pin overlay covers only the uncovered region, so its centre is
        // the camera target. Physical edges, matching GoogleMap.padding.
        Positioned(
          left: widget.padding.left,
          right: widget.padding.right,
          top: widget.padding.top,
          bottom: widget.padding.bottom,
          child: IgnorePointer(child: Center(child: widget.pin)),
        ),
      ],
    );
  }
}

/// A plain circle-and-stem pin whose tip sits on the map centre.
class DefaultMapPin extends StatelessWidget {
  const DefaultMapPin({super.key, this.color = const Color(0xFFD32F2F)});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionalTranslation(
      translation: const Offset(0, -0.5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: 24),
          ),
          SizedBox(width: 3, height: 12, child: ColoredBox(color: color)),
        ],
      ),
    );
  }
}
