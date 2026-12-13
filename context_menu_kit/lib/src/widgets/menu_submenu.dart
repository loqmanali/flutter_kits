import 'package:material_ui/material_ui.dart';

import '../items/menu_item.dart';
import '../overlay/menu_overlay_controller.dart';
import '../positioning/menu_layout.dart';
import 'menu_content.dart';

/// A row that opens a nested submenu when entered with the mouse
/// (desktop) or tapped (mobile).
///
/// The submenu opens beside this row's end edge (its left edge in
/// right-to-left) and is kept inside the screen, above the keyboard.
///
/// Owns its own [MenuOverlayController]; dismissing this widget also
/// dismisses the submenu.
class MenuSubmenu extends StatefulWidget {
  /// Creates a submenu trigger row for [parentItem].
  const MenuSubmenu({
    super.key,
    required this.parentItem,
    required this.itemPadding,
    this.backgroundColor,
    this.elevation = 8,
    this.borderRadius,
    this.itemBuilder,
  });

  /// Row whose `subItems` populate the nested menu.
  final MenuItem parentItem;

  /// Padding inside each row.
  final EdgeInsets itemPadding;

  /// Submenu background; defaults to the parent menu's.
  final Color? backgroundColor;

  /// Submenu elevation.
  final double elevation;

  /// Submenu border radius.
  final BorderRadius? borderRadius;

  /// Optional custom builder for submenu rows.
  final MenuItemBuilder? itemBuilder;

  @override
  State<MenuSubmenu> createState() => _MenuSubmenuState();
}

class _MenuSubmenuState extends State<MenuSubmenu> {
  final MenuOverlayController _overlay = MenuOverlayController();

  @override
  void dispose() {
    _overlay.dismissAll();
    super.dispose();
  }

  void _openSubmenu() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final direction = Directionality.of(context);
    final corner = direction == TextDirection.rtl
        ? Offset.zero
        : Offset(renderBox.size.width, 0);
    final overlayBox =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final anchor = overlayBox.globalToLocal(renderBox.localToGlobal(corner));
    _overlay.dismissAll();
    _overlay.show(
      context: context,
      contentBuilder: (_) => _build(anchor, direction),
    );
  }

  Widget _build(Offset anchor, TextDirection direction) {
    return AnchoredMenu(
      anchor: anchor,
      textDirection: direction,
      child: MenuContent(
        items: widget.parentItem.subItems,
        onDismiss: _overlay.dismissAll,
        menuPadding: const EdgeInsets.symmetric(vertical: 8),
        itemPadding: widget.itemPadding,
        backgroundColor: widget.backgroundColor,
        elevation: widget.elevation,
        borderRadius:
            widget.borderRadius ?? const BorderRadius.all(Radius.circular(8)),
        itemBuilder: widget.itemBuilder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabledStyle = (widget.parentItem.textStyle ??
            theme.textTheme.bodyMedium)
        ?.copyWith(color: theme.disabledColor);

    return MouseRegion(
      onEnter: (_) {
        if (widget.parentItem.enabled && widget.parentItem.hasSubItems) {
          _openSubmenu();
        }
      },
      onExit: (_) => _overlay.dismissAll(),
      child: InkWell(
        onTap: widget.parentItem.enabled
            ? () {
                widget.parentItem.onTap();
                _openSubmenu();
              }
            : null,
        child: Padding(
          padding: widget.itemPadding,
          child: Row(
            children: [
              if (widget.parentItem.icon != null) ...[
                Icon(
                  widget.parentItem.icon,
                  size: 20,
                  color: widget.parentItem.enabled
                      ? (widget.parentItem.iconColor ?? theme.iconTheme.color)
                      : theme.disabledColor,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  widget.parentItem.title,
                  style: widget.parentItem.enabled
                      ? (widget.parentItem.textStyle ??
                          theme.textTheme.bodyMedium)
                      : disabledStyle,
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_left
                    : Icons.arrow_right,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
