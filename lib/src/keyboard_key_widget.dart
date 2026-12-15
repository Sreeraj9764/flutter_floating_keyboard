import 'dart:async';

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'keyboard_config.dart';
import 'keyboard_icons.dart';
import 'keyboard_theme.dart';

/// Data describing an active key press preview bubble.
@immutable
class KeyPreviewValue {
  const KeyPreviewValue({required this.label, required this.keyRect});

  /// The character shown in the bubble.
  final String label;

  /// The pressed key's rect, in the keyboard body's coordinate space.
  final Rect keyRect;
}

/// The alternates popup shown while a key is held.
@immutable
class KeyAlternatesValue {
  const KeyAlternatesValue({
    required this.options,
    required this.selected,
    required this.rect,
  });

  /// Lays out the popup above [keyRect], inside a keyboard [bodyWidth] wide.
  factory KeyAlternatesValue.above({
    required Rect keyRect,
    required List<String> options,
    required double bodyWidth,
  }) {
    final cellWidth = math.max(keyRect.width, 32.0);
    final width = cellWidth * options.length;
    final height = keyRect.height + 8;
    // Start over the held key and extend right, shifting left near the edge.
    final maxLeft = math.max(0.0, bodyWidth - width);
    final left = (keyRect.center.dx - cellWidth / 2).clamp(0.0, maxLeft);
    return KeyAlternatesValue(
      options: options,
      selected: 0,
      rect: Rect.fromLTWH(left, keyRect.top - height - 6, width, height),
    );
  }

  /// The characters offered.
  final List<String> options;

  /// Index of the highlighted option.
  final int selected;

  /// The popup's rect, in the keyboard body's coordinate space.
  final Rect rect;

  /// Width of one option.
  double get cellWidth => rect.width / options.length;

  /// The option under the horizontal position [dx], clamped to the ends.
  int indexAt(double dx) =>
      ((dx - rect.left) / cellWidth).floor().clamp(0, options.length - 1);

  /// A copy with [selected] changed.
  KeyAlternatesValue withSelected(int index) =>
      KeyAlternatesValue(options: options, selected: index, rect: rect);
}

/// A single key widget for the floating keyboard.
///
/// Handles tap, long-press repeat (for backspace), layered haptic/sound
/// feedback, press animation, and the optional preview bubble.
class KeyboardKeyWidget extends StatefulWidget {
  const KeyboardKeyWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.flex = 1,
    this.isSpecial = false,
    this.isActive = false,
    this.enableRepeat = false,
    required this.config,
    required this.theme,
    this.semanticLabel,
    this.showPreview = false,
    this.previewNotifier,
    this.previewCoordinateKey,
    this.hint,
    this.icon,
    this.isAccent = false,
    this.fontSize,
    this.fontWeight,
    this.labelColor,
    this.alternates = const [],
    this.onAlternateSelected,
    this.alternatesNotifier,
  });

  /// Text displayed on the key.
  final String label;

  /// Callback when the key is pressed.
  final VoidCallback onPressed;

  /// Flex weight for sizing.
  final int flex;

  /// Whether this is a special key (shift, backspace, etc.) — uses different color.
  final bool isSpecial;

  /// Whether this key is in an active state (e.g., shift active).
  final bool isActive;

  /// Whether long-press should repeat the action (for backspace).
  final bool enableRepeat;

  /// Keyboard configuration for styling.
  final FlutterFloatingKeyboardConfig config;

  /// Resolved visual theme.
  final FlutterFloatingKeyboardTheme theme;

  /// Accessibility label for screen readers (defaults to [label]).
  final String? semanticLabel;

  /// Whether to show a magnified preview bubble while pressed.
  final bool showPreview;

  /// Notifier used to publish the preview bubble state to the keyboard body.
  final ValueNotifier<KeyPreviewValue?>? previewNotifier;

  /// Key identifying the coordinate space for preview positioning.
  final GlobalKey? previewCoordinateKey;

  /// Small text shown in the key's top-right corner, such as what the key
  /// types with shift.
  final String? hint;

  /// An icon shown instead of [label], which is then only announced.
  final KeyboardIconKind? icon;

  /// Whether the key uses the theme's accent (e.g. enter showing "search").
  final bool isAccent;

  /// Label size. Defaults to 22 for one character, else 16.
  final double? fontSize;

  /// Label weight. Defaults to regular for one character, else medium.
  final FontWeight? fontWeight;

  /// Label color, overriding the one picked from the key's role.
  final Color? labelColor;

  /// Characters offered when the key is held.
  final List<String> alternates;

  /// Called with the alternate chosen after holding the key.
  final ValueChanged<String>? onAlternateSelected;

  /// Notifier used to publish the alternates popup to the keyboard body.
  final ValueNotifier<KeyAlternatesValue?>? alternatesNotifier;

  bool get _hasAlternates =>
      alternates.isNotEmpty &&
      onAlternateSelected != null &&
      alternatesNotifier != null &&
      previewCoordinateKey != null;

  @override
  State<KeyboardKeyWidget> createState() => _KeyboardKeyWidgetState();
}

