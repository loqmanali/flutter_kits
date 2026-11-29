import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:connectivity_kit/connectivity_kit.dart';

/// Rebuilds [builder] whenever [kit]'s status changes.
class ConnectivityBuilder extends StatelessWidget {
  const ConnectivityBuilder({
    super.key,
    required this.kit,
    required this.builder,
  });

  final ConnectivityKit kit;
  final Widget Function(BuildContext context, ConnectivityStatus status)
  builder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ConnectivityStatus>(
      valueListenable: kit.listenable,
      builder: (context, status, _) => builder(context, status),
    );
  }
}

/// A neutral strip shown only after the kit has been offline for [delay], so
/// short blips never flash. Hidden again the moment the kit is not offline.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({
    super.key,
    required this.kit,
    required this.message,
    this.delay = const Duration(seconds: 3),
  });

  final ConnectivityKit kit;
  final String message;
  final Duration delay;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  Timer? _timer;
  bool _show = false;

  @override
  void initState() {
    super.initState();
    widget.kit.listenable.addListener(_onStatus);
    _onStatus();
  }

  @override
  void didUpdateWidget(OfflineBanner old) {
    super.didUpdateWidget(old);
    if (old.kit != widget.kit) {
      old.kit.listenable.removeListener(_onStatus);
      widget.kit.listenable.addListener(_onStatus);
      _onStatus();
    }
  }

  @override
  void dispose() {
    widget.kit.listenable.removeListener(_onStatus);
    _timer?.cancel();
    super.dispose();
  }

  void _onStatus() {
    if (widget.kit.status.isOffline) {
      _timer ??= Timer(widget.delay, () {
        if (mounted) setState(() => _show = true);
      });
    } else {
      _timer?.cancel();
      _timer = null;
      if (_show) setState(() => _show = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: Text(
            widget.message,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
