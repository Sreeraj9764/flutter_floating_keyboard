import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_floating_keyboard/src/flutter_floating_keyboard_input_control.dart';

import 'keyboard_config.dart';
import 'keyboard_layout.dart';

export 'keyboard_layout.dart' show KeyboardMode;

/// Public controller for the FlutterFloatingKeyboard package.
///
/// Manages the lifecycle of the custom input control and exposes
/// reactive state via [ValueNotifier]s that the keyboard widget listens to.
///
/// Only one controller can be installed at a time. Attempting to install
/// a second controller while another is active will throw an assertion error
/// in debug mode.
///
/// Usage:
/// ```dart
/// final controller = FlutterFloatingKeyboardController();
/// controller.install(); // Replaces system keyboard
/// // ... later ...
/// controller.uninstall(); // Restores system keyboard
/// ```
class FlutterFloatingKeyboardController {
  FlutterFloatingKeyboardController({FlutterFloatingKeyboardConfig? config})
      : _config = config ?? const FlutterFloatingKeyboardConfig();

  static FlutterFloatingKeyboardController? _activeInstance;

  FlutterFloatingKeyboardConfig _config;

  late final FlutterFloatingKeyboardInputControl _inputControl =
      FlutterFloatingKeyboardInputControl(
    onShow: _handleShow,
    onHide: _handleHide,
    onConfigChanged: _handleConfigChanged,
    onEditingStateChanged: _handleEditingStateChanged,
  );

  // --- Reactive state ---

  /// Whether the keyboard is currently visible.
  final ValueNotifier<bool> visible = ValueNotifier<bool>(false);

  /// Current keyboard mode (letters, numbers, symbols).
  final ValueNotifier<KeyboardMode> keyboardMode = ValueNotifier<KeyboardMode>(
    KeyboardMode.letters,
  );

  /// Whether shift is active (next character uppercase).
  final ValueNotifier<bool> isShiftActive = ValueNotifier<bool>(false);

  /// Whether caps lock is on (all characters uppercase).
  final ValueNotifier<bool> isCapsLock = ValueNotifier<bool>(false);

  /// The current input type from the active text field.
  final ValueNotifier<TextInputType?> currentInputType =
      ValueNotifier<TextInputType?>(null);

  /// The current input action from the active text field (done, next, go...).
  final ValueNotifier<TextInputAction?> currentInputAction =
      ValueNotifier<TextInputAction?>(null);

  /// Whether the active text field hides its text (e.g. a password field).
  ///
  /// The key preview bubble is never shown while this is true.
  final ValueNotifier<bool> isObscureText = ValueNotifier<bool>(false);

  /// Current position offset for dragging.
  final ValueNotifier<Offset> position = ValueNotifier<Offset>(Offset.zero);

  /// Whether the controller has been installed.
  bool _installed = false;

  // --- Public API ---

  /// The keyboard configuration.
  ///
  /// `FlutterFloatingKeyboard` and `FlutterFloatingKeyboardOverlay` use this
  /// config unless they are given their own, in which case they assign it
  /// here so the controller and the UI always agree.
  FlutterFloatingKeyboardConfig get config => _config;

  set config(FlutterFloatingKeyboardConfig value) {
    if (identical(value, _config)) return;
    _config = value;
    // Leave any mode that is no longer enabled.
    keyboardMode.value = _resolveModeTarget(keyboardMode.value);
  }

  /// Whether the custom input control is currently installed.
  bool get isInstalled => _installed;

  /// The height of the keyboard (from config).
  double get keyboardHeight => _config.keyboardHeight;

  /// Install the custom input control, suppressing the system keyboard.
  ///
  /// Throws an [AssertionError] in debug mode if another controller is
  /// already installed. In release mode, the previous controller is
  /// forcefully uninstalled.
  void install() {
    if (_installed) return;
    if (_activeInstance != null && _activeInstance != this) {
      assert(
        false,
        'Another FlutterFloatingKeyboardController is already installed. '
        'Call uninstall() on the previous controller before installing a new one.',
      );
      // In release mode, gracefully uninstall the previous one
      _activeInstance!.uninstall();
    }
    TextInput.setInputControl(_inputControl);
    _installed = true;
    _activeInstance = this;
  }

  /// Uninstall the custom input control, restoring the system keyboard.
  void uninstall() {
    if (!_installed) return;
    TextInput.restorePlatformInputControl();
    _installed = false;
    visible.value = false;
    if (_activeInstance == this) {
      _activeInstance = null;
    }
  }

  /// Handle a key press from the keyboard UI.
  void onKey(String key) {
    final char = _resolveCase(key);
    _inputControl.insertText(char);

    // Auto-release shift after one character (unless caps lock)
    if (isShiftActive.value && !isCapsLock.value) {
      isShiftActive.value = false;
    }
    _updateAutoShift();
  }

  /// Handle backspace press.
  void onBackspace() {
    _inputControl.deleteBackward();
    _updateAutoShift();
  }

  /// Handle enter/return press.
  ///
  /// Inserts a newline for multiline fields ([TextInputAction.newline]);
  /// otherwise performs the field's input action (done, next, go, search...)
  /// so `onSubmitted`, focus traversal, and unfocus behave like the system
  /// keyboard.
  void onEnter() {
    final action = currentInputAction.value;
    if (action == null ||
        action == TextInputAction.newline ||
        action == TextInputAction.none) {
      _inputControl.insertNewline();
      _updateAutoShift();
      return;
    }
    _inputControl.performAction(action);
  }

