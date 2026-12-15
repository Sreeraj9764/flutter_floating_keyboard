// =============================================================================
// flutter_floating_keyboard playground
//
// One app that shows every feature and option of the package:
//
//   1. PlaygroundSettings – every config option, turned into a
//      FlutterFloatingKeyboardConfig (and into Dart code you can copy).
//   2. PlaygroundApp      – the recommended global setup: one controller,
//      install() once, and FlutterFloatingKeyboardOverlay in
//      MaterialApp.builder so the keyboard works on every route, dialog and
//      bottom sheet.
//   3. TryItPage          – one text field per field type (email, URL,
//      multiline, number, phone, PIN...) to see how the keyboard adapts.
//   4. SettingsPanel      – change any option live.
//
// To scope the keyboard to some screens only, see SystemKeyboardScreen:
// it uninstall()s the floating keyboard while it is open.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const PlaygroundApp());

// =============================================================================
// 1. Settings
// =============================================================================

/// A custom layout built from one string per row: shift, backspace and the
/// bottom row are added automatically.
final dvorak = FloatingKeyboardLayout.fromCharacters(
  name: 'Dvorak',
  rows: ["',.pyfgcrl", 'aoeuidhtns', ';qjkxbmwvz'],
);

/// Every layout the playground offers, with the Dart expression for each.
final List<(String code, FloatingKeyboardLayout layout)> availableLayouts = [
  ('FloatingKeyboardLayout.english', FloatingKeyboardLayout.english),
  ('FloatingKeyboardLayout.french', FloatingKeyboardLayout.french),
  ('FloatingKeyboardLayout.german', FloatingKeyboardLayout.german),
  ('FloatingKeyboardLayout.spanish', FloatingKeyboardLayout.spanish),
  ('FloatingKeyboardLayout.swedish', FloatingKeyboardLayout.swedish),
  ('FloatingKeyboardLayout.norwegian', FloatingKeyboardLayout.norwegian),
  ('FloatingKeyboardLayout.danish', FloatingKeyboardLayout.danish),
  ('FloatingKeyboardLayout.russian', FloatingKeyboardLayout.russian),
  ('FloatingKeyboardLayout.greek', FloatingKeyboardLayout.greek),
  ('FloatingKeyboardLayout.arabic', FloatingKeyboardLayout.arabic),
  ('FloatingKeyboardLayout.hebrew', FloatingKeyboardLayout.hebrew),
  ('FloatingKeyboardLayout.hindi', FloatingKeyboardLayout.hindi),
  ('FloatingKeyboardLayout.malayalam', FloatingKeyboardLayout.malayalam),
  ('dvorak', dvorak),
];

/// A custom keyboard theme (Catppuccin Mocha colors).
const catppuccinTheme = FlutterFloatingKeyboardTheme(
  backgroundColor: Color(0xFF1E1E2E),
  keyColor: Color(0xFF313244),
  specialKeyColor: Color(0xFF45475A),
  keyTextColor: Color(0xFFCDD6F4),
  keyPressedColor: Color(0xFF585B70),
  specialKeyPressedColor: Color(0xFF585B70),
  activeKeyColor: Color(0xFFCDD6F4),
  activeKeyTextColor: Color(0xFF1E1E2E),
  keyShadowColor: Color(0x66000000),
  dragHandleColor: Color(0xFF585B70),
  specialKeyTextColor: Color(0xFFBAC2DE),
  secondaryTextColor: Color(0xFFA6ADC8),
  accentColor: Color(0xFF89B4FA),
  accentTextColor: Color(0xFF1E1E2E),
  deckBorderColor: Color(0xFF313244),
  deckShadowColor: Color(0xCC000000),
  popupShadowColor: Color(0xCC000000),
);

/// French key labels, to show [FloatingKeyboardLabels].
const frenchLabels = FloatingKeyboardLabels(
  space: 'espace',
  done: 'OK',
  go: 'aller',
  search: 'rechercher',
  next: 'suivant',
  send: 'envoyer',
  join: 'rejoindre',
  continueAction: 'continuer',
  enterSemantics: 'Retour',
  backspaceSemantics: 'Effacer',
  shiftSemantics: 'Majuscule',
  capsLockSemantics: 'Verrouillage des majuscules',
  spaceSemantics: 'Espace',
  dismissSemantics: 'Masquer le clavier',
  nextLayoutSemantics: 'Clavier suivant',
  lettersSemantics: 'Lettres',
  numbersSemantics: 'Chiffres',
  symbolsSemantics: 'Symboles',
);