class _KeyboardKeyWidgetState extends State<KeyboardKeyWidget> {
  bool _isPressed = false;
  Timer? _repeatTimer;
  Timer? _pressHoldTimer;
  bool _waitingForHold = false;

  /// Timer that opens the alternates popup while the key is held.
  Timer? _alternatesTimer;

  /// Whether the current press opened the alternates popup, so releasing
  /// it chooses an alternate instead of typing the key.
  bool _alternatesOpen = false;

  static const _minPressDuration = Duration(milliseconds: 80);
  static const _pressAnimationDuration = Duration(milliseconds: 90);

  @override
  void dispose() {
    _repeatTimer?.cancel();
    _pressHoldTimer?.cancel();
    _alternatesTimer?.cancel();
    _clearPreview();
    _closeAlternates();
    super.dispose();
  }

  void _playFeedback() {
    if (widget.config.enableHaptics) {
      if (widget.isSpecial) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    if (widget.config.enableSound) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  void _showPreview() {
    if (!widget.showPreview || widget.previewNotifier == null) return;
    final ancestor =
        widget.previewCoordinateKey?.currentContext?.findRenderObject();
    final box = context.findRenderObject();
    if (ancestor is! RenderBox || box is! RenderBox || !box.attached) return;
    final origin = box.localToGlobal(Offset.zero, ancestor: ancestor);
    widget.previewNotifier!.value = KeyPreviewValue(
      label: widget.label,
      keyRect: origin & box.size,
    );
  }

  void _clearPreview() {
    final notifier = widget.previewNotifier;
    if (notifier != null && notifier.value != null) {
      notifier.value = null;
    }
  }

  void _handleTapDown(TapDownDetails details) {
    _pressHoldTimer?.cancel();
    _waitingForHold = false;
    setState(() => _isPressed = true);
    _playFeedback();
    _showPreview();
  }

  // --- Alternates (hold a key for accented letters, etc.) ---

  RenderBox? get _bodyBox {
    final box = widget.previewCoordinateKey?.currentContext?.findRenderObject();
    return box is RenderBox && box.attached ? box : null;
  }

  void _handlePointerDown(PointerDownEvent event) {
    _alternatesTimer?.cancel();
    _alternatesOpen = false;
    _alternatesTimer = Timer(kLongPressTimeout, _openAlternates);
  }

  void _openAlternates() {
    final body = _bodyBox;
    final box = context.findRenderObject();
    if (!mounted || body == null || box is! RenderBox || !box.attached) {
      return;
    }
    final origin = box.localToGlobal(Offset.zero, ancestor: body);
    _clearPreview();
    _alternatesOpen = true;
    widget.alternatesNotifier!.value = KeyAlternatesValue.above(
      keyRect: origin & box.size,
      options: widget.alternates,
      bodyWidth: body.size.width,
    );
    if (widget.config.enableHaptics) HapticFeedback.selectionClick();
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final notifier = widget.alternatesNotifier;
    final value = notifier?.value;
    final body = _bodyBox;
    if (!_alternatesOpen || value == null || body == null) return;
    final index = value.indexAt(body.globalToLocal(event.position).dx);
    if (index != value.selected) {
      notifier!.value = value.withSelected(index);
      if (widget.config.enableHaptics) HapticFeedback.selectionClick();
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    _alternatesTimer?.cancel();
    final value = widget.alternatesNotifier?.value;
    if (!_alternatesOpen || value == null) return;
    widget.onAlternateSelected!(value.options[value.selected]);
    _closeAlternates();
    if (mounted) setState(() => _isPressed = false);
    // _alternatesOpen stays true until the tap handlers have seen this
    // release, so they do not also type the key.
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _alternatesTimer?.cancel();
    _alternatesOpen = false;
    _closeAlternates();
  }

  void _closeAlternates() {
    final notifier = widget.alternatesNotifier;
    if (notifier != null && notifier.value != null) notifier.value = null;
  }

  void _handleTapUp(TapUpDetails details) {
    if (_alternatesOpen) {
      _alternatesOpen = false;
      _clearPreview();
      return;
    }
    widget.onPressed();
    // Hold pressed state for minimum duration so quick taps are visible
    _waitingForHold = true;
    _pressHoldTimer = Timer(_minPressDuration, () {
      if (mounted && _waitingForHold) {
        setState(() => _isPressed = false);
        _waitingForHold = false;
      }
      _clearPreview();
    });
  }

  void _handleTapCancel() {
    // Sliding onto an alternate moves past the tap slop; the release is
    // handled by _handlePointerUp, which already reset the pressed state.
    if (_alternatesOpen && widget.alternatesNotifier?.value == null) {
      _alternatesOpen = false;
    }
    _pressHoldTimer?.cancel();
    _waitingForHold = false;
    setState(() => _isPressed = false);
    _repeatTimer?.cancel();
    _clearPreview();
  }

  void _handleLongPressStart(LongPressStartDetails details) {
    widget.onPressed();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      widget.onPressed();
      if (widget.config.enableHaptics) {
        HapticFeedback.selectionClick();
      }
    });
  }

  void _handleLongPressEnd(LongPressEndDetails details) {
    setState(() => _isPressed = false);
    _repeatTimer?.cancel();
    _clearPreview();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;

    final Color bgColor;
    final Color fgColor;
    if (widget.isAccent) {
      bgColor = _isPressed
          ? Color.lerp(theme.accentColor, theme.accentTextColor, 0.15)!
          : theme.accentColor;
      fgColor = theme.accentTextColor;
    } else if (widget.isActive) {
      bgColor = theme.activeKeyColor;
      fgColor = theme.activeKeyTextColor;
    } else if (widget.isSpecial) {
      bgColor =
          _isPressed ? theme.specialKeyPressedColor : theme.specialKeyColor;
      fgColor = theme.effectiveSpecialKeyTextColor;
    } else {
      bgColor = _isPressed ? theme.keyPressedColor : theme.keyColor;
      fgColor = theme.keyTextColor;
    }

    final isSingleChar = widget.label.characters.length == 1;
    final icon = widget.icon;
    final Widget face = icon != null
        ? KeyboardIcon(
            icon,
            color: fgColor,
            size: icon == KeyboardIconKind.backspace ||
                    icon == KeyboardIconKind.dismiss
                ? 24
                : 22,
          )
        : _withHint(
            Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: TextStyle(
                color: widget.labelColor ?? fgColor,
                fontSize: widget.fontSize ?? (isSingleChar ? 22 : 16),
                fontWeight: widget.fontWeight ??
                    (isSingleChar ? FontWeight.w400 : FontWeight.w500),
                height: 1.1,
              ),
            ),
            fgColor,
          );

    final borderColor = theme.keyBorderColor;
    return Expanded(
      flex: widget.flex,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: widget.config.keySpacing / 2),
        child: Semantics(
          // One node per key, labelled for screen readers: exclude the
          // glyph or icon and the gesture detector's own node.
          container: true,
          excludeSemantics: true,
          button: true,
          keyboardKey: true,
          label: widget.semanticLabel ?? widget.label,
          onTap: widget.onPressed,
          child: _wrapWithAlternates(
            GestureDetector(
              onTapDown: _handleTapDown,
              onTapUp: _handleTapUp,
              onTapCancel: _handleTapCancel,
              // Only repeating keys listen for long presses: a long-press
              // recognizer makes the tap recognizer delay onTapDown (and so
              // the press highlight, haptics and preview) by ~100ms.
              onLongPressStart:
                  widget.enableRepeat ? _handleLongPressStart : null,
              onLongPressEnd: widget.enableRepeat ? _handleLongPressEnd : null,
              child: AnimatedScale(
                scale: _isPressed ? 0.97 : 1.0,
                duration: _pressAnimationDuration,
                curve: Curves.easeOut,
                child: AnimatedContainer(
                  duration: _pressAnimationDuration,
                  curve: Curves.easeOut,
                  height: widget.config.keyHeight,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(
                      widget.config.keyBorderRadius,
                    ),
                    border: borderColor == null
                        ? null
                        : Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: theme.keyShadowColor,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: face,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _withHint(Widget label, Color textColor) {
    final hint = widget.hint;
    if (hint == null) return label;
    // Fill the key so the hint sits in its corner, not the label's.
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(child: label),
        Positioned(
          top: 1,
          right: 3,
          child: Text(
            hint,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.55),
              fontSize: 10,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  /// Adds hold-for-alternates handling when the key has alternates.
  ///
  /// Uses raw pointer events and a timer rather than a long-press gesture,
  /// because a long-press recognizer would delay every tap's onTapDown.
  Widget _wrapWithAlternates(Widget child) {
    if (!widget._hasAlternates) return child;
    return Listener(
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: child,
    );
  }
}
