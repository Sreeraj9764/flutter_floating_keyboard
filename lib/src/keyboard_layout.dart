/// Keyboard layout model: keys, rows per mode, and the built-in layouts.
library;

import 'dart:math' show Random;

import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/services.dart' show CharacterBoundary, TextInputType;
import 'package:flutter/widgets.dart' show Locale;

part 'localized_layouts.dart';

/// The mode of the keyboard layout.
enum KeyboardMode { letters, numbers, symbols }

/// The type of action a key performs.
enum KeyAction {
  /// Inserts [FloatingKeyboardKey.value] (or its shifted value).
  character,

  /// Deletes the character before the cursor, or the selection.
  backspace,

  /// Toggles shift; a second tap locks caps.
  shift,

  /// Inserts a space.
  space,

  /// Inserts a newline or performs the field's `TextInputAction`.
  enter,

  /// Switches to [FloatingKeyboardKey.modeTarget].
  modeSwitch,

  /// Ends editing and hides the keyboard.
  dismiss,

  /// Switches to the next layout in `FlutterFloatingKeyboardConfig.layouts`.
  ///
  /// Removed automatically when only one layout is configured.
  nextLayout,

  /// Types [FloatingKeyboardKey.value] (`.` by default) in fields that
  /// accept decimals. Shown blank in number fields without
  /// `TextInputType.numberWithOptions(decimal: true)`.
  decimalSeparator,

  /// Types `-` in fields that accept a sign. Shown blank in number fields
  /// without `TextInputType.numberWithOptions(signed: true)`.
  minusSign,
}

/// A single key on the floating keyboard.
///
/// Use the named constructors for special keys:
///
/// ```dart
/// const FloatingKeyboardKey.character('ß', shiftedValue: 'ẞ')
/// const FloatingKeyboardKey.backspace()
/// const FloatingKeyboardKey.modeSwitch(KeyboardMode.numbers, label: '123')
/// ```
@immutable
class FloatingKeyboardKey {
  /// Creates a key with full control over every field.
  const FloatingKeyboardKey({
    this.value = '',
    this.shiftedValue,
    this.label,
    this.flex = 1,
    this.action = KeyAction.character,
    this.modeTarget,
    this.alternates = const [],
    this.shiftedAlternates,
  }) : assert(
          action != KeyAction.modeSwitch || modeTarget != null,
          'A modeSwitch key needs a modeTarget.',
        );

  /// A key that types [value], or [shiftedValue] while shift is active.
  ///
  /// Holding the key shows its [alternates] (e.g. accented letters).
  const FloatingKeyboardKey.character(
    this.value, {
    this.shiftedValue,
    this.label,
    this.flex = 1,
    this.alternates = const [],
    this.shiftedAlternates,
  })  : action = KeyAction.character,
        modeTarget = null;

  /// The shift key.
  const FloatingKeyboardKey.shift({this.label = '⇧', this.flex = 2})
      : value = '',
        shiftedValue = null,
        action = KeyAction.shift,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The backspace key. Repeats while held.
  const FloatingKeyboardKey.backspace({this.label = '⌫', this.flex = 2})
      : value = '',
        shiftedValue = null,
        action = KeyAction.backspace,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The space bar.
  ///
  /// Shows `FloatingKeyboardLabels.space`, or the layout name when there are
  /// several layouts, unless [label] is set.
  const FloatingKeyboardKey.space({this.label, this.flex = 5})
      : value = ' ',
        shiftedValue = null,
        action = KeyAction.space,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The enter key. Its label follows the field's input action.
  const FloatingKeyboardKey.enter({this.label = '⏎', this.flex = 2})
      : value = '',
        shiftedValue = null,
        action = KeyAction.enter,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The dismiss key.
  const FloatingKeyboardKey.dismiss({this.label = '⌨↓', this.flex = 2})
      : value = '',
        shiftedValue = null,
        action = KeyAction.dismiss,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// A key that switches to [target] mode.
  const FloatingKeyboardKey.modeSwitch(
    KeyboardMode target, {
    required String this.label,
    this.flex = 2,
  })  : value = '',
        shiftedValue = null,
        action = KeyAction.modeSwitch,
        modeTarget = target,
        alternates = const [],
        shiftedAlternates = null;