/// The keyboard's colors.
enum ThemePreset {
  /// The default: FlutterFloatingKeyboardTheme.refined and refinedDark.
  refined,

  /// FlutterFloatingKeyboardTheme.midnight, light and dark.
  midnight,

  /// A custom FlutterFloatingKeyboardTheme ([catppuccinTheme]).
  custom,
}

/// How the keyboard picks light or dark colors.
enum KeyboardBrightness {
  /// Match the app's theme: `brightness: Theme.of(context).brightness`.
  followApp,

  /// Follow the device setting (the package default).
  followDevice,
  light,
  dark,
}

/// Whether to show the key preview bubble.
enum KeyPreview { adaptive, on, off }

/// Every playground option. Defaults match the package defaults, except
/// that more layouts are enabled to show the 🌐 key.
class PlaygroundSettings extends ChangeNotifier {
  static const defaults = FlutterFloatingKeyboardConfig();

  // App
  ThemeMode themeMode = ThemeMode.system;
  Locale? locale; // null = device locale
  bool floatingKeyboard = true;

  // Appearance
  ThemePreset themePreset = ThemePreset.refined;
  KeyboardBrightness brightness = KeyboardBrightness.followApp;
  double keyHeight = defaults.keyHeight;
  double keyBorderRadius = defaults.keyBorderRadius;
  double keySpacing = defaults.keySpacing;
  double rowSpacing = defaults.rowSpacing;
  double elevation = defaults.elevation;
  double borderRadius = defaults.borderRadius;
  double? widthFactor = defaults.widthFactor;
  double maxKeyboardWidth = defaults.maxKeyboardWidth;

  // Behavior
  bool enableHaptics = defaults.enableHaptics;
  bool enableSound = defaults.enableSound;
  bool enableDrag = defaults.enableDrag;
  bool showDragHandle = defaults.showDragHandle;
  bool constrainDragBounds = defaults.constrainDragBounds;
  bool animateShowHide = defaults.animateShowHide;
  bool enableNumberMode = defaults.enableNumberMode;
  bool enableSymbolMode = defaults.enableSymbolMode;
  bool showShiftHints = defaults.showShiftHints;
  KeyPreview keyPreview = KeyPreview.adaptive;

  // Languages
  Set<FloatingKeyboardLayout> layouts = {
    for (final (_, layout) in availableLayouts) layout,
  };
  bool selectLayoutFromLocale = defaults.selectLayoutFromLocale;
  bool useFrenchLabels = false;

  // Pads
  bool numberPad = true;
  bool phonePad = true;
  bool pinPad = true;
  bool shufflePinPad = defaults.shufflePinPad;

