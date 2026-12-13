import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../controller/dev_log_controller.dart';
import '../bubble/dev_log_bubble_layer.dart';
import '../dev_log_scope.dart';
import '../pages/dev_log_list_page.dart';
import '../strings/dev_log_strings.dart';
import '../theme/dev_log_theme.dart';
import 'dev_log_reveal_route.dart';

/// Puts the log's bubble above every screen of the app, the first ones
/// included. Place it in `MaterialApp.builder`:
///
/// ```dart
/// builder: (context, child) => DevLogHost(
///   navigator: navigatorKey,
///   controller: controller,
///   child: child!,
/// ),
/// ```
///
/// The app is drawn exactly as without it: [child] keeps the full size and
/// every touch that is not on the bubble goes through to it. The bubble hides
/// while the log is open.
class DevLogHost extends StatefulWidget {
  const DevLogHost({
    super.key,
    required this.navigator,
    required this.controller,
    required this.child,
    this.strings,
    this.theme,
  });

  /// The app's root navigator: the log's screens are pushed on it.
  final GlobalKey<NavigatorState> navigator;
  final DevLogController controller;

  /// The words; by default English, or Arabic when the ambient locale is.
  final DevLogStrings? strings;

  /// Geometry and motion; by default the one in `ThemeData.extensions`, or
  /// `DevLogTheme.defaults`.
  final DevLogTheme? theme;
  final Widget child;

  @override
  State<DevLogHost> createState() => _DevLogHostState();
}

class _DevLogHostState extends State<DevLogHost> {
  final ValueNotifier<bool> _open = ValueNotifier(false);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  DevLogStrings _strings() {
    final given = widget.strings;
    if (given != null) {
      return given;
    }
    final locale = Localizations.maybeLocaleOf(context);
    return locale?.languageCode == 'ar' ? DevLogStrings.ar : DevLogStrings.en;
  }

  DevLogTheme _theme() =>
      widget.theme ??
      Theme.of(context).extension<DevLogTheme>() ??
      DevLogTheme.defaults;

  Future<void> _show(Offset center) async {
    final navigator = widget.navigator.currentState;
    if (navigator == null || _open.value) {
      return;
    }
    final theme = _theme();
    final reduce = MediaQuery.disableAnimationsOf(context);
    final box = navigator.context.findRenderObject();
    final local = box is RenderBox && box.hasSize
        ? box.globalToLocal(center)
        : center;
    widget.controller.markAllSeen();
    _open.value = true;
    try {
      await navigator.push<void>(
        DevLogRevealRoute(
          builder: (_) => const DevLogListPage(),
          origin: local,
          startRadius: theme.bubbleDisc / 2,
          duration: theme.revealDuration,
          reduceMotion: reduce,
        ),
      );
    } finally {
      if (mounted) {
        _open.value = false;
      }
      widget.controller.markAllSeen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DevLogScope(
      controller: widget.controller,
      strings: _strings(),
      theme: widget.theme,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          ValueListenableBuilder<bool>(
            valueListenable: _open,
            builder: (context, open, _) => open
                ? const SizedBox.shrink()
                : Positioned.fill(
                    child: SafeArea(
                      child: DevLogBubbleLayer(
                        onOpen: (center) => unawaited(_show(center)),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