  /// The globe key that switches to the next layout.
  const FloatingKeyboardKey.nextLayout({this.label = '🌐', this.flex = 1})
      : value = '',
        shiftedValue = null,
        action = KeyAction.nextLayout,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The decimal separator key of a number pad.
  const FloatingKeyboardKey.decimalSeparator({
    this.value = '.',
    this.label,
    this.flex = 1,
  })  : shiftedValue = null,
        action = KeyAction.decimalSeparator,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The minus sign key of a number pad.
  const FloatingKeyboardKey.minusSign({this.label, this.flex = 1})
      : value = '-',
        shiftedValue = null,
        action = KeyAction.minusSign,
        modeTarget = null,
        alternates = const [],
        shiftedAlternates = null;

  /// The text a character key inserts.
  final String value;

  /// The text inserted while shift or caps lock is active.
  ///
  /// When null, [value] is uppercased if that keeps its length (so `ß` stays
  /// `ß` instead of becoming `SS`).
  final String? shiftedValue;

  /// The text shown on the key. When null, the inserted text is shown.
  final String? label;

  /// Width of the key relative to the other keys in its row.
  final int flex;

  /// What the key does.
  final KeyAction action;

  /// The mode a [KeyAction.modeSwitch] key switches to.
  final KeyboardMode? modeTarget;

  /// Characters offered when a character key is held, such as accented
  /// letters. Slide to one and release to type it.
  final List<String> alternates;

  /// [alternates] offered while shift is active.
  ///
  /// When null, each alternate is uppercased if that keeps its length.
  final List<String>? shiftedAlternates;

  /// The alternates offered for the given shift state.
  List<String> alternatesFor({required bool shifted}) {
    if (!shifted) return alternates;
    return shiftedAlternates ?? [for (final a in alternates) _upperIfSafe(a)];
  }

  static String _upperIfSafe(String text) {
    final upper = text.toUpperCase();
    return upper.length == text.length ? upper : text;
  }

  /// The text this key inserts while shift is active.
  String get effectiveShiftedValue {
    return shiftedValue ?? _upperIfSafe(value);
  }

  /// The text inserted for the given shift state.
  String valueFor({required bool shifted}) =>
      shifted ? effectiveShiftedValue : value;

  /// The character to show as a small hint in the key's corner, or null.
  ///
  /// Set when shift gives something other than the uppercase letter, as in
  /// InScript layouts (`സ` gives `ശ`), so those characters can be found.
  String? get shiftHint {
    final shifted = shiftedValue;
    if (action != KeyAction.character || shifted == null) return null;
    if (shifted == value || shifted == value.toUpperCase()) return null;
    return shifted;
  }