  /// Changes settings with [change] and rebuilds the app.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  List<(String, FloatingKeyboardLayout)> get _selectedLayouts => [
        for (final entry in availableLayouts)
          if (layouts.contains(entry.$2)) entry,
      ];

  Brightness? _keyboardBrightness(BuildContext context) {
    switch (brightness) {
      case KeyboardBrightness.followApp:
        return Theme.of(context).brightness;
      case KeyboardBrightness.followDevice:
        return null;
      case KeyboardBrightness.light:
        return Brightness.light;
      case KeyboardBrightness.dark:
        return Brightness.dark;
    }
  }

  /// The keyboard config for the current settings.
  FlutterFloatingKeyboardConfig toConfig(BuildContext context) {
    return FlutterFloatingKeyboardConfig(
      layouts: [for (final (_, layout) in _selectedLayouts) layout],
      selectLayoutFromLocale: selectLayoutFromLocale,
      labels: useFrenchLabels ? frenchLabels : defaults.labels,
      showShiftHints: showShiftHints,
      theme: switch (themePreset) {
        ThemePreset.refined => null,
        ThemePreset.midnight => FlutterFloatingKeyboardTheme.midnight,
        ThemePreset.custom => catppuccinTheme,
      },
      darkTheme: switch (themePreset) {
        ThemePreset.refined => null,
        ThemePreset.midnight => FlutterFloatingKeyboardTheme.midnight,
        ThemePreset.custom => catppuccinTheme,
      },
      brightness: _keyboardBrightness(context),
      keyHeight: keyHeight,
      keyBorderRadius: keyBorderRadius,
      keySpacing: keySpacing,
      rowSpacing: rowSpacing,
      elevation: elevation,
      borderRadius: borderRadius,
      widthFactor: widthFactor,
      maxKeyboardWidth: maxKeyboardWidth,
      enableHaptics: enableHaptics,
      enableSound: enableSound,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle,
      constrainDragBounds: constrainDragBounds,
      animateShowHide: animateShowHide,
      enableNumberMode: enableNumberMode,
      enableSymbolMode: enableSymbolMode,
      showKeyPreview: switch (keyPreview) {
        KeyPreview.adaptive => null,
        KeyPreview.on => true,
        KeyPreview.off => false,
      },
      numberPad: numberPad ? defaults.numberPad : null,
      phonePad: phonePad ? defaults.phonePad : null,
      pinPad: pinPad ? defaults.pinPad : null,
      shufflePinPad: shufflePinPad,
    );
  }

  /// Dart code for the current settings, listing only non-default values.
  String toDartCode() {
    String num(double value) =>
        value == value.roundToDouble() ? '${value.toInt()}.0' : '$value';
    final args = <String>[];
    void add(bool changed, String code) {
      if (changed) args.add(code);
    }

    final selected = _selectedLayouts;
    final onlyEnglish = selected.length == 1 &&
        selected.single.$2 == FloatingKeyboardLayout.english;
    if (!onlyEnglish) {
      args.add('layouts: [\n    ${selected.map((e) => e.$1).join(',\n    ')},'
          '\n  ]');
    }
    add(!selectLayoutFromLocale, 'selectLayoutFromLocale: false');
    add(useFrenchLabels, 'labels: frenchLabels');
    add(!showShiftHints, 'showShiftHints: false');
    final themeCode = switch (themePreset) {
      ThemePreset.refined => null,
      ThemePreset.midnight => 'FlutterFloatingKeyboardTheme.midnight',
      ThemePreset.custom => 'catppuccinTheme',
    };
    add(themeCode != null, 'theme: $themeCode');
    add(themeCode != null, 'darkTheme: $themeCode');
    switch (brightness) {
      case KeyboardBrightness.followApp:
        args.add('brightness: Theme.of(context).brightness');
      case KeyboardBrightness.followDevice:
        break;
      case KeyboardBrightness.light:
        args.add('brightness: Brightness.light');
      case KeyboardBrightness.dark:
        args.add('brightness: Brightness.dark');
    }
    add(keyHeight != defaults.keyHeight, 'keyHeight: ${num(keyHeight)}');
    add(keyBorderRadius != defaults.keyBorderRadius,
        'keyBorderRadius: ${num(keyBorderRadius)}');
    add(keySpacing != defaults.keySpacing, 'keySpacing: ${num(keySpacing)}');
    add(rowSpacing != defaults.rowSpacing, 'rowSpacing: ${num(rowSpacing)}');
    add(elevation != defaults.elevation, 'elevation: ${num(elevation)}');
    add(borderRadius != defaults.borderRadius,
        'borderRadius: ${num(borderRadius)}');
    add(widthFactor != null, 'widthFactor: ${num(widthFactor ?? 0)}');
    add(maxKeyboardWidth != defaults.maxKeyboardWidth,
        'maxKeyboardWidth: ${num(maxKeyboardWidth)}');
    add(!enableHaptics, 'enableHaptics: false');
    add(!enableSound, 'enableSound: false');
    add(!enableDrag, 'enableDrag: false');
    add(!showDragHandle, 'showDragHandle: false');
    add(!constrainDragBounds, 'constrainDragBounds: false');
    add(!animateShowHide, 'animateShowHide: false');
    add(!enableNumberMode, 'enableNumberMode: false');
    add(!enableSymbolMode, 'enableSymbolMode: false');
    add(keyPreview == KeyPreview.on, 'showKeyPreview: true');
    add(keyPreview == KeyPreview.off, 'showKeyPreview: false');
    add(!numberPad, 'numberPad: null');
    add(!phonePad, 'phonePad: null');
    add(!pinPad, 'pinPad: null');
    add(shufflePinPad, 'shufflePinPad: true');

    final buffer = StringBuffer();
    if (layouts.contains(dvorak)) {
      buffer.writeln('final dvorak = FloatingKeyboardLayout.fromCharacters(');
      buffer.writeln("  name: 'Dvorak',");
      buffer.writeln("  rows: [\"',.pyfgcrl\", 'aoeuidhtns', ';qjkxbmwvz'],");
      buffer.writeln(');\n');
    }
    if (args.isEmpty) {
      buffer.write('const FlutterFloatingKeyboardConfig()');
    } else {
      buffer.writeln('FlutterFloatingKeyboardConfig(');
      for (final arg in args) {
        buffer.writeln('  $arg,');
      }
      buffer.write(')');
    }
    if (useFrenchLabels || themePreset == ThemePreset.custom) {
      buffer.write('\n\n// frenchLabels and catppuccinTheme are defined in '
          'example/lib/main.dart.');
    }
    return buffer.toString();
  }
}

