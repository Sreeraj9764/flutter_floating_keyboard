# flutter_floating_keyboard

A floating, draggable **on-screen virtual keyboard** for Flutter. It replaces the system keyboard through Flutter's `TextInputControl` API, so it works with **every** text widget you already have (`TextField`, `TextFormField`, `CupertinoTextField`, `QuillEditor`, ...) without changing them.

Built for tablets, kiosks, point-of-sale terminals, and desktop or touchscreen apps where the system keyboard is missing, too big, or in the way.

[![Pub Version](https://img.shields.io/pub/v/flutter_floating_keyboard.svg)](https://pub.dev/packages/flutter_floating_keyboard)
[![Pub Points](https://img.shields.io/pub/points/flutter_floating_keyboard)](https://pub.dev/packages/flutter_floating_keyboard/score)
[![GitHub License](https://img.shields.io/github/license/Sreeraj9764/flutter_floating_keyboard)](https://github.com/Sreeraj9764/flutter_floating_keyboard/blob/main/LICENSE)
[![GitHub Repo](https://img.shields.io/badge/GitHub-Sreeraj9764/flutter__floating__keyboard-blue?logo=github)](https://github.com/Sreeraj9764/flutter_floating_keyboard)
[![CI](https://github.com/Sreeraj9764/flutter_floating_keyboard/actions/workflows/ci.yml/badge.svg)](https://github.com/Sreeraj9764/flutter_floating_keyboard/actions/workflows/ci.yml)
[![melos](https://img.shields.io/badge/maintained%20with-melos-f700ff.svg)](https://github.com/invertase/melos)

## Why this package

Most on-screen keyboard packages give you their own keyboard widget and make you wire each text field to it. This one plugs into Flutter's text input system instead:

- **No changes to your text fields.** Focus any field and the floating keyboard appears. Validators, `inputFormatters`, `maxLength`, `onSubmitted` and focus traversal all keep working.
- **One line to turn it on or off.** `install()` replaces the system keyboard and `uninstall()` restores it, globally or for a single screen.
- **Reads each field's settings.** It follows `keyboardType`, `textInputAction`, `textCapitalization` and `obscureText`, as the system keyboard does.

## Screenshots

![A floating keyboard for every TextField: drag it anywhere over your app](https://raw.githubusercontent.com/Sreeraj9764/flutter_floating_keyboard/main/screenshots/01-hero.png)

| Three theme presets | 13 languages | Number, phone and PIN pads |
|---|---|---|
| ![Refined, Refined Dark and Midnight keyboards](https://raw.githubusercontent.com/Sreeraj9764/flutter_floating_keyboard/main/screenshots/02-themes.png) | ![French, Hindi, Arabic and Malayalam keyboards with an accent popup](https://raw.githubusercontent.com/Sreeraj9764/flutter_floating_keyboard/main/screenshots/03-languages.png) | ![Number, phone and shuffled PIN pads](https://raw.githubusercontent.com/Sreeraj9764/flutter_floating_keyboard/main/screenshots/04-pads.png) |

## Features

- **Drop-in replacement** for the system keyboard — no changes needed to existing text widgets
- **Responsive** — adapts width automatically across phones, tablets, and desktop
- **Draggable** — reposition the keyboard anywhere on screen
- **Safe area aware** — respects system UI (home indicator, navigation bar)
- **QWERTY layout** with letters, numbers, and symbols modes
- **13 languages built in** — English, French, German, Spanish, Swedish, Norwegian, Danish, Russian, Greek, Arabic, Hebrew, Hindi and Malayalam, picked automatically from the app's locale
- **Hold a key for accents** — é è ê, ñ, ß, ё, أ إ, ड़ क्ष, ൻ ർ… slide to one and release
- **Custom layouts** — define your own in a few lines, and switch between several with a 🌐 key
- **Shift & Caps Lock** support, plus automatic capitalization from the field's `textCapitalization`
- **Number, phone and PIN pads** — compact pads for number, phone and PIN fields, with an optional shuffled PIN pad for kiosks and payment terminals
- **Field-aware keys** — `@` for email fields, `/` and `.com` for URL fields
- **Smart enter key** — shows and performs the field's action (done, next, go, search, send...)
- **Password-safe** — the key preview bubble never shows in `obscureText` fields
- **Emoji-safe backspace** — deletes whole characters, including emoji and combined characters
- **Long-press repeat** for backspace
- **Haptic feedback and key click sound**
- **Three theme presets** (Refined, Refined Dark, Midnight) with line icons and the platform font, fully customizable (colors, spacing, radius, shadow)
- **Dismiss button** that ends editing, like the system keyboard's
- **Lightweight** — no dependencies, no native code, pure Dart/Flutter

## Getting Started

```bash
flutter pub add flutter_floating_keyboard
```

## Usage

```dart
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';

// 1. Create the controller
final keyboardController = FlutterFloatingKeyboardController();

// 2. Install to suppress the system keyboard
keyboardController.install();

// 3. Wrap your app content with the overlay (typically in MaterialApp.builder)
MaterialApp.router(
  builder: (context, child) {
    return FlutterFloatingKeyboardOverlay(
      controller: keyboardController,
      // Optional: match your app's light/dark theme. Without this the
      // keyboard follows the device's light/dark setting.
      config: FlutterFloatingKeyboardConfig(
        brightness: Theme.of(context).brightness,
      ),
      child: child!,
    );
  },
);

// 4. When done dispose
keyboardController.dispose();
```

That's it! Every `TextField`, `TextFormField`, or any widget using Flutter's text input system will now use the floating keyboard automatically.

## Example: the playground

[example/lib/main.dart](example/lib/main.dart) is a single playground app that shows every feature:

- **Try it:** one field per field type (capitalization, email, URL, multiline, next/done, password, decimal, signed, phone and PIN), plus a dialog, a bottom sheet and a second route.
- **Settings:** change every config option live: languages, number pads, PIN shuffling, labels, theme, sizes and behaviour. They sit beside the fields on tablets and desktop, and in a drawer on phones.
- **Copy config:** the `</>` button gives the `FlutterFloatingKeyboardConfig(...)` code for your current settings, ready to paste.
- **Live state:** a status card shows the controller's `visible`, `keyboardMode`, shift, `currentLayout` and `activePad`.

```bash
cd example && flutter run
```

### Setup patterns

| Pattern | How | In the playground |
|---|---|---|
| **Global** (recommended) | `install()` once and put `FlutterFloatingKeyboardOverlay` in `MaterialApp.builder` | `PlaygroundApp` |
| **Some screens only** | `uninstall()` on screens that should use the system keyboard, `install()` again when leaving | `SystemKeyboardScreen` |
| **Custom theme** | `FlutterFloatingKeyboardTheme` in `config.theme` / `config.darkTheme` | `catppuccinTheme` |

## Configuration

Customize the keyboard appearance using `FlutterFloatingKeyboardConfig`:

```dart
FlutterFloatingKeyboardOverlay(
  controller: keyboardController,
  config: FlutterFloatingKeyboardConfig(
    // Refined / Refined Dark by default; see "Themes" below.
    theme: FlutterFloatingKeyboardTheme.midnight,
    darkTheme: FlutterFloatingKeyboardTheme.midnight,
    brightness: null,          // null = follow the device; or Brightness.light/dark
    keyHeight: 46.0,
    keyBorderRadius: 9.0,
    keySpacing: 6.0,
    rowSpacing: 10.0,
    elevation: 8.0,            // size of the deck's soft shadow
    borderRadius: 20.0,
    enableHaptics: true,
    enableSound: true,         // system click sound on key press
    enableDrag: true,
    enableNumberMode: true,
    enableSymbolMode: true,
    showDragHandle: true,
    showKeyPreview: null,      // null = adaptive (bubble on phones, off on tablets)
    animateShowHide: true,     // slide/fade in and out
    widthFactor: 0.85,         // fixed width as fraction of available space (0.0–1.0)
    maxKeyboardWidth: 600.0,   // upper bound in logical pixels
  ),
  child: child,
);
```

## Themes

Three presets ship with the package. All use the platform font (SF on Apple platforms, Roboto on Android) and line icons drawn in code, so the package needs no icon font.

| Preset | Look |
|---|---|
| `FlutterFloatingKeyboardTheme.refined` (default, light) | Soft grey deck, white keys, one blue accent reserved for actions |
| `FlutterFloatingKeyboardTheme.refinedDark` (default, dark) | The same keyboard for dark apps, used automatically in dark mode |
| `FlutterFloatingKeyboardTheme.midnight` | True-black deck, outlined keys and a teal accent, for OLED screens |

```dart
// Midnight everywhere:
const FlutterFloatingKeyboardConfig(
  theme: FlutterFloatingKeyboardTheme.midnight,
  darkTheme: FlutterFloatingKeyboardTheme.midnight,
);

// Or your own colors, starting from a preset:
FlutterFloatingKeyboardConfig(
  theme: FlutterFloatingKeyboardTheme.refined.copyWith(
    accentColor: const Color(0xFF0F9D58),
  ),
);
```

| Color | Used for |
|---|---|
| `backgroundColor` | The deck |
| `keyColor`, `keyTextColor` | Character keys |
| `specialKeyColor`, `specialKeyTextColor` | Shift, backspace, 123, globe, hide, and enter for new lines |
| `accentColor`, `accentTextColor` | Enter when it performs an action (done, search, go…) and the chosen alternate |
| `activeKeyColor`, `activeKeyTextColor` | Shift while on |
| `secondaryTextColor` | The layout name on the space bar, shift hints |
| `keyPressedColor`, `specialKeyPressedColor` | Keys while pressed |
| `keyShadowColor`, `keyBorderColor` | A 1 px shadow under keys, or an outline around them |
| `deckBorderColor`, `deckShadowColor` | The deck's outline and soft shadow |
| `popupShadowColor` | The key preview bubble and alternates popup |
| `dragHandleColor` | The drag handle |

Special keys show icons (shift, shift on, caps lock, backspace, return, hide keyboard, globe). Give a special key a `label` to show text instead, e.g. `FloatingKeyboardKey.backspace(label: 'DEL')`.

## Languages and layouts

| Layout | Language | Notes |
|---|---|---|
| `english` | English | QWERTY. Hold vowels, `c`, `n`, `s`, `z`… for accents, which also covers Italian, Portuguese, Dutch and more |
| `french` | Français | AZERTY |
| `german` | Deutsch | QWERTZ with ü ö ä; hold `s` for ß |
| `spanish` | Español | ñ; hold `.` for ¿ ¡ |
| `swedish` | Svenska | å ö ä. Also used for Finnish |
| `norwegian` | Norsk | å ø æ |
| `danish` | Dansk | å æ ø |
| `russian` | Русский | ЙЦУКЕН; hold е for ё, ь for ъ |
| `greek` | Ελληνικά | Hold vowels for tonos and dialytika |
| `arabic` | العربية | Hold ا for أ إ آ, ل for لا, `,` for ، ؛ ؟ |
| `hebrew` | עברית | |
| `hindi` | हिन्दी | InScript; shift for the second layer, hold for nukta letters and क्ष ज्ञ त्र श्र |
| `malayalam` | മലയാളം | InScript; shift for the second layer (e.g. ⇧ സ → ശ), hold for chillu letters ൺ ൻ ർ ൽ ൾ and ക്ഷ ശ്ര |

```dart
FlutterFloatingKeyboardConfig(
  // Offer every language, or pick the ones your app needs.
  layouts: FloatingKeyboardLayout.builtIn,
);
```

- **Locale:** the layout matching the app's locale is selected automatically (turn this off with `selectLayoutFromLocale: false`). `FloatingKeyboardLayout.forLocale(locale)` returns the built-in layout for a locale, or `null`.
- **Right-to-left:** the keyboard inserts characters in typing order; the text field lays out Arabic and Hebrew right to left, as with the system keyboard. Set the field's `textDirection` (or the app's locale) to align it to the right.
- **Shift hints:** in Hindi and Malayalam, shift gives a different letter rather than an uppercase one, so each key shows its shifted letter in the corner (for example, സ shows ശ). Turn this off with `showShiftHints: false`.
- **Hold for alternates:** hold a key for half a second to see its alternates, slide to one and release. Releasing without sliding types the first one.

### Translating the keys

Special key labels and screen reader labels default to English. Translate them with `FloatingKeyboardLabels`:

```dart
const FlutterFloatingKeyboardConfig(
  labels: FloatingKeyboardLabels(
    space: 'espace',
    done: 'OK',
    next: 'suivant',
    search: 'rechercher',
    backspaceSemantics: 'Effacer',
  ),
);
```

With more than one layout, the space bar shows the layout's name instead of `space`.

### Custom layouts

Build your own from one string per row; shift, backspace and the bottom row (with `@` for email fields and `/`, `.com` for URL fields) are added for you:

```dart
final dvorak = FloatingKeyboardLayout.fromCharacters(
  name: 'Dvorak',
  rows: ["',.pyfgcrl", 'aoeuidhtns', ';qjkxbmwvz'],
);

FlutterFloatingKeyboardConfig(
  // The first layout is shown initially. With more than one, a 🌐 key
  // cycles through them and the space bar shows the layout's name.
  layouts: [FloatingKeyboardLayout.english, dvorak],
);
```

- A row without spaces gets one key per character. Separate keys with spaces when a key types more than one character: `'ने कि'`.
- Set what a key types with shift through `shiftedValues: {'ß': 'ẞ'}`. Without one, the key is uppercased when that keeps it one character long.
- Offer alternates by holding a key with `alternates: {'e': ['é', 'è']}`.
- Leave out the shift key for scripts without letter case with `includeShift: false`.
- For full control, pass every row yourself with `FloatingKeyboardKey`. For example, a custom pad for number fields:

```dart
const calculatorPad = FloatingKeyboardLayout(
  name: 'Calculator',
  maxWidth: 320, // keep the keys a sensible size on tablets
  letters: [
    [FloatingKeyboardKey.character('7'), FloatingKeyboardKey.character('8'), FloatingKeyboardKey.character('9'), FloatingKeyboardKey.backspace(flex: 1)],
    [FloatingKeyboardKey.character('4'), FloatingKeyboardKey.character('5'), FloatingKeyboardKey.character('6'), FloatingKeyboardKey.character('%')],
    [FloatingKeyboardKey.character('1'), FloatingKeyboardKey.character('2'), FloatingKeyboardKey.character('3'), FloatingKeyboardKey.enter(flex: 1)],
    [FloatingKeyboardKey.character('0', flex: 2), FloatingKeyboardKey.decimalSeparator(), FloatingKeyboardKey.dismiss(flex: 1)],
  ],
);

const FlutterFloatingKeyboardConfig(numberPad: calculatorPad);
```

Keys that can't be used are removed automatically: mode keys for modes disabled with `enableNumberMode` / `enableSymbolMode`, and the 🌐 key when there is only one layout. On number pads, the `decimalSeparator` and `minusSign` keys are left blank in number fields that don't accept decimals or a sign.

## Number, phone and PIN pads

The keyboard switches to a compact pad when a number or phone field is focused, and back to the full layout for text fields:

| Field | Pad | Keys |
|---|---|---|
| `keyboardType: TextInputType.number` | `numberPad` | digits; `−` and `.` only with `TextInputType.numberWithOptions(signed: true, decimal: true)` |
| `keyboardType: TextInputType.phone` | `phonePad` | digits, `*`, `#`, `+` (or hold `0` for `+`) |
| `TextInputType.number` with `obscureText: true` | `pinPad` | digits in a 3×4 grid, without the key preview |

For kiosks and payment terminals, shuffle the PIN pad's digits each time a PIN field is focused, so onlookers can't infer a PIN from finger positions:

```dart
const FlutterFloatingKeyboardConfig(shufflePinPad: true);
```

Replace a pad with your own layout (see the calculator example above), or set it to `null` to use the current layout's numbers row instead (the previous behaviour): `FlutterFloatingKeyboardConfig(numberPad: null, phonePad: null)`.

## API Reference

### FlutterFloatingKeyboardController

| Method / Property | Description |
|---|---|
| `install()` | Suppresses the system keyboard and activates the floating keyboard |
| `uninstall()` | Restores the system keyboard |
| `dispose()` | Cleans up all resources |
| `visible` | `ValueNotifier<bool>` — keyboard visibility state |
| `keyboardMode` | `ValueNotifier<KeyboardMode>` — current mode (letters/numbers/symbols) |
| `isShiftActive` | `ValueNotifier<bool>` — shift state |
| `isCapsLock` | `ValueNotifier<bool>` — caps lock state |
| `currentInputType` | `ValueNotifier<TextInputType?>` — focused field's keyboard type |
| `currentInputAction` | `ValueNotifier<TextInputAction?>` — focused field's input action |
| `isObscureText` | `ValueNotifier<bool>` — whether the focused field is a password field |
| `position` | `ValueNotifier<Offset>` — current drag offset |
| `layoutIndex` | `ValueNotifier<int>` — index of the active layout in `config.layouts` |
| `currentLayout` | The active `FloatingKeyboardLayout` (a pad while a number, phone or PIN field is focused) |
| `activePad` | The pad for the focused field, or `null` |
| `selectLayout(index)` / `onNextLayout()` | Switch layouts from code |
| `onKeyPressed(key)` | Perform a `FloatingKeyboardKey`'s action, as if it was tapped |
| `config` | The `FlutterFloatingKeyboardConfig` in use. The overlay uses it when given no `config`, and replaces it when given one. |

### FlutterFloatingKeyboardConfig

All properties have sensible defaults. See the [Configuration](#configuration) section above for available options.

| Property | Type | Default | Description |
|---|---|---|---|
| `layouts` | `List<FloatingKeyboardLayout>` | `[FloatingKeyboardLayout.english]` | Layouts the user can switch between |
| `selectLayoutFromLocale` | `bool` | `true` | Start with the layout matching the app's locale |
| `showShiftHints` | `bool` | `true` | Show a key's shifted letter in its corner when shift doesn't just uppercase it |
| `numberPad` | `FloatingKeyboardLayout?` | `FloatingKeyboardLayout.numberPad` | Layout for number fields; `null` uses the numbers row |
| `phonePad` | `FloatingKeyboardLayout?` | `FloatingKeyboardLayout.phonePad` | Layout for phone fields; `null` uses the numbers row |
| `pinPad` | `FloatingKeyboardLayout?` | `FloatingKeyboardLayout.pinPad` | Layout for number fields with `obscureText`; `null` uses `numberPad` |
| `shufflePinPad` | `bool` | `false` | Shuffle the PIN pad's digits each time a PIN field is focused |
| `labels` | `FloatingKeyboardLabels` | English | Text for special keys and screen readers |
| `brightness` | `Brightness?` | `null` | Forces the light or dark theme. When `null`, follows the device brightness |
| `widthFactor` | `double?` | `null` | When set, overrides responsive breakpoints and uses this fraction (0.0–1.0) of available width |
| `maxKeyboardWidth` | `double` | `700.0` | Maximum keyboard width in logical pixels |

> **Note:** When `widthFactor` is `null` (default), the keyboard automatically adapts:  
> - < 500dp → 95% width  
> - 500–900dp → 75% width  
> - \> 900dp → 60% width

## Platform Support

Works on any platform where Flutter renders its own text fields (iOS, Android, macOS, Windows, Linux, Web). Most useful on **tablets** and **desktop** where a smaller, repositionable keyboard improves UX.

## Requirements

- Flutter ≥ 3.27.0
- Dart SDK ≥ 3.6.0

## License

MIT