  /// The text shown on the key for the given shift state.
  ///
  /// Uses [label] when set, otherwise the inserted text for character keys
  /// and a standard glyph for special keys.
  String labelFor({required bool shifted}) {
    final custom = label;
    if (custom != null) return custom;
    switch (action) {
      case KeyAction.character:
        return valueFor(shifted: shifted);
      case KeyAction.backspace:
        return '⌫';
      case KeyAction.shift:
        return '⇧';
      case KeyAction.space:
        return 'space';
      case KeyAction.enter:
        return '⏎';
      case KeyAction.dismiss:
        return '⌨↓';
      case KeyAction.nextLayout:
        return '🌐';
      case KeyAction.decimalSeparator:
      case KeyAction.minusSign:
        return value;
      case KeyAction.modeSwitch:
        switch (modeTarget) {
          case KeyboardMode.numbers:
            return '123';
          case KeyboardMode.symbols:
            return '#+=';
          case KeyboardMode.letters:
          case null:
            return 'ABC';
        }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is FloatingKeyboardKey &&
      other.value == value &&
      other.shiftedValue == shiftedValue &&
      other.label == label &&
      other.flex == flex &&
      other.action == action &&
      other.modeTarget == modeTarget &&
      listEquals(other.alternates, alternates) &&
      listEquals(other.shiftedAlternates, shiftedAlternates);

  @override
  int get hashCode => Object.hash(
        value,
        shiftedValue,
        label,
        flex,
        action,
        modeTarget,
        Object.hashAll(alternates),
        shiftedAlternates == null ? null : Object.hashAll(shiftedAlternates!),
      );

  @override
  String toString() => 'FloatingKeyboardKey($action, ${label ?? value})';
}

/// A complete keyboard layout: the rows for letters, numbers and symbols
/// modes, plus optional letter rows for email and URL fields.
///
/// Use a built-in layout such as [english], build one from strings with
/// [FloatingKeyboardLayout.fromCharacters], or pass every row yourself.
/// Configure layouts with `FlutterFloatingKeyboardConfig.layouts`; with more
/// than one, a 🌐 key switches between them.
@immutable
class FloatingKeyboardLayout {
  /// Creates a layout from explicit rows.
  ///
  /// The last row of each mode is usually the bottom row (mode switch,
  /// space, enter...). Keys whose action is unavailable — a mode that is
  /// disabled, or [KeyAction.nextLayout] with a single layout — are removed
  /// automatically.
  const FloatingKeyboardLayout({
    required this.name,
    this.locale,
    required this.letters,
    this.numbers = defaultNumberRows,
    this.symbols = defaultSymbolRows,
    this.emailLetters,
    this.urlLetters,
    this.maxWidth,
  });

  /// Builds a layout from one string per letter row.
  ///
  /// Keys in a row are separated by spaces. A row without spaces has one
  /// key per character, so `'qwertyuiop'` and `'q w e r t y u i o p'` are
  /// the same. Use spaces for keys that type more than one character.
  ///
  /// Shift is added to the start of the last row (unless [includeShift] is
  /// false, for scripts without letter case) and backspace to its end. The
  /// standard bottom row is added below, with an `@` key for email fields
  /// and `/` and `.com` keys for URL fields.
  ///
  /// [shiftedValues] maps a key to what it types with shift. [alternates]
  /// maps a key to the characters offered when it is held; it is looked up
  /// by both the key's value and its shifted value, and also applies to the
  /// bottom row's `,` and `.` keys.
  ///
  /// ```dart
  /// final dvorak = FloatingKeyboardLayout.fromCharacters(
  ///   name: 'Dvorak',
  ///   rows: ["',.pyfgcrl", 'aoeuidhtns', ';qjkxbmwvz'],
  /// );
  /// ```
  factory FloatingKeyboardLayout.fromCharacters({
    required String name,
    Locale? locale,
    required List<String> rows,
    Map<String, String> shiftedValues = const {},
    Map<String, List<String>> alternates = const {},
    bool includeShift = true,
    List<List<FloatingKeyboardKey>> numbers = defaultNumberRows,
    List<List<FloatingKeyboardKey>> symbols = defaultSymbolRows,
  }) {
    assert(rows.isNotEmpty, 'A layout needs at least one row.');
    FloatingKeyboardKey characterKey(String char) {
      final shifted = shiftedValues[char];
      return FloatingKeyboardKey.character(
        char,
        shiftedValue: shifted,
        alternates: alternates[char] ?? const [],
        // A key with an explicit shifted value only offers alternates
        // given for that value.
        shiftedAlternates:
            shifted == null ? null : alternates[shifted] ?? const [],
      );
    }

    final characterRows = [
      for (final row in rows)
        [for (final char in _splitKeys(row)) characterKey(char)],
    ];
    characterRows.last = [
      if (includeShift) const FloatingKeyboardKey.shift(),
      ...characterRows.last,
      const FloatingKeyboardKey.backspace(),
    ];

    // Give the bottom row's punctuation keys their alternates, if any.
    List<FloatingKeyboardKey> bottom(List<FloatingKeyboardKey> row) => [
          for (final key in row)
            key.action == KeyAction.character &&
                    alternates.containsKey(key.value)
                ? FloatingKeyboardKey.character(
                    key.value,
                    shiftedValue: key.shiftedValue,
                    label: key.label,
                    flex: key.flex,
                    alternates: alternates[key.value]!,
                  )
                : key,
        ];

    return FloatingKeyboardLayout(
      name: name,
      locale: locale,
      letters: [...characterRows, bottom(_lettersBottomRow)],
      emailLetters: [...characterRows, bottom(_emailBottomRow)],
      urlLetters: [...characterRows, bottom(_urlBottomRow)],
      numbers: numbers,
      symbols: symbols,
    );
  }

  /// Name shown on the space bar when more than one layout is configured.
  final String name;

  /// The language this layout is for, if any.
  final Locale? locale;

  /// Rows for [KeyboardMode.letters].
  final List<List<FloatingKeyboardKey>> letters;

  /// Rows for [KeyboardMode.numbers].
  final List<List<FloatingKeyboardKey>> numbers;

  /// Rows for [KeyboardMode.symbols].
  final List<List<FloatingKeyboardKey>> symbols;

  /// Letter rows for email fields. Falls back to [letters] when null.
  final List<List<FloatingKeyboardKey>>? emailLetters;

  /// Letter rows for URL fields. Falls back to [letters] when null.
  final List<List<FloatingKeyboardKey>>? urlLetters;

  /// Maximum keyboard width while this layout is shown, in logical pixels.
  ///
  /// Used by the number, phone and PIN pads so their keys stay a sensible
  /// size on tablets. When null, the keyboard's normal width is used.
  final double? maxWidth;

  /// A copy of this layout with the digit keys of [letters] in a random
  /// order, as used for PIN pads that resist shoulder surfing.
  FloatingKeyboardLayout shuffledDigits(Random random) {
    final digits = [
      for (final row in letters)
        for (final key in row)
          if (_isDigitKey(key)) key.value,
    ]..shuffle(random);
    var next = 0;
    return FloatingKeyboardLayout(
      name: name,
      locale: locale,
      maxWidth: maxWidth,
      numbers: numbers,
      symbols: symbols,
      letters: [
        for (final row in letters)
          [
            for (final key in row)
              _isDigitKey(key)
                  ? FloatingKeyboardKey.character(digits[next++],
                      flex: key.flex)
                  : key,
          ],
      ],
    );
  }

  static bool _isDigitKey(FloatingKeyboardKey key) =>
      key.action == KeyAction.character &&
      key.value.length == 1 &&
      '0123456789'.contains(key.value);

  /// The rows to show for [mode], adapted to the focused field's
  /// [inputType] in letters mode.
  List<List<FloatingKeyboardKey>> rowsFor(
    KeyboardMode mode, {
    TextInputType? inputType,
  }) {
    switch (mode) {
      case KeyboardMode.letters:
        final typeIndex = inputType?.index;
        if (typeIndex == TextInputType.emailAddress.index) {
          return emailLetters ?? letters;
        }
        if (typeIndex == TextInputType.url.index) {
          return urlLetters ?? letters;
        }
        return letters;
      case KeyboardMode.numbers:
        return numbers;
      case KeyboardMode.symbols:
        return symbols;
    }
  }

  @override
  String toString() => 'FloatingKeyboardLayout($name)';

  static List<String> _splitKeys(String row) {
    final trimmed = row.trim();
    if (trimmed.isEmpty) return const [];
    if (trimmed.contains(RegExp(r'\s'))) {
      return trimmed.split(RegExp(r'\s+'));
    }
    // One key per grapheme, so combined characters stay together.
    final boundary = CharacterBoundary(trimmed);
    final keys = <String>[];
    var start = 0;
    while (start < trimmed.length) {
      final end = boundary.getTrailingTextBoundaryAt(start) ?? trimmed.length;
      keys.add(trimmed.substring(start, end));
      start = end;
    }
    return keys;
  }

  // --- Built-in layouts ---

  /// French AZERTY layout.
  static final FloatingKeyboardLayout french = _french;

  /// German QWERTZ layout.
  static final FloatingKeyboardLayout german = _german;

  /// Spanish layout, with `ñ`.
  static final FloatingKeyboardLayout spanish = _spanish;

  /// Swedish layout (also used for Finnish), with `å ö ä`.
  static final FloatingKeyboardLayout swedish = _swedish;

  /// Norwegian layout, with `å ø æ`.
  static final FloatingKeyboardLayout norwegian = _norwegian;

  /// Danish layout, with `å æ ø`.
  static final FloatingKeyboardLayout danish = _danish;

  /// Russian ЙЦУКЕН layout. Hold `е` for `ё` and `ь` for `ъ`.
  static final FloatingKeyboardLayout russian = _russian;

  /// Greek layout. Hold a vowel for its accented forms.
  static final FloatingKeyboardLayout greek = _greek;

  /// Arabic layout. Text direction follows the text field.
  static final FloatingKeyboardLayout arabic = _arabic;

  /// Hebrew layout. Text direction follows the text field.
  static final FloatingKeyboardLayout hebrew = _hebrew;

  /// Hindi (Devanagari) layout based on InScript, the Indian standard.
  /// Shift gives the second InScript layer; hold keys for nukta letters
  /// and common conjuncts.
  static final FloatingKeyboardLayout hindi = _hindi;

  /// Malayalam layout based on InScript, the Indian standard. Shift gives
  /// the second InScript layer; hold keys for chillu letters.
  static final FloatingKeyboardLayout malayalam = _malayalam;

  // --- Number pads ---

  /// Number pad shown for `TextInputType.number` fields by default.
  ///
  /// Its `−` and `.` keys are shown only when the field accepts a sign or
  /// decimals (`TextInputType.numberWithOptions(signed:, decimal:)`).
  static const FloatingKeyboardLayout numberPad = FloatingKeyboardLayout(
    name: '123',
    maxWidth: 360,
    letters: [
      [
        FloatingKeyboardKey.character('1'),
        FloatingKeyboardKey.character('2'),
        FloatingKeyboardKey.character('3'),
        FloatingKeyboardKey.backspace(flex: 1),
      ],
      [
        FloatingKeyboardKey.character('4'),
        FloatingKeyboardKey.character('5'),
        FloatingKeyboardKey.character('6'),
        FloatingKeyboardKey.enter(flex: 1),
      ],
      [
        FloatingKeyboardKey.character('7'),
        FloatingKeyboardKey.character('8'),
        FloatingKeyboardKey.character('9'),
        FloatingKeyboardKey.dismiss(flex: 1),
      ],
      [
        FloatingKeyboardKey.minusSign(),
        FloatingKeyboardKey.character('0', flex: 2),
        FloatingKeyboardKey.decimalSeparator(),
      ],
    ],
  );

  /// Phone pad shown for `TextInputType.phone` fields by default. Hold `0`
  /// for `+`.
  static const FloatingKeyboardLayout phonePad = FloatingKeyboardLayout(
    name: 'Phone',
    maxWidth: 360,
    letters: [
      [
        FloatingKeyboardKey.character('1'),
        FloatingKeyboardKey.character('2'),
        FloatingKeyboardKey.character('3'),
        FloatingKeyboardKey.backspace(flex: 1),
      ],
      [
        FloatingKeyboardKey.character('4'),
        FloatingKeyboardKey.character('5'),
        FloatingKeyboardKey.character('6'),
        FloatingKeyboardKey.enter(flex: 1),
      ],
      [
        FloatingKeyboardKey.character('7'),
        FloatingKeyboardKey.character('8'),
        FloatingKeyboardKey.character('9'),
        FloatingKeyboardKey.dismiss(flex: 1),
      ],
      [
        FloatingKeyboardKey.character('*'),
        FloatingKeyboardKey.character('0', alternates: ['+']),
        FloatingKeyboardKey.character('#'),
        FloatingKeyboardKey.character('+'),
      ],
    ],
  );

  /// PIN pad shown for number fields with `obscureText: true` by default.
  static const FloatingKeyboardLayout pinPad = FloatingKeyboardLayout(
    name: 'PIN',
    maxWidth: 300,
    letters: [
      [
        FloatingKeyboardKey.character('1'),
        FloatingKeyboardKey.character('2'),
        FloatingKeyboardKey.character('3'),
      ],
      [
        FloatingKeyboardKey.character('4'),
        FloatingKeyboardKey.character('5'),
        FloatingKeyboardKey.character('6'),
      ],
      [
        FloatingKeyboardKey.character('7'),
        FloatingKeyboardKey.character('8'),
        FloatingKeyboardKey.character('9'),
      ],
      [
        FloatingKeyboardKey.backspace(flex: 1),
        FloatingKeyboardKey.character('0'),
        FloatingKeyboardKey.enter(flex: 1),
      ],
    ],
  );

  /// Every built-in language layout, English first. The number, phone and
  /// PIN pads are not included: they are chosen by the field's type.
  static final List<FloatingKeyboardLayout> builtIn = List.unmodifiable([
    english,
    french,
    german,
    spanish,
    swedish,
    norwegian,
    danish,
    russian,
    greek,
    arabic,
    hebrew,
    hindi,
    malayalam,
  ]);

  /// The built-in layout for [locale]'s language, or null if there is none.
  static FloatingKeyboardLayout? forLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return english;
      case 'fr':
        return french;
      case 'de':
        return german;
      case 'es':
        return spanish;
      case 'sv':
      case 'fi':
        return swedish;
      case 'nb':
      case 'nn':
      case 'no':
        return norwegian;
      case 'da':
        return danish;
      case 'ru':
        return russian;
      case 'el':
        return greek;
      case 'ar':
        return arabic;
      case 'he':
      case 'iw':
        return hebrew;
      case 'hi':
        return hindi;
      case 'ml':
        return malayalam;
    }
    return null;
  }

