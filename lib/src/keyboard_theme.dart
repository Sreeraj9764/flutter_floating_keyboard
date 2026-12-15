import 'package:flutter/widgets.dart';

/// Colors of the floating keyboard.
///
/// Three presets ship with the package:
///
/// * [refined]: the default light theme. Soft grey deck, white keys and one
///   blue accent reserved for actions.
/// * [refinedDark]: the default dark theme, used automatically when the app
///   or device is dark.
/// * [midnight]: a true-black deck with outlined keys and a teal accent, for
///   OLED screens and night-time apps.
///
/// Pick them with `FlutterFloatingKeyboardConfig.theme` and `darkTheme`, or
/// make your own; the constructor's defaults are [refined]'s values.
@immutable
class FlutterFloatingKeyboardTheme {
  const FlutterFloatingKeyboardTheme({
    this.backgroundColor = const Color(0xFFE9EBEF),
    this.keyColor = const Color(0xFFFFFFFF),
    this.specialKeyColor = const Color(0xFFD3D7DF),
    this.keyTextColor = const Color(0xFF15171C),
    this.specialKeyTextColor,
    this.secondaryTextColor,
    this.keyPressedColor = const Color(0xFFDCE0E7),
    this.specialKeyPressedColor = const Color(0xFFFFFFFF),
    this.activeKeyColor = const Color(0xFFFFFFFF),
    this.activeKeyTextColor = const Color(0xFF15171C),
    this.accentColor = const Color(0xFF3156E0),
    this.accentTextColor = const Color(0xFFFFFFFF),
    this.keyShadowColor = const Color(0x240F172A),
    this.keyBorderColor,
    this.deckBorderColor = const Color(0x120F172A),
    this.deckShadowColor = const Color(0x470F172A),
    this.popupShadowColor = const Color(0x4D0F172A),
    this.dragHandleColor = const Color(0xFFB9BFCA),
  });

  /// The default light theme.
  static const FlutterFloatingKeyboardTheme refined =
      FlutterFloatingKeyboardTheme(
    specialKeyTextColor: Color(0xFF2B303B),
    secondaryTextColor: Color(0xFF5F6673),
  );

  /// The default dark theme.
  static const FlutterFloatingKeyboardTheme refinedDark =
      FlutterFloatingKeyboardTheme(
    backgroundColor: Color(0xFF1A1B1F),
    keyColor: Color(0xFF3B3D45),
    specialKeyColor: Color(0xFF28292F),
    keyTextColor: Color(0xFFF4F5F7),
    specialKeyTextColor: Color(0xFFD9DCE2),
    secondaryTextColor: Color(0xFFAEB4BF),
    keyPressedColor: Color(0xFF4A4D56),
    specialKeyPressedColor: Color(0xFF3B3D45),
    activeKeyColor: Color(0xFF3B3D45),
    activeKeyTextColor: Color(0xFFF4F5F7),
    accentColor: Color(0xFF4466F0),
    accentTextColor: Color(0xFFFFFFFF),
    keyShadowColor: Color(0x80000000),
    deckBorderColor: Color(0x12FFFFFF),
    deckShadowColor: Color(0xBF000000),
    popupShadowColor: Color(0xBF000000),
    dragHandleColor: Color(0xFF4B4E57),
  );

  /// True-black deck with outlined keys and a teal accent, for OLED
  /// screens. Use it for both `theme` and `darkTheme`, or only `darkTheme`.
  static const FlutterFloatingKeyboardTheme midnight =
      FlutterFloatingKeyboardTheme(
    backgroundColor: Color(0xFF050506),
    keyColor: Color(0xFF121317),
    specialKeyColor: Color(0xFF0B0C0F),
    keyTextColor: Color(0xFFEDEEF3),
    specialKeyTextColor: Color(0xFFAEB3C0),
    secondaryTextColor: Color(0xFF8A90A0),
    keyPressedColor: Color(0xFF1C1E24),
    specialKeyPressedColor: Color(0xFF1C1E24),
    activeKeyColor: Color(0xFF121317),
    activeKeyTextColor: Color(0xFFEDEEF3),
    accentColor: Color(0xFF2DD4BF),
    accentTextColor: Color(0xFF032521),
    keyShadowColor: Color(0x00000000),
    keyBorderColor: Color(0xFF24262E),
    deckBorderColor: Color(0xFF1D1E24),
    deckShadowColor: Color(0xE6000000),
    popupShadowColor: Color(0xF2000000),
    dragHandleColor: Color(0xFF2B2D36),
  );