// =============================================================================
// 2. App: the recommended global setup
// =============================================================================

/// The locales the playground can switch to: every built-in layout's
/// language. Selecting one shows the keyboard picking the matching layout.
const supportedLocales = [
  Locale('en'),
  Locale('fr'),
  Locale('de'),
  Locale('es'),
  Locale('sv'),
  Locale('nb'),
  Locale('da'),
  Locale('ru'),
  Locale('el'),
  Locale('ar'),
  Locale('he'),
  Locale('hi'),
  Locale('ml'),
];

class PlaygroundApp extends StatefulWidget {
  const PlaygroundApp({super.key});

  @override
  State<PlaygroundApp> createState() => _PlaygroundAppState();
}

class _PlaygroundAppState extends State<PlaygroundApp> {
  final settings = PlaygroundSettings();

  // One controller for the whole app.
  final keyboard = FlutterFloatingKeyboardController();

  @override
  void initState() {
    super.initState();
    // Replace the system keyboard for every text field.
    keyboard.install();
  }

  @override
  void dispose() {
    keyboard.dispose(); // also uninstalls
    settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'Floating Keyboard Playground',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
        ),
        themeMode: settings.themeMode,
        locale: settings.locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // The overlay sits above the Navigator, so the keyboard also works
        // in dialogs, bottom sheets and every route.
        builder: (context, child) => FlutterFloatingKeyboardOverlay(
          controller: keyboard,
          config: settings.toConfig(context),
          child: child!,
        ),
        home: PlaygroundHome(settings: settings, keyboard: keyboard),
      ),
    );
  }
}

class PlaygroundHome extends StatelessWidget {
  const PlaygroundHome({
    super.key,
    required this.settings,
    required this.keyboard,
  });

  final PlaygroundSettings settings;
  final FlutterFloatingKeyboardController keyboard;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final panel = SettingsPanel(settings: settings, keyboard: keyboard);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Floating Keyboard Playground'),
        actions: [
          IconButton(
            tooltip: 'Copy config',
            icon: const Icon(Icons.code),
            onPressed: () => showConfigCode(context, settings),
          ),
          if (!wide)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.tune),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
        ],
      ),
      // On phones the settings open in a drawer; on tablets and desktop
      // they stay beside the fields, clear of the keyboard.
      endDrawer: wide ? null : Drawer(width: 360, child: panel),
      body: wide
          ? Row(
              children: [
                Expanded(child: TryItPage(keyboard: keyboard)),
                const VerticalDivider(width: 1),
                SizedBox(width: 380, child: panel),
              ],
            )
          : TryItPage(keyboard: keyboard),
    );
  }
}