  /// English QWERTY layout. Holding a vowel or `c`, `n`, `s`, `z`... offers
  /// accented letters, which also covers Italian, Portuguese, Dutch and
  /// other Latin-script languages.
  static const FloatingKeyboardLayout english = FloatingKeyboardLayout(
    name: 'English',
    locale: Locale('en'),
    letters: [..._englishCharacterRows, _lettersBottomRow],
    emailLetters: [..._englishCharacterRows, _emailBottomRow],
    urlLetters: [..._englishCharacterRows, _urlBottomRow],
  );

  static const List<List<FloatingKeyboardKey>> _englishCharacterRows = [
    [
      FloatingKeyboardKey.character('q'),
      FloatingKeyboardKey.character('w'),
      FloatingKeyboardKey.character('e',
          alternates: ['è', 'é', 'ê', 'ë', 'ē', 'ė', 'ę']),
      FloatingKeyboardKey.character('r'),
      FloatingKeyboardKey.character('t'),
      FloatingKeyboardKey.character('y', alternates: ['ÿ']),
      FloatingKeyboardKey.character('u', alternates: ['û', 'ü', 'ù', 'ú', 'ū']),
      FloatingKeyboardKey.character('i',
          alternates: ['î', 'ï', 'í', 'ī', 'į', 'ì']),
      FloatingKeyboardKey.character('o',
          alternates: ['ô', 'ö', 'ò', 'ó', 'œ', 'ø', 'ō', 'õ']),
      FloatingKeyboardKey.character('p'),
    ],
    [
      FloatingKeyboardKey.character('a',
          alternates: ['à', 'á', 'â', 'ä', 'æ', 'ã', 'å', 'ā']),
      FloatingKeyboardKey.character('s', alternates: ['ß', 'ś', 'š']),
      FloatingKeyboardKey.character('d'),
      FloatingKeyboardKey.character('f'),
      FloatingKeyboardKey.character('g'),
      FloatingKeyboardKey.character('h'),
      FloatingKeyboardKey.character('j'),
      FloatingKeyboardKey.character('k'),
      FloatingKeyboardKey.character('l', alternates: ['ł']),
    ],
    [
      FloatingKeyboardKey.shift(),
      FloatingKeyboardKey.character('z', alternates: ['ž', 'ź', 'ż']),
      FloatingKeyboardKey.character('x'),
      FloatingKeyboardKey.character('c', alternates: ['ç', 'ć', 'č']),
      FloatingKeyboardKey.character('v'),
      FloatingKeyboardKey.character('b'),
      FloatingKeyboardKey.character('n', alternates: ['ñ', 'ń']),
      FloatingKeyboardKey.character('m'),
      FloatingKeyboardKey.backspace(),
    ],
  ];