  /// Same as [refined]. Kept for compatibility.
  static const FlutterFloatingKeyboardTheme light = refined;

  /// Same as [refinedDark]. Kept for compatibility.
  static const FlutterFloatingKeyboardTheme dark = refinedDark;

  /// Background of the keyboard deck.
  final Color backgroundColor;

  /// Fill of character keys.
  final Color keyColor;

  /// Fill of special keys (shift, backspace, mode switch, globe, dismiss,
  /// and enter when it inserts a newline).
  final Color specialKeyColor;

  /// Letters and digits on character keys.
  final Color keyTextColor;

  /// Icons and labels on special keys. Defaults to [keyTextColor].
  final Color? specialKeyTextColor;

  /// Quieter text, such as the layout name on the space bar and shift hints.
  /// Defaults to [keyTextColor] at 60% opacity.
  final Color? secondaryTextColor;

  /// Fill of a character key while pressed.
  final Color keyPressedColor;

  /// Fill of a special key while pressed.
  final Color specialKeyPressedColor;

  /// Fill of the shift key while shift or caps lock is on.
  final Color activeKeyColor;

  /// Icon color of the shift key while shift or caps lock is on.
  final Color activeKeyTextColor;

  /// Fill of the enter key when it performs an action (done, search, go...)
  /// and of the chosen option in a held key's alternates.
  final Color accentColor;

  /// Text on [accentColor].
  final Color accentTextColor;

  /// The crisp 1 px shadow under each key. Transparent for none.
  final Color keyShadowColor;

  /// A 1 px outline around each key, or null for none.
  final Color? keyBorderColor;

  /// A 1 px outline around the deck, or null for none.
  final Color? deckBorderColor;

  /// The soft shadow under the deck; its size follows the config's
  /// `elevation`.
  final Color deckShadowColor;

  /// Shadow of the key preview bubble and the alternates popup.
  final Color popupShadowColor;

  /// The drag handle pill.
  final Color dragHandleColor;

  /// [specialKeyTextColor], or [keyTextColor] when it is null.
  Color get effectiveSpecialKeyTextColor => specialKeyTextColor ?? keyTextColor;

  /// [secondaryTextColor], or [keyTextColor] at 60% when it is null.
  Color get effectiveSecondaryTextColor =>
      secondaryTextColor ?? keyTextColor.withValues(alpha: 0.6);

  /// Create a copy with modified values.
  FlutterFloatingKeyboardTheme copyWith({
    Color? backgroundColor,
    Color? keyColor,
    Color? specialKeyColor,
    Color? keyTextColor,
    Color? specialKeyTextColor,
    Color? secondaryTextColor,
    Color? keyPressedColor,
    Color? specialKeyPressedColor,
    Color? activeKeyColor,
    Color? activeKeyTextColor,
    Color? accentColor,
    Color? accentTextColor,
    Color? keyShadowColor,
    Color? keyBorderColor,
    Color? deckBorderColor,
    Color? deckShadowColor,
    Color? popupShadowColor,
    Color? dragHandleColor,
  }) {
    return FlutterFloatingKeyboardTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      keyColor: keyColor ?? this.keyColor,
      specialKeyColor: specialKeyColor ?? this.specialKeyColor,
      keyTextColor: keyTextColor ?? this.keyTextColor,
      specialKeyTextColor: specialKeyTextColor ?? this.specialKeyTextColor,
      secondaryTextColor: secondaryTextColor ?? this.secondaryTextColor,
      keyPressedColor: keyPressedColor ?? this.keyPressedColor,
      specialKeyPressedColor:
          specialKeyPressedColor ?? this.specialKeyPressedColor,
      activeKeyColor: activeKeyColor ?? this.activeKeyColor,
      activeKeyTextColor: activeKeyTextColor ?? this.activeKeyTextColor,
      accentColor: accentColor ?? this.accentColor,
      accentTextColor: accentTextColor ?? this.accentTextColor,
      keyShadowColor: keyShadowColor ?? this.keyShadowColor,
      keyBorderColor: keyBorderColor ?? this.keyBorderColor,
      deckBorderColor: deckBorderColor ?? this.deckBorderColor,
      deckShadowColor: deckShadowColor ?? this.deckShadowColor,
      popupShadowColor: popupShadowColor ?? this.popupShadowColor,
      dragHandleColor: dragHandleColor ?? this.dragHandleColor,
    );
  }
}