/// Shows the Dart code for the current settings, ready to copy.
void showConfigCode(BuildContext context, PlaygroundSettings settings) {
  final code = settings.toDartCode();
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Your config'),
      content: SingleChildScrollView(
        child: SelectableText(
          code,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: code));
            Navigator.pop(dialogContext);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Config copied')),
            );
          },
          child: const Text('Copy'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

// =============================================================================
// 3. Try it: one field per field type
// =============================================================================

class TryItPage extends StatelessWidget {
  const TryItPage({super.key, required this.keyboard});

  final FlutterFloatingKeyboardController keyboard;

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Room below the last field, so it can scroll above the keyboard.
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 360),
      children: [
        KeyboardStatus(keyboard: keyboard),
        const _Section('Text'),
        const _Field(
          'Name',
          'Shift turns on at the start of each word',
          capitalization: TextCapitalization.words,
        ),
        const _Field(
          'Message',
          'Shift turns on at the start of each sentence',
          capitalization: TextCapitalization.sentences,
        ),
        const _Field(
          'Notes',
          'Multiline: enter inserts a new line',
          maxLines: 3,
          action: TextInputAction.newline,
        ),
        const _Field(
          'Search',
          'The enter key shows the field\'s action',
          action: TextInputAction.search,
        ),
        const _Field(
          'Email',
          'An @ key replaces the comma',
          type: TextInputType.emailAddress,
        ),
        const _Field(
          'Website',
          '/ and .com keys',
          type: TextInputType.url,
        ),
        const _Field(
          'Password',
          'No key preview bubble in password fields',
          obscure: true,
        ),
        const _Section('Forms'),
        const _Field(
          'First name',
          'Enter shows "next" and moves to the next field',
          action: TextInputAction.next,
          capitalization: TextCapitalization.words,
        ),
        const _Field(
          'Last name',
          'Enter shows "next"',
          action: TextInputAction.next,
          capitalization: TextCapitalization.words,
        ),
        const _Field(
          'City',
          'Enter shows "done" and ends editing',
          action: TextInputAction.done,
          capitalization: TextCapitalization.words,
        ),
        const _Section('Numbers'),
        const _Field(
          'Amount',
          'Number pad with a decimal key',
          type: TextInputType.numberWithOptions(decimal: true),
        ),
        const _Field(
          'Temperature',
          'Number pad with a minus key',
          type: TextInputType.numberWithOptions(signed: true),
        ),
        const _Field(
          'Quantity',
          'Number pad with digits only',
          type: TextInputType.number,
        ),
        const _Field(
          'Phone',
          'Phone pad: * # +, or hold 0 for +',
          type: TextInputType.phone,
        ),
        const _Field(
          'PIN',
          'PIN pad; turn on "Shuffle PIN pad" in the settings',
          type: TextInputType.number,
          obscure: true,
        ),
        const _Section('Everywhere in the app'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Dialog'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => const AlertDialog(
                  title: Text('Keyboard in a dialog'),
                  content: TextField(
                    autofocus: true,
                    decoration: InputDecoration(labelText: 'Type here'),
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.vertical_align_bottom),
              label: const Text('Bottom sheet'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (context) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: TextField(
                    autofocus: true,
                    decoration: InputDecoration(labelText: 'Type here'),
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.keyboard_outlined),
              label: const Text('Screen with the system keyboard'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => SystemKeyboardScreen(keyboard: keyboard),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(
    this.label,
    this.helper, {
    this.type,
    this.action,
    this.capitalization = TextCapitalization.none,
    this.obscure = false,
    this.maxLines = 1,
  });

  final String label;
  final String helper;
  final TextInputType? type;
  final TextInputAction? action;
  final TextCapitalization capitalization;
  final bool obscure;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        keyboardType: type,
        textInputAction: action,
        textCapitalization: capitalization,
        obscureText: obscure,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Live controller state, from its ValueNotifiers.
class KeyboardStatus extends StatelessWidget {
  const KeyboardStatus({super.key, required this.keyboard});

  final FlutterFloatingKeyboardController keyboard;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        keyboard.visible,
        keyboard.keyboardMode,
        keyboard.isShiftActive,
        keyboard.isCapsLock,
        keyboard.layoutIndex,
        keyboard.currentInputType,
        keyboard.isObscureText,
      ]),
      builder: (context, _) {
        final shift = keyboard.isCapsLock.value
            ? 'caps lock'
            : keyboard.isShiftActive.value
                ? 'on'
                : 'off';
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text('visible: ${keyboard.visible.value}'),
                Text('mode: ${keyboard.keyboardMode.value.name}'),
                Text('shift: $shift'),
                Text('layout: ${keyboard.currentLayout.name}'),
                Text('pad: ${keyboard.activePad?.name ?? 'none'}'),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A screen that uses the system keyboard: the floating keyboard is
/// uninstalled while it is open and installed again when it closes. Use the
/// same pattern to offer the floating keyboard on some screens only.
class SystemKeyboardScreen extends StatefulWidget {
  const SystemKeyboardScreen({super.key, required this.keyboard});

  final FlutterFloatingKeyboardController keyboard;

  @override
  State<SystemKeyboardScreen> createState() => _SystemKeyboardScreenState();
}

class _SystemKeyboardScreenState extends State<SystemKeyboardScreen> {
  late final bool _wasInstalled;

  @override
  void initState() {
    super.initState();
    _wasInstalled = widget.keyboard.isInstalled;
    widget.keyboard.uninstall();
  }

  @override
  void dispose() {
    if (_wasInstalled) widget.keyboard.install();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System keyboard')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'The floating keyboard is uninstalled on this screen, so this '
              'field uses the system keyboard. Going back installs it again.',
            ),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'System keyboard',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 4. Settings panel
// =============================================================================

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({
    super.key,
    required this.settings,
    required this.keyboard,
  });

  final PlaygroundSettings settings;
  final FlutterFloatingKeyboardController keyboard;

  @override
  Widget build(BuildContext context) {
    // Everything here is a switch, slider, chip or menu, so the panel itself
    // never needs the keyboard.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final s = settings;
        void set(VoidCallback change) => s.update(change);
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _Header('Keyboard'),
            _Switch(
              'Floating keyboard',
              'Off restores the system keyboard (uninstall)',
              s.floatingKeyboard,
              (v) => set(() {
                s.floatingKeyboard = v;
                v ? keyboard.install() : keyboard.uninstall();
              }),
            ),
            ListTile(
              title: const Text('Reset position'),
              subtitle: const Text('Move the keyboard back after dragging'),
              trailing: const Icon(Icons.restart_alt),
              onTap: () => keyboard.position.value = Offset.zero,
            ),
            const _Header('App'),
            _Choice<ThemeMode>(
              'App theme',
              s.themeMode,
              const {
                ThemeMode.system: 'System',
                ThemeMode.light: 'Light',
                ThemeMode.dark: 'Dark',
              },
              (v) => set(() => s.themeMode = v),
            ),
            ListTile(
              title: const Text('App language'),
              subtitle: const Text('Picks the matching keyboard layout'),
              trailing: DropdownButton<Locale?>(
                value: s.locale,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Device')),
                  for (final locale in supportedLocales)
                    DropdownMenuItem(
                      value: locale,
                      child: Text(
                        FloatingKeyboardLayout.forLocale(locale)?.name ??
                            locale.languageCode,
                      ),
                    ),
                ],
                onChanged: (v) => set(() => s.locale = v),
              ),
            ),
            const _Header('Languages'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (_, layout) in availableLayouts)
                    FilterChip(
                      label: Text(layout.name),
                      selected: s.layouts.contains(layout),
                      onSelected: (on) => set(() {
                        // Keep at least one layout.
                        if (on) {
                          s.layouts.add(layout);
                        } else if (s.layouts.length > 1) {
                          s.layouts.remove(layout);
                        }
                      }),
                    ),
                ],
              ),
            ),
            _Switch(
              'Layout from app language',
              'Start with the layout matching the locale',
              s.selectLayoutFromLocale,
              (v) => set(() => s.selectLayoutFromLocale = v),
            ),
            _Switch(
              'Shift hints',
              'Show shifted letters in Hindi and Malayalam (സ → ശ)',
              s.showShiftHints,
              (v) => set(() => s.showShiftHints = v),
            ),
            _Switch(
              'French key labels',
              'FloatingKeyboardLabels: espace, suivant, OK...',
              s.useFrenchLabels,
              (v) => set(() => s.useFrenchLabels = v),
            ),
            const _Header('Number pads'),
            _Switch(
              'Number pad',
              'Off uses the numbers row instead',
              s.numberPad,
              (v) => set(() => s.numberPad = v),
            ),
            _Switch(
              'Phone pad',
              'Off uses the numbers row instead',
              s.phonePad,
              (v) => set(() => s.phonePad = v),
            ),
            _Switch(
              'PIN pad',
              'Off uses the number pad for PIN fields',
              s.pinPad,
              (v) => set(() => s.pinPad = v),
            ),
            _Switch(
              'Shuffle PIN pad',
              'New digit order each time a PIN field is focused',
              s.shufflePinPad,
              (v) => set(() => s.shufflePinPad = v),
            ),
            const _Header('Appearance'),
            _Choice<ThemePreset>(
              'Keyboard theme',
              s.themePreset,
              const {
                ThemePreset.refined: 'Refined',
                ThemePreset.midnight: 'Midnight',
                ThemePreset.custom: 'Custom',
              },
              (v) => set(() => s.themePreset = v),
            ),
            _Choice<KeyboardBrightness>(
              'Keyboard brightness',
              s.brightness,
              const {
                KeyboardBrightness.followApp: 'App',
                KeyboardBrightness.followDevice: 'Device',
                KeyboardBrightness.light: 'Light',
                KeyboardBrightness.dark: 'Dark',
              },
              (v) => set(() => s.brightness = v),
            ),
            _Slider('Key height', s.keyHeight, 32, 64,
                (v) => set(() => s.keyHeight = v)),
            _Slider('Key corner radius', s.keyBorderRadius, 0, 20,
                (v) => set(() => s.keyBorderRadius = v)),
            _Slider('Key spacing', s.keySpacing, 0, 12,
                (v) => set(() => s.keySpacing = v)),
            _Slider('Row spacing', s.rowSpacing, 0, 16,
                (v) => set(() => s.rowSpacing = v)),
            _Slider('Elevation', s.elevation, 0, 24,
                (v) => set(() => s.elevation = v)),
            _Slider('Keyboard corner radius', s.borderRadius, 0, 32,
                (v) => set(() => s.borderRadius = v)),
            _Switch(
              'Responsive width',
              'Off sets a fixed width factor',
              s.widthFactor == null,
              (v) => set(() => s.widthFactor = v ? null : 0.8),
            ),
            if (s.widthFactor != null)
              _Slider('Width factor', s.widthFactor!, 0.4, 1,
                  (v) => set(() => s.widthFactor = v),
                  decimals: 2),
            _Slider('Max width', s.maxKeyboardWidth, 320, 1000,
                (v) => set(() => s.maxKeyboardWidth = v)),
            const _Header('Behavior'),
            _Choice<KeyPreview>(
              'Key preview bubble',
              s.keyPreview,
              const {
                KeyPreview.adaptive: 'Phones',
                KeyPreview.on: 'On',
                KeyPreview.off: 'Off',
              },
              (v) => set(() => s.keyPreview = v),
            ),
            _Switch('Haptics', null, s.enableHaptics,
                (v) => set(() => s.enableHaptics = v)),
            _Switch('Click sound', null, s.enableSound,
                (v) => set(() => s.enableSound = v)),
            _Switch('Draggable', null, s.enableDrag,
                (v) => set(() => s.enableDrag = v)),
            _Switch('Drag handle', null, s.showDragHandle,
                (v) => set(() => s.showDragHandle = v)),
            _Switch(
                'Keep on screen',
                'Limit dragging to the screen',
                s.constrainDragBounds,
                (v) => set(() => s.constrainDragBounds = v)),
            _Switch('Show/hide animation', null, s.animateShowHide,
                (v) => set(() => s.animateShowHide = v)),
            _Switch('Numbers mode', 'The 123 key', s.enableNumberMode,
                (v) => set(() => s.enableNumberMode = v)),
            _Switch('Symbols mode', 'The #+= key', s.enableSymbolMode,
                (v) => set(() => s.enableSymbolMode = v)),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(this.title, this.subtitle, this.value, this.onChanged);

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _Slider extends StatelessWidget {
  const _Slider(
    this.title,
    this.value,
    this.min,
    this.max,
    this.onChanged, {
    this.decimals = 0,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(title)),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: (v) => onChanged(
                double.parse(v.toStringAsFixed(decimals)),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              value.toStringAsFixed(decimals),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice(this.title, this.value, this.options, this.onChanged);

  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          const SizedBox(height: 6),
          SegmentedButton<T>(
            segments: [
              for (final MapEntry(:key, value: label) in options.entries)
                ButtonSegment(value: key, label: Text(label)),
            ],
            selected: {value},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => onChanged(selection.single),
          ),
        ],
      ),
    );
  }
}