  // --- Shared rows ---

  static const List<FloatingKeyboardKey> _lettersBottomRow = [
    FloatingKeyboardKey.modeSwitch(KeyboardMode.numbers, label: '123'),
    FloatingKeyboardKey.nextLayout(),
    FloatingKeyboardKey.character(','),
    FloatingKeyboardKey.space(),
    FloatingKeyboardKey.character('.'),
    FloatingKeyboardKey.enter(),
    FloatingKeyboardKey.dismiss(),
  ];

  static const List<FloatingKeyboardKey> _emailBottomRow = [
    FloatingKeyboardKey.modeSwitch(KeyboardMode.numbers, label: '123'),
    FloatingKeyboardKey.nextLayout(),
    FloatingKeyboardKey.character('@'),
    FloatingKeyboardKey.space(),
    FloatingKeyboardKey.character('.'),
    FloatingKeyboardKey.enter(),
    FloatingKeyboardKey.dismiss(),
  ];

  static const List<FloatingKeyboardKey> _urlBottomRow = [
    FloatingKeyboardKey.modeSwitch(KeyboardMode.numbers, label: '123'),
    FloatingKeyboardKey.nextLayout(),
    FloatingKeyboardKey.character('/'),
    FloatingKeyboardKey.space(flex: 3),
    FloatingKeyboardKey.character('.'),
    FloatingKeyboardKey.character('.com', shiftedValue: '.com', flex: 2),
    FloatingKeyboardKey.enter(),
    FloatingKeyboardKey.dismiss(),
  ];

