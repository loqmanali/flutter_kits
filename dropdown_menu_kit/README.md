# dropdown_menu_kit

An overlay-based dropdown menu with items, labels, separators, checkboxes and
radios. Opening one menu closes any other.

```yaml
dependencies:
  dropdown_menu_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: dropdown_menu_kit
      ref: <tag or commit SHA>
```

```dart
import 'package:dropdown_menu_kit/dropdown_menu_kit.dart';

CustomDropdownMenu(
  trigger: const Text('Actions'),
  items: [
    CustomDropdownLabel(text: 'File'),
    CustomDropdownItem(text: 'Rename', onTap: rename),
    CustomDropdownSeparator(),
    CustomDropdownItem(text: 'Delete', onTap: delete),
  ],
)
```

Set app-wide visual defaults with `DropdownKitTheme` / `DropdownKitThemeData`.
