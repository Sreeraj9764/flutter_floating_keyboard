# flutter_floating_keyboard playground

A single app showing every feature and option of
[flutter_floating_keyboard](https://pub.dev/packages/flutter_floating_keyboard).

```bash
flutter run
```

- **Try it:** one text field per field type, to see how the keyboard adapts:
  auto-capitalization, `@` for email, `/` and `.com` for URLs, the enter key's
  action, no key preview for passwords, and number, phone and PIN pads.
- **Settings:** change every `FlutterFloatingKeyboardConfig` option live:
  the 13 languages plus a custom layout, number pads, PIN shuffling,
  translated labels, theme, sizes and behaviour.
- **Copy config** (the `</>` button): the Dart code for your current settings.
- **Everywhere in the app:** the keyboard also works in dialogs, bottom sheets
  and other routes. "Screen with the system keyboard" shows how to use the
  floating keyboard on some screens only.

Everything is in [lib/main.dart](lib/main.dart), in four sections: settings,
app setup, the try-it fields and the settings panel.
