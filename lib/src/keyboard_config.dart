import 'package:flutter/foundation.dart';

import 'keyboard_labels.dart';
import 'keyboard_layout.dart';
import 'keyboard_theme.dart';

/// Configuration for the FlutterFloatingKeyboard widget appearance and behavior.
@immutable
class FlutterFloatingKeyboardConfig {
  const FlutterFloatingKeyboardConfig({
    this.layouts = const [FloatingKeyboardLayout.english],
    this.selectLayoutFromLocale = true,
    this.showShiftHints = true,
    this.numberPad = FloatingKeyboardLayout.numberPad,
    this.phonePad = FloatingKeyboardLayout.phonePad,
    this.pinPad = FloatingKeyboardLayout.pinPad,
    this.shufflePinPad = false,
    this.labels = const FloatingKeyboardLabels(),
    this.theme,
    this.darkTheme,
    this.brightness,
    this.keyboardHeight = 260.0,
    this.keyHeight = 46.0,
    this.keyBorderRadius = 9.0,
    this.keySpacing = 6.0,
    this.rowSpacing = 10.0,
    this.enableHaptics = true,
    this.enableSound = true,
    this.enableDrag = true,
    this.enableNumberMode = true,
    this.enableSymbolMode = true,
    this.showDragHandle = true,
    this.showKeyPreview,
    this.animateShowHide = true,
    this.elevation = 8.0,
    this.borderRadius = 20.0,
    this.widthFactor,
    this.maxKeyboardWidth = 700.0,
    this.constrainDragBounds = true,
  });

  /// The keyboard layouts the user can type with.
  ///
  /// The first one is shown initially; an empty list falls back to
  /// [FloatingKeyboardLayout.english]. With more than one, a 🌐 key cycles
  /// through them and the space bar shows the current layout's name.
  final List<FloatingKeyboardLayout> layouts;

  /// Whether to start with the layout in [layouts] whose
  /// [FloatingKeyboardLayout.locale] matches the app's locale.
  ///
  /// The match is made when the keyboard is first built and whenever the
  /// app's locale changes. When no layout matches, the first one is used.
  final bool selectLayoutFromLocale;

  /// Whether keys show what shift types in their corner when it is not
  /// simply the uppercase letter (see [FloatingKeyboardKey.shiftHint]).
  ///
  /// This makes the second layer of layouts such as Hindi and Malayalam
  /// discoverable. Latin layouts are unaffected.
  final bool showShiftHints;

  /// Layout shown for number fields (`TextInputType.number` and
  /// `TextInputType.numberWithOptions`).
  ///
  /// Set to null to show the current layout's numbers mode instead.
  final FloatingKeyboardLayout? numberPad;

  /// Layout shown for phone fields (`TextInputType.phone`).
  ///
  /// Set to null to show the current layout's numbers mode instead.
  final FloatingKeyboardLayout? phonePad;

  /// Layout shown for number fields with `obscureText: true`, such as PINs.
  ///
  /// Set to null to use [numberPad] for them too.
  final FloatingKeyboardLayout? pinPad;

  /// Whether to put the [pinPad]'s digits in a new random order each time a
  /// PIN field is focused, so onlookers can't infer the PIN from finger
  /// positions.
  final bool shufflePinPad;

  /// Text for the special keys. Defaults to English.
  final FloatingKeyboardLabels labels;

  /// Visual theme used when the ambient brightness is light.
  ///
  /// If null, [FlutterFloatingKeyboardTheme.refined] is used.
  final FlutterFloatingKeyboardTheme? theme;

  /// Visual theme used when the ambient brightness is dark.
  ///
  /// If null, falls back to [theme] if provided, otherwise
  /// [FlutterFloatingKeyboardTheme.refinedDark].
  final FlutterFloatingKeyboardTheme? darkTheme;

  /// Forces the light or dark keyboard theme.
  ///
  /// When null (default), the platform brightness from [MediaQuery] is used.
  /// If your app forces a theme mode that differs from the device setting,
  /// pass your app's brightness, e.g. `Theme.of(context).brightness` from
  /// `MaterialApp.builder`.
  final Brightness? brightness;

  /// Estimated height of the keyboard widget.
  ///
  /// The keyboard measures its real size for drag bound clamping; this value
  /// is only used as a fallback before the first layout.
  final double keyboardHeight;

  /// Height of individual keys.
  final double keyHeight;

  /// Border radius of individual keys.
  final double keyBorderRadius;

  /// Horizontal spacing between keys.
  final double keySpacing;

  /// Vertical spacing between rows.
  final double rowSpacing;

  /// Whether to enable haptic feedback on key press.
  final bool enableHaptics;

  /// Whether to play the system click sound on key press.
  final bool enableSound;

  /// Whether the keyboard can be dragged to reposition.
  final bool enableDrag;

  /// Whether the numbers mode is available.
  final bool enableNumberMode;

  /// Whether the symbols mode is available.
  final bool enableSymbolMode;

  /// Whether to show the drag handle at the top.
  final bool showDragHandle;

  /// Whether to show a magnified character preview bubble on key press.
  ///
  /// When null (default), the preview is shown adaptively: enabled on
  /// narrow screens (< 600dp, phones) and disabled on wider screens
  /// (tablets), matching native platform behavior.
  final bool? showKeyPreview;

