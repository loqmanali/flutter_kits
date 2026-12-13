import 'package:material_ui/material_ui.dart';

import 'items/custom_menu_item.dart';
import 'items/menu_item.dart';
import 'overlay/menu_overlay_controller.dart';
import 'positioning/menu_layout.dart';
import 'widgets/menu_content.dart';

/// How a [ContextMenu] is opened.
enum MenuTrigger {
  /// A regular tap (suited to desktop or icon-button triggers).
  tap,

  /// A long press (suited to mobile contexts).
  longPress,
}

/// Wraps [child] and opens a floating menu at the gesture point.
///
/// Pass exactly one of:
/// - [items] — built-in rows (with optional [itemBuilder] for custom row
///   rendering), or
/// - [customItems] — rows that paint themselves via [CustomMenuItem].
///
/// The menu opens at the gesture point toward the end edge (mirrored in
/// right-to-left) and is kept inside the screen, above the keyboard, using
/// `MenuPositionCalculator` (constant-time per axis). While it is open,
/// nothing under it receives gestures; a tap outside closes it.
class ContextMenu extends StatefulWidget {
  /// Creates a context menu wrapping [child].
  const ContextMenu({
    super.key,
    required this.child,
    this.items,
    this.customItems,
    this.itemBuilder,
    this.trigger = MenuTrigger.tap,
    this.onMenuShown,
    this.onMenuDismissed,
    this.menuPadding = const EdgeInsets.symmetric(vertical: 0),
    this.itemPadding =
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.backgroundColor,
    this.elevation = 8,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.showDividers = false,
  }) : assert(
          (items != null) ^ (customItems != null),
          'Provide exactly one of items or customItems',
        );

  /// The gesture target — anything that receives the tap/long-press.
  final Widget child;

  /// Standard rows. Mutually exclusive with [customItems].
  final List<MenuItem>? items;

  /// Custom-rendered rows. Mutually exclusive with [items].
  final List<CustomMenuItem>? customItems;

  /// Optional custom row builder applied to [items].
  final MenuItemBuilder? itemBuilder;

  /// What gesture opens the menu.
  final MenuTrigger trigger;

  /// Called right after the menu is inserted into the overlay.
  final VoidCallback? onMenuShown;

  /// Called whenever the menu is dismissed (tap-outside, item tap, dispose).
  final VoidCallback? onMenuDismissed;

  /// Padding around the menu body.
  final EdgeInsets menuPadding;

  /// Padding inside each default row.
  final EdgeInsets itemPadding;

  /// Background color of the menu.
  final Color? backgroundColor;

  /// Material elevation of the menu.
  final double elevation;

  /// Border radius of the menu.
  final BorderRadius borderRadius;

  /// When true, paint a divider between adjacent rows.
  final bool showDividers;

  @override
  State<ContextMenu> createState() => _ContextMenuState();
}

class _ContextMenuState extends State<ContextMenu> {
  final MenuOverlayController _overlay = MenuOverlayController();

  @override
  void dispose() {
    if (_overlay.isShowing) {
      _overlay.dismissAll();
      widget.onMenuDismissed?.call();
    }
    super.dispose();
  }

  void _showAt(Offset position) {
    final overlayBox =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final anchor = overlayBox.globalToLocal(position);
    final direction = Directionality.of(context);
    _overlay.dismissAll();
    _overlay.show(
      context: context,
      contentBuilder: (_) => _buildOverlay(anchor, direction),
      onShown: widget.onMenuShown,
    );
  }

  void _dismiss() {
    if (!_overlay.isShowing) return;
    _overlay.dismissAll();
    widget.onMenuDismissed?.call();
  }

  Widget _buildOverlay(Offset anchor, TextDirection direction) {
    // Opaque: while the menu is open nothing under it may take a gesture.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _dismiss,
      child: AnchoredMenu(
        anchor: anchor,
        textDirection: direction,
        // A tap on the card that no row takes must not close the menu.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () {},
          child: MenuContent(
            items: widget.items,
            customItems: widget.customItems,
            itemBuilder: widget.itemBuilder,
            onDismiss: _dismiss,
            menuPadding: widget.menuPadding,
            itemPadding: widget.itemPadding,
            backgroundColor: widget.backgroundColor,
            elevation: widget.elevation,
            borderRadius: widget.borderRadius,
            showDividers: widget.showDividers,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.trigger) {
      case MenuTrigger.tap:
        return GestureDetector(
          onTapDown: (d) => _showAt(d.globalPosition),
          child: widget.child,
        );
      case MenuTrigger.longPress:
        return GestureDetector(
          onLongPressStart: (d) => _showAt(d.globalPosition),
          child: widget.child,
        );
    }
  }
}