  static const List<FloatingKeyboardKey> _otherModesBottomRow = [
    FloatingKeyboardKey.modeSwitch(KeyboardMode.letters, label: 'ABC'),
    FloatingKeyboardKey.nextLayout(),
    FloatingKeyboardKey.character(','),
    FloatingKeyboardKey.space(),
    FloatingKeyboardKey.character('.'),
    FloatingKeyboardKey.enter(),
    FloatingKeyboardKey.dismiss(),
  ];

  /// The default numbers-mode rows, shared by the built-in layouts.
  static const List<List<FloatingKeyboardKey>> defaultNumberRows = [
    [
      FloatingKeyboardKey.character('1'),
      FloatingKeyboardKey.character('2'),
      FloatingKeyboardKey.character('3'),
      FloatingKeyboardKey.character('4'),
      FloatingKeyboardKey.character('5'),
      FloatingKeyboardKey.character('6'),
      FloatingKeyboardKey.character('7'),
      FloatingKeyboardKey.character('8'),
      FloatingKeyboardKey.character('9'),
      FloatingKeyboardKey.character('0'),
    ],
    [
      FloatingKeyboardKey.character('-'),
      FloatingKeyboardKey.character('/'),
      FloatingKeyboardKey.character(':'),
      FloatingKeyboardKey.character(';'),
      FloatingKeyboardKey.character('('),
      FloatingKeyboardKey.character(')'),
      FloatingKeyboardKey.character('\$'),
      FloatingKeyboardKey.character('&'),
      FloatingKeyboardKey.character('@'),
      FloatingKeyboardKey.character('"'),
    ],
    [
      FloatingKeyboardKey.modeSwitch(KeyboardMode.symbols, label: '#+='),
      FloatingKeyboardKey.character('.'),
      FloatingKeyboardKey.character(','),
      FloatingKeyboardKey.character('?'),
      FloatingKeyboardKey.character('!'),
      FloatingKeyboardKey.character("'"),
      FloatingKeyboardKey.character('%'),
      FloatingKeyboardKey.backspace(),
    ],
    _otherModesBottomRow,
  ];