  /// Whether to animate the keyboard sliding in/out on show/hide.
  final bool animateShowHide;

  /// Elevation/shadow of the keyboard container.
  final double elevation;

  /// Border radius of the keyboard container.
  final double borderRadius;

  /// Optional fixed width factor (0.0–1.0) for the keyboard.
  ///
  /// When set, overrides the default responsive breakpoint logic and uses
  /// this fraction of available width instead.
  final double? widthFactor;

  /// Maximum keyboard width in logical pixels.
  final double maxKeyboardWidth;

  /// Whether to constrain dragging so the keyboard stays within screen bounds.
  ///
  /// When `true` (default), the keyboard cannot be dragged off screen.
  /// Set to `false` to allow unrestricted dragging.
  final bool constrainDragBounds;

  /// Resolves the effective theme for the given ambient [ambientBrightness].
  ///
  /// [brightness], when set, takes precedence over [ambientBrightness].
  FlutterFloatingKeyboardTheme resolveTheme(Brightness ambientBrightness) {
    if ((brightness ?? ambientBrightness) == Brightness.dark) {
      return darkTheme ?? theme ?? FlutterFloatingKeyboardTheme.refinedDark;
    }
    return theme ?? FlutterFloatingKeyboardTheme.refined;
  }

  /// Computes the responsive keyboard width based on available space.
  ///
  /// If [widthFactor] is set, uses that fraction directly.
  /// Otherwise uses breakpoints:
  /// - < 500dp → 95% (phones portrait)
  /// - 500–900dp → 75% (phones landscape, small tablets)
  /// - > 900dp → 60% (large tablets, desktop)
  ///
  /// Clamped to [maxKeyboardWidth].
  double computeKeyboardWidth(double availableWidth) {
    final double widthFraction;
    if (widthFactor != null) {
      widthFraction = widthFactor!.clamp(0.0, 1.0);
    } else if (availableWidth < 500) {
      widthFraction = 0.95;
    } else if (availableWidth < 900) {
      widthFraction = 0.75;
    } else {
      widthFraction = 0.60;
    }
    return (availableWidth * widthFraction).clamp(0.0, maxKeyboardWidth);
  }

  /// Create a copy with modified values.
  FlutterFloatingKeyboardConfig copyWith({
    List<FloatingKeyboardLayout>? layouts,
    bool? selectLayoutFromLocale,
    bool? showShiftHints,
    FloatingKeyboardLayout? numberPad,
    FloatingKeyboardLayout? phonePad,
    FloatingKeyboardLayout? pinPad,
    bool? shufflePinPad,
    FloatingKeyboardLabels? labels,
    FlutterFloatingKeyboardTheme? theme,
    FlutterFloatingKeyboardTheme? darkTheme,
    Brightness? brightness,
    double? keyboardHeight,
    double? keyHeight,
    double? keyBorderRadius,
    double? keySpacing,
    double? rowSpacing,
    bool? enableHaptics,
    bool? enableSound,
    bool? enableDrag,
    bool? enableNumberMode,
    bool? enableSymbolMode,
    bool? showDragHandle,
    bool? showKeyPreview,
    bool? animateShowHide,
    double? elevation,
    double? borderRadius,
    double? widthFactor,
    double? maxKeyboardWidth,
    bool? constrainDragBounds,
  }) {
    return FlutterFloatingKeyboardConfig(
      layouts: layouts ?? this.layouts,
      selectLayoutFromLocale:
          selectLayoutFromLocale ?? this.selectLayoutFromLocale,
      showShiftHints: showShiftHints ?? this.showShiftHints,
      numberPad: numberPad ?? this.numberPad,
      phonePad: phonePad ?? this.phonePad,
      pinPad: pinPad ?? this.pinPad,
      shufflePinPad: shufflePinPad ?? this.shufflePinPad,
      labels: labels ?? this.labels,
      theme: theme ?? this.theme,
      darkTheme: darkTheme ?? this.darkTheme,
      brightness: brightness ?? this.brightness,
      keyboardHeight: keyboardHeight ?? this.keyboardHeight,
      keyHeight: keyHeight ?? this.keyHeight,
      keyBorderRadius: keyBorderRadius ?? this.keyBorderRadius,
      keySpacing: keySpacing ?? this.keySpacing,
      rowSpacing: rowSpacing ?? this.rowSpacing,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      enableSound: enableSound ?? this.enableSound,
      enableDrag: enableDrag ?? this.enableDrag,
      enableNumberMode: enableNumberMode ?? this.enableNumberMode,
      enableSymbolMode: enableSymbolMode ?? this.enableSymbolMode,
      showDragHandle: showDragHandle ?? this.showDragHandle,
      showKeyPreview: showKeyPreview ?? this.showKeyPreview,
      animateShowHide: animateShowHide ?? this.animateShowHide,
      elevation: elevation ?? this.elevation,
      borderRadius: borderRadius ?? this.borderRadius,
      widthFactor: widthFactor ?? this.widthFactor,
      maxKeyboardWidth: maxKeyboardWidth ?? this.maxKeyboardWidth,
      constrainDragBounds: constrainDragBounds ?? this.constrainDragBounds,
    );
  }
}
