# widget_kit

A project-agnostic collection of Flutter widgets: buttons, inputs (including an
international phone field and date-of-birth picker), dialogs and toasts,
loading, empty and error states, accordion, dropdown and context menus,
pull-to-refresh, media, and a date and time slot picker.

```yaml
dependencies:
  widget_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: widget_kit
      ref: <tag or commit SHA>
```

```dart
import 'package:widget_kit/widget_kit.dart';
```

Colours follow the app's `ColorScheme`. Override them app-wide with
`WidgetKitTheme` and, for `AppButton`, `AppButtonThemeExtension`.

- [EXTENDING.md](EXTENDING.md): theming, injection and strings
- [CHANGELOG.md](CHANGELOG.md)
- [example/](example): a gallery app

Parts of this kit are third-party work; see
[THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