  /// Handle space press.
  void onSpace() {
    _inputControl.insertText(' ');
    _updateAutoShift();
  }

  /// Toggle shift state.
  void onShift() {
    if (isCapsLock.value) {
      // Turn off caps lock
      isCapsLock.value = false;
      isShiftActive.value = false;
    } else if (isShiftActive.value) {
      // Double-tap shift → caps lock
      isCapsLock.value = true;
    } else {
      isShiftActive.value = true;
    }
  }

  /// Switch keyboard mode.
  ///
  /// When [target] is provided (from a mode-switch key), goes directly to
  /// that mode. Falls back to cycling letters → numbers → symbols → letters.
  /// Disabled modes (via [FlutterFloatingKeyboardConfig.enableNumberMode] /
  /// [FlutterFloatingKeyboardConfig.enableSymbolMode]) are skipped.
  void onModeSwitch([KeyboardMode? target]) {
    if (target != null) {
      keyboardMode.value = _resolveModeTarget(target);
      return;
    }
    switch (keyboardMode.value) {
      case KeyboardMode.letters:
        keyboardMode.value = _resolveModeTarget(KeyboardMode.numbers);
        break;
      case KeyboardMode.numbers:
        keyboardMode.value = _resolveModeTarget(KeyboardMode.symbols);
        break;
      case KeyboardMode.symbols:
        keyboardMode.value = KeyboardMode.letters;
        break;
    }
  }

  KeyboardMode _resolveModeTarget(KeyboardMode target) {
    switch (target) {
      case KeyboardMode.letters:
        return KeyboardMode.letters;
      case KeyboardMode.numbers:
        if (_config.enableNumberMode) return KeyboardMode.numbers;
        if (_config.enableSymbolMode) return KeyboardMode.symbols;
        return KeyboardMode.letters;
      case KeyboardMode.symbols:
        if (_config.enableSymbolMode) return KeyboardMode.symbols;
        return KeyboardMode.letters;
    }
  }

  /// Dismiss the keyboard.
  ///
  /// Closes the input connection like the system keyboard's dismiss key: the
  /// active text field ends editing and loses focus.
  void onDismiss() {
    _inputControl.closeConnection();
  }

  /// Update drag position.
  void onDragUpdate(Offset delta) {
    position.value = position.value + delta;
  }

  /// Dispose all notifiers.
  void dispose() {
    uninstall();
    visible.dispose();
    keyboardMode.dispose();
    isShiftActive.dispose();
    isCapsLock.dispose();
    currentInputType.dispose();
    currentInputAction.dispose();
    isObscureText.dispose();
    position.dispose();
  }

  // --- Private handlers ---

  void _handleShow() {
    visible.value = true;
  }

  void _handleHide() {
    visible.value = false;
    // Reset shift state when keyboard hides
    isShiftActive.value = false;
    isCapsLock.value = false;
    keyboardMode.value = KeyboardMode.letters;
  }

  void _handleConfigChanged(TextInputConfiguration config) {
    currentInputType.value = config.inputType;
    currentInputAction.value = config.inputAction;
    isObscureText.value = config.obscureText;

    // Auto-switch to number mode for number inputs. TextInputType equality
    // also compares the signed/decimal flags, so compare the index to match
    // TextInputType.numberWithOptions(...) as well.
    final typeIndex = config.inputType.index;
    if (typeIndex == TextInputType.number.index ||
        typeIndex == TextInputType.phone.index) {
      keyboardMode.value = _resolveModeTarget(KeyboardMode.numbers);
    } else if (keyboardMode.value != KeyboardMode.letters) {
      // Reset to letters for text inputs
      keyboardMode.value = KeyboardMode.letters;
    }
    _updateAutoShift();
  }

  void _handleEditingStateChanged(TextEditingValue value) {
    _updateAutoShift();
  }

  /// Engages or releases shift to follow the active field's
  /// [TextCapitalization], like the system keyboard does.
  void _updateAutoShift() {
    if (isCapsLock.value) return;
    final capitalization = _inputControl.currentConfig?.textCapitalization ??
        TextCapitalization.none;
    if (capitalization == TextCapitalization.none) return;
    isShiftActive.value = _shouldCapitalize(
      capitalization,
      _inputControl.editingState,
    );
  }

  static final RegExp _sentenceEnd = RegExp(r'([.!?]\s+|\n\s*)$');
  static final RegExp _trailingWhitespace = RegExp(r'\s$');

  static bool _shouldCapitalize(
    TextCapitalization capitalization,
    TextEditingValue value,
  ) {
    if (capitalization == TextCapitalization.characters) return true;
    final selection = value.selection;
    final before = selection.isValid
        ? value.text.substring(0, selection.start)
        : value.text;
    if (before.trim().isEmpty) return true;
    switch (capitalization) {
      case TextCapitalization.words:
        return _trailingWhitespace.hasMatch(before);
      case TextCapitalization.sentences:
        return _sentenceEnd.hasMatch(before);
      case TextCapitalization.characters:
      case TextCapitalization.none:
        return false;
    }
  }

  String _resolveCase(String key) {
    // Multi-character keys such as ".com" are inserted as-is.
    if (key.length != 1) return key;
    if (isShiftActive.value || isCapsLock.value) {
      return key.toUpperCase();
    }
    return key.toLowerCase();
  }
}
