import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;

/// Text shown on, and announced for, the keyboard's special keys.
///
/// The defaults are English. Pass translations through
/// `FlutterFloatingKeyboardConfig.labels`:
///
/// ```dart
/// const FlutterFloatingKeyboardConfig(
///   labels: FloatingKeyboardLabels(
///     space: 'espace',
///     done: 'OK',
///     next: 'suivant',
///     search: 'rechercher',
///   ),
/// )
/// ```
@immutable
class FloatingKeyboardLabels {
  const FloatingKeyboardLabels({
    this.space = 'space',
    this.done = 'done',
    this.go = 'go',
    this.search = 'search',
    this.next = 'next',
    this.send = 'send',
    this.join = 'join',
    this.continueAction = 'continue',
    this.enterSemantics = 'Enter',
    this.backspaceSemantics = 'Backspace',
    this.shiftSemantics = 'Shift',
    this.capsLockSemantics = 'Caps lock on',
    this.spaceSemantics = 'Space',
    this.dismissSemantics = 'Dismiss keyboard',
    this.nextLayoutSemantics = 'Next keyboard layout',
    this.lettersSemantics = 'Switch to letters',
    this.numbersSemantics = 'Switch to numbers',
    this.symbolsSemantics = 'Switch to symbols',
  });

  /// Space bar label, shown when only one layout is configured.
  final String space;

  /// Enter key label for [TextInputAction.done].
  final String done;

  /// Enter key label for [TextInputAction.go].
  final String go;

  /// Enter key label for [TextInputAction.search].
  final String search;

  /// Enter key label for [TextInputAction.next].
  final String next;

  /// Enter key label for [TextInputAction.send].
  final String send;

  /// Enter key label for [TextInputAction.join].
  final String join;

  /// Enter key label for [TextInputAction.continueAction].
  final String continueAction;

  /// Screen reader label for the enter key when it inserts a newline.
  final String enterSemantics;

  /// Screen reader label for the backspace key.
  final String backspaceSemantics;

  /// Screen reader label for the shift key.
  final String shiftSemantics;

  /// Screen reader label for the shift key while caps lock is on.
  final String capsLockSemantics;

  /// Screen reader label for the space bar.
  final String spaceSemantics;

  /// Screen reader label for the dismiss key.
  final String dismissSemantics;

  /// Screen reader label for the 🌐 key.
  final String nextLayoutSemantics;

  /// Screen reader label for keys that switch to letters.
  final String lettersSemantics;

  /// Screen reader label for keys that switch to numbers.
  final String numbersSemantics;

  /// Screen reader label for keys that switch to symbols.
  final String symbolsSemantics;

  /// The enter key label for [action], or null to show the ⏎ glyph.
  String? forAction(TextInputAction? action) {
    switch (action) {
      case TextInputAction.done:
        return done;
      case TextInputAction.go:
        return go;
      case TextInputAction.search:
        return search;
      case TextInputAction.next:
        return next;
      case TextInputAction.send:
        return send;
      case TextInputAction.join:
        return join;
      case TextInputAction.continueAction:
        return continueAction;
      default:
        return null;
    }
  }
}