  /// The default symbols-mode rows, shared by the built-in layouts.
  static const List<List<FloatingKeyboardKey>> defaultSymbolRows = [
    [
      FloatingKeyboardKey.character('['),
      FloatingKeyboardKey.character(']'),
      FloatingKeyboardKey.character('{'),
      FloatingKeyboardKey.character('}'),
      FloatingKeyboardKey.character('#'),
      FloatingKeyboardKey.character('%'),
      FloatingKeyboardKey.character('^'),
      FloatingKeyboardKey.character('*'),
      FloatingKeyboardKey.character('+'),
      FloatingKeyboardKey.character('='),
    ],
    [
      FloatingKeyboardKey.character('_'),
      FloatingKeyboardKey.character('\\'),
      FloatingKeyboardKey.character('|'),
      FloatingKeyboardKey.character('~'),
      FloatingKeyboardKey.character('<'),
      FloatingKeyboardKey.character('>'),
      FloatingKeyboardKey.character('€'),
      FloatingKeyboardKey.character('£'),
      FloatingKeyboardKey.character('¥'),
      FloatingKeyboardKey.character('•'),
    ],
    [
      FloatingKeyboardKey.modeSwitch(KeyboardMode.numbers, label: '123'),
      FloatingKeyboardKey.character('.'),
      FloatingKeyboardKey.character(','),
      FloatingKeyboardKey.character('?'),
      FloatingKeyboardKey.character('!'),
      FloatingKeyboardKey.character("'"),
      FloatingKeyboardKey.character('`'),
      FloatingKeyboardKey.backspace(),
    ],
    _otherModesBottomRow,
  ];
}
