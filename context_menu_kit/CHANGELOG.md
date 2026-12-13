# Changelog

## 2.0.1

### Fixed

- Nothing under an open menu receives gestures, and a tap on the menu that no row takes no longer closes it.
- The menu and its submenus stay above the keyboard and inside the screen, and scroll when taller than it.
- The menu and its submenus mirror in right-to-left.
- The position is resolved during layout, so `onMenuShown` fires once and there is no first-frame jump.
