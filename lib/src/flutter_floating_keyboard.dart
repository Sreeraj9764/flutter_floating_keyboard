import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'flutter_floating_keyboard_controller.dart';
import 'keyboard_config.dart';
import 'keyboard_icons.dart';
import 'keyboard_key_widget.dart';
import 'keyboard_layout.dart';
import 'keyboard_theme.dart';

/// A floating mini keyboard widget that can be positioned anywhere on screen.
///
/// Listens to [FlutterFloatingKeyboardController] for visibility, mode, and shift state.
/// Must be wrapped in a [Stack] and positioned appropriately by the parent.
///
/// Uses [TextFieldTapRegion] to prevent losing focus on the active text field
/// when the keyboard is tapped.
class FlutterFloatingKeyboard extends StatefulWidget {
  const FlutterFloatingKeyboard({
    super.key,
    required this.controller,
    this.config,
  });

  /// The keyboard controller that manages state and input.
  final FlutterFloatingKeyboardController controller;

  /// Configuration for the keyboard.
  ///
  /// When null, [FlutterFloatingKeyboardController.config] is used. When set,
  /// it is also assigned to the controller so both use the same settings.
  final FlutterFloatingKeyboardConfig? config;

  @override
  State<FlutterFloatingKeyboard> createState() =>
      _FlutterFloatingKeyboardState();
}

class _FlutterFloatingKeyboardState extends State<FlutterFloatingKeyboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    reverseDuration: const Duration(milliseconds: 180),
    value: widget.controller.visible.value ? 1.0 : 0.0,
  );

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _animationController,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.15),
    end: Offset.zero,
  ).animate(_curve);

  FlutterFloatingKeyboardConfig get _config => widget.controller.config;

  @override
  void initState() {
    super.initState();
    _syncConfig();
    widget.controller.visible.addListener(_handleVisibleChanged);
  }

  @override
  void didUpdateWidget(FlutterFloatingKeyboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncConfig();
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.visible.removeListener(_handleVisibleChanged);
      widget.controller.visible.addListener(_handleVisibleChanged);
      _handleVisibleChanged();
    }
  }

  void _syncConfig() {
    final config = widget.config;
    if (config != null) widget.controller.config = config;
  }

  Locale? _lastLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectLayoutForLocale();
  }

  /// Selects the configured layout matching the app's locale, when the
  /// keyboard is first built and whenever the locale changes.
  void _selectLayoutForLocale() {
    final locale = Localizations.maybeLocaleOf(context) ??
        WidgetsBinding.instance.platformDispatcher.locale;
    if (locale == _lastLocale) return;
    _lastLocale = locale;
    if (!_config.selectLayoutFromLocale) return;

    final builtIn = FloatingKeyboardLayout.forLocale(locale);
    final index = _config.layouts.indexWhere(
      (layout) =>
          identical(layout, builtIn) ||
          layout.locale?.languageCode == locale.languageCode,
    );
    if (index < 0) return;
    // Changing the notifier notifies listeners, which is not allowed while
    // building, so select after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (index < widget.controller.config.layouts.length) {
        widget.controller.selectLayout(index);
      }
    });
  }

  @override
  void dispose() {
    widget.controller.visible.removeListener(_handleVisibleChanged);
    _curve.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleVisibleChanged() {
    final visible = widget.controller.visible.value;
    if (!_config.animateShowHide) {
      _animationController.value = visible ? 1.0 : 0.0;
      return;
    }
    if (visible) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        // Fully hidden — remove from layout and hit testing entirely.
        if (_animationController.isDismissed &&
            !widget.controller.visible.value) {
          return const SizedBox.shrink();
        }
        return ValueListenableBuilder<Offset>(
          valueListenable: widget.controller.position,
          builder: (context, position, _) {
            // Account for system bottom inset (home indicator, nav bar)
            final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
            return Positioned(
              bottom: bottomInset + 8 + position.dy,
              left: 0,
              right: 0,
              child: Center(
                child: Transform.translate(
                  offset: Offset(position.dx, 0),
                  child: SlideTransition(
                    position: _slide,
                    child: FadeTransition(opacity: _curve, child: child),
                  ),
                ),
              ),
            );
          },
        );
      },
      child: _KeyboardBody(controller: widget.controller, config: _config),
    );
  }
}

class _KeyboardBody extends StatefulWidget {
  const _KeyboardBody({required this.controller, required this.config});

  final FlutterFloatingKeyboardController controller;
  final FlutterFloatingKeyboardConfig config;

  @override
  State<_KeyboardBody> createState() => _KeyboardBodyState();
}

class _KeyboardBodyState extends State<_KeyboardBody> {
  FlutterFloatingKeyboardController get controller => widget.controller;
  FlutterFloatingKeyboardConfig get config => widget.config;

  /// Coordinate space anchor for the key preview bubble.
  final GlobalKey _bodyStackKey = GlobalKey();

  /// Currently active key preview (null when no key is pressed).
  final ValueNotifier<KeyPreviewValue?> _preview =
      ValueNotifier<KeyPreviewValue?>(null);

  /// Currently open alternates popup (null when no key is held).
  final ValueNotifier<KeyAlternatesValue?> _alternates =
      ValueNotifier<KeyAlternatesValue?>(null);

  @override
  void dispose() {
    _preview.dispose();
    _alternates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = config.resolveTheme(MediaQuery.platformBrightnessOf(context));
    final showPreview =
        config.showKeyPreview ?? MediaQuery.sizeOf(context).width < 600;

    // The layout (and so the width) changes when a number, phone or PIN
    // field is focused, or the user switches layouts.
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.currentInputType,
        controller.isObscureText,
        controller.layoutIndex,
      ]),
      builder: (context, _) => TextFieldTapRegion(
        child: FocusScope(
          canRequestFocus: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width;

              final keyboardWidth = math.min(
                config.computeKeyboardWidth(availableWidth),
                controller.currentLayout.maxWidth ?? double.infinity,
              );
              _keepOnScreen(context, keyboardWidth);

              final deckBorder = theme.deckBorderColor;
              final elevation = config.elevation;
              return DecoratedBox(
                key: const ValueKey('flutter_floating_keyboard.deck'),
                decoration: BoxDecoration(
                  color: theme.backgroundColor,
                  borderRadius: BorderRadius.circular(config.borderRadius),
                  border:
                      deckBorder == null ? null : Border.all(color: deckBorder),
                  boxShadow: elevation <= 0
                      ? null
                      : [
                          // A soft, wide shadow that lifts the deck off the
                          // app, plus a tight one for its edge.
                          BoxShadow(
                            color: theme.deckShadowColor,
                            offset: Offset(0, elevation * 2.25),
                            blurRadius: elevation * 5,
                            spreadRadius: -elevation * 1.5,
                          ),
                          BoxShadow(
                            color: theme.deckShadowColor.withValues(
                              alpha: theme.deckShadowColor.a * 0.25,
                            ),
                            offset: const Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                ),
                child: DefaultTextStyle(
                  // Replace (not merge) the ambient style so key labels never
                  // pick up an app's or WidgetsApp's fallback text style.
                  style: TextStyle(
                    color: theme.keyTextColor,
                    fontSize: 14,
                    decoration: TextDecoration.none,
                  ),
                  child: Stack(
                    key: _bodyStackKey,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: keyboardWidth,
                        padding: EdgeInsets.fromLTRB(
                          8,
                          config.showDragHandle ? 0 : 6,
                          8,
                          6,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (config.showDragHandle)
                              _buildDragHandle(context, keyboardWidth, theme),
                            _buildKeyboardRows(theme, showPreview),
                          ],
                        ),
                      ),
                      _KeyPreviewLayer(
                        preview: _preview,
                        theme: theme,
                        config: config,
                      ),
                      _KeyAlternatesLayer(
                        alternates: _alternates,
                        theme: theme,
                        config: config,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Pulls the keyboard back on screen when it got wider (e.g. from a
  /// number pad to the full layout) or the screen got smaller (rotation)
  /// after it was dragged near an edge.
  void _keepOnScreen(BuildContext context, double keyboardWidth) {
    if (!config.constrainDragBounds) return;
    final maxDx = math.max(
      0.0,
      (MediaQuery.sizeOf(context).width - keyboardWidth) / 2,
    );
    if (controller.position.value.dx.abs() <= maxDx) return;
    // The position can't change while building; fix it after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = controller.position.value;
      controller.position.value = Offset(
        position.dx.clamp(-maxDx, maxDx),
        position.dy,
      );
    });
  }

  Widget _buildDragHandle(
    BuildContext context,
    double keyboardWidth,
    FlutterFloatingKeyboardTheme theme,
  ) {
    if (!config.enableDrag) return const SizedBox.shrink();

    return _EagerDragArea(
      onDragUpdate: (details) {
        final delta = Offset(details.delta.dx, -details.delta.dy);
        if (!config.constrainDragBounds) {
          controller.onDragUpdate(delta);
          return;
        }

        final screenSize = MediaQuery.sizeOf(context);
        final viewPadding = MediaQuery.viewPaddingOf(context);
        final candidate = controller.position.value + delta;

        // Horizontal: keep keyboard within screen edges
        final maxDx = (screenSize.width - keyboardWidth) / 2;
        final clampedDx = candidate.dx.clamp(-maxDx, maxDx);

        // Vertical: keep keyboard between bottom safe area and below top safe area
        final minDy = -(viewPadding.bottom + 8);
        // Use the measured size; the config value is only an estimate.
        final keyboardHeight =
            _bodyStackKey.currentContext?.size?.height ?? config.keyboardHeight;
        final maxDy = screenSize.height -
            keyboardHeight -
            viewPadding.bottom -
            viewPadding.top -
            8;
        final clampedDy = candidate.dy.clamp(minDy, maxDy);

        controller.position.value = Offset(clampedDx, clampedDy);
      },
      child: Container(
        width: double.infinity,
        height: 24,
        alignment: Alignment.center,
        child: Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(
            color: theme.dragHandleColor,
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyboardRows(
    FlutterFloatingKeyboardTheme theme,
    bool showPreview,
  ) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.keyboardMode,
        controller.isShiftActive,
        controller.isCapsLock,
        controller.currentInputType,
        controller.isObscureText,
        controller.layoutIndex,
      ]),
      builder: (context, _) {
        final mode = controller.keyboardMode.value;
        final shiftActive = controller.isShiftActive.value;
        final capsLock = controller.isCapsLock.value;
        // Never magnify what the user types into a password field.
        final preview = showPreview && !controller.isObscureText.value;
        final rows = _rowsFor(mode, controller.currentInputType.value);

        // Rows of only character keys that are shorter than the longest
        // such row are centered with half-key insets, like the middle row
        // of QWERTY. Flex is doubled so the inset can be half a key.
        bool isCharacterRow(List<FloatingKeyboardKey> row) =>
            row.isNotEmpty &&
            row.every((key) => key.action == KeyAction.character);
        int flexOf(List<FloatingKeyboardKey> row) =>
            row.fold(0, (sum, key) => sum + key.flex);
        final widest = rows.where(isCharacterRow).map(flexOf).fold(0, math.max);

        Widget buildKey(FloatingKeyboardKey key) => _buildKey(
              key,
              shiftActive || capsLock,
              capsLock,
              theme,
              preview,
            );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: rows.map((row) {
            final inset = isCharacterRow(row) ? widest - flexOf(row) : 0;
            return Padding(
              padding: EdgeInsets.symmetric(vertical: config.rowSpacing / 2),
              child: Row(
                children: inset <= 0
                    ? row.map(buildKey).toList()
                    : [
                        Spacer(flex: inset),
                        for (final key in row) buildKey(_withFlex(key, 2)),
                        Spacer(flex: inset),
                      ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  bool get _hasMultipleLayouts => config.layouts.length > 1;

  /// Digits on number, phone and PIN pads are larger.
  double? get _padFontSize => controller.activePad != null ? 26 : null;

  static const _defaultGlyphs = {
    KeyAction.shift: '⇧',
    KeyAction.backspace: '⌫',
    KeyAction.enter: '⏎',
    KeyAction.dismiss: '⌨↓',
    KeyAction.nextLayout: '🌐',
  };

  /// Whether [key] shows its standard glyph, which is drawn as an icon. A
  /// custom label is shown as text instead.
  static bool _usesDefaultGlyph(FloatingKeyboardKey key) =>
      key.label == null || key.label == _defaultGlyphs[key.action];

  /// [key] with its flex multiplied by [factor].
  static FloatingKeyboardKey _withFlex(FloatingKeyboardKey key, int factor) =>
      FloatingKeyboardKey(
        value: key.value,
        shiftedValue: key.shiftedValue,
        label: key.label,
        flex: key.flex * factor,
        action: key.action,
        modeTarget: key.modeTarget,
        alternates: key.alternates,
        shiftedAlternates: key.shiftedAlternates,
      );

  /// Whether the focused field can take what [key] types: number fields
  /// accept `.` and `-` only when declared with
  /// `TextInputType.numberWithOptions(decimal: true / signed: true)`.
  bool _isUsable(FloatingKeyboardKey key) {
    final type = controller.currentInputType.value;
    if (type == null || type.index != TextInputType.number.index) return true;
    switch (key.action) {
      case KeyAction.decimalSeparator:
        return type.decimal ?? false;
      case KeyAction.minusSign:
        return type.signed ?? false;
      default:
        return true;
    }
  }

  List<List<FloatingKeyboardKey>> _rowsFor(
    KeyboardMode mode,
    TextInputType? inputType,
  ) {
    final rows = controller.currentLayout.rowsFor(mode, inputType: inputType);
    return _removeUnavailableKeys(rows);
  }

  /// Removes keys whose action is unavailable: mode-switch keys for disabled
  /// modes, and the layout key when there is only one layout.
  List<List<FloatingKeyboardKey>> _removeUnavailableKeys(
    List<List<FloatingKeyboardKey>> rows,
  ) {
    if (config.enableNumberMode &&
        config.enableSymbolMode &&
        _hasMultipleLayouts) {
      return rows;
    }
    return rows
        .map(
          (row) => row.where((key) {
            switch (key.action) {
              case KeyAction.nextLayout:
                return _hasMultipleLayouts;
              case KeyAction.modeSwitch:
                switch (key.modeTarget) {
                  case KeyboardMode.numbers:
                    // The "123" key still acts as a gateway to symbols when
                    // only symbols are enabled.
                    return config.enableNumberMode || config.enableSymbolMode;
                  case KeyboardMode.symbols:
                    return config.enableSymbolMode;
                  case KeyboardMode.letters:
                  case null:
                    return true;
                }
              default:
                return true;
            }
          }).toList(),
        )
        .toList();
  }

  Widget _buildKey(
    FloatingKeyboardKey key,
    bool isUppercase,
    bool isCapsLock,
    FlutterFloatingKeyboardTheme theme,
    bool showPreview,
  ) {
    final label = key.labelFor(shifted: isUppercase);

    if (!_isUsable(key)) {
      // Keep the grid: an unusable pad key leaves an empty cell.
      return Expanded(
        flex: key.flex,
        child: SizedBox(height: config.keyHeight),
      );
    }

    switch (key.action) {
      case KeyAction.character:
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          config: config,
          theme: theme,
          showPreview: showPreview,
          previewNotifier: _preview,
          previewCoordinateKey: _bodyStackKey,
          onPressed: () => controller.onKeyPressed(key),
          fontSize: _padFontSize,
          hint: config.showShiftHints && !isUppercase ? key.shiftHint : null,
          alternates: key.alternatesFor(shifted: isUppercase),
          alternatesNotifier: _alternates,
          // The alternates are already resolved for the shift state.
          onAlternateSelected: (text) => controller.onKeyPressed(
            FloatingKeyboardKey.character(text, shiftedValue: text),
          ),
        );

      case KeyAction.backspace:
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          isSpecial: true,
          enableRepeat: true,
          icon: _usesDefaultGlyph(key) ? KeyboardIconKind.backspace : null,
          config: config,
          theme: theme,
          semanticLabel: config.labels.backspaceSemantics,
          onPressed: controller.onBackspace,
        );

      case KeyAction.shift:
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          isSpecial: true,
          isActive: isUppercase,
          icon: !_usesDefaultGlyph(key)
              ? null
              : isCapsLock
                  ? KeyboardIconKind.capsLock
                  : isUppercase
                      ? KeyboardIconKind.shiftOn
                      : KeyboardIconKind.shift,
          config: config,
          theme: theme,
          semanticLabel: isCapsLock
              ? config.labels.capsLockSemantics
              : config.labels.shiftSemantics,
          onPressed: controller.onShift,
        );

      case KeyAction.space:
        // Like the system keyboard, name the layout on the space bar when
        // the user can switch layouts.
        final spaceLabel = key.label ??
            (_hasMultipleLayouts
                ? controller.currentLayout.name
                : config.labels.space);
        return KeyboardKeyWidget(
          label: spaceLabel,
          flex: key.flex,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          labelColor: theme.effectiveSecondaryTextColor,
          config: config,
          theme: theme,
          semanticLabel: config.labels.spaceSemantics,
          onPressed: controller.onSpace,
        );

      case KeyAction.enter:
        return _buildEnterKey(key, label, theme);

      case KeyAction.modeSwitch:
        return _buildModeSwitchKey(key, label, theme);

      case KeyAction.dismiss:
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          isSpecial: true,
          icon: _usesDefaultGlyph(key) ? KeyboardIconKind.dismiss : null,
          config: config,
          theme: theme,
          semanticLabel: config.labels.dismissSemantics,
          onPressed: controller.onDismiss,
        );

      case KeyAction.decimalSeparator:
      case KeyAction.minusSign:
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          fontSize: _padFontSize,
          config: config,
          theme: theme,
          onPressed: () => controller.onKeyPressed(key),
        );

      case KeyAction.nextLayout:
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          isSpecial: true,
          icon: _usesDefaultGlyph(key) ? KeyboardIconKind.globe : null,
          config: config,
          theme: theme,
          semanticLabel: config.labels.nextLayoutSemantics,
          onPressed: controller.onNextLayout,
        );
    }
  }

  /// Enter key whose label follows the focused field's [TextInputAction].
  Widget _buildEnterKey(
    FloatingKeyboardKey key,
    String defaultLabel,
    FlutterFloatingKeyboardTheme theme,
  ) {
    return ValueListenableBuilder<TextInputAction?>(
      valueListenable: controller.currentInputAction,
      builder: (context, action, _) {
        final actionLabel = config.labels.forAction(action);
        final label = actionLabel ?? defaultLabel;
        // An action (done, search...) is the one accent key; a newline is
        // a quiet special key with the return icon.
        final isAction = actionLabel != null;
        return KeyboardKeyWidget(
          label: label,
          flex: key.flex,
          isSpecial: !isAction,
          isAccent: isAction,
          fontWeight: isAction ? FontWeight.w600 : null,
          icon: !isAction && _usesDefaultGlyph(key)
              ? KeyboardIconKind.returnKey
              : null,
          config: config,
          theme: theme,
          semanticLabel: actionLabel ?? config.labels.enterSemantics,
          onPressed: controller.onEnter,
        );
      },
    );
  }

  Widget _buildModeSwitchKey(
    FloatingKeyboardKey key,
    String label,
    FlutterFloatingKeyboardTheme theme,
  ) {
    var target = key.modeTarget;
    var effectiveLabel = label;
    // When numbers are disabled but symbols are enabled, the letters-mode
    // "123" key becomes a symbols key.
    if (target == KeyboardMode.numbers &&
        !config.enableNumberMode &&
        config.enableSymbolMode) {
      target = KeyboardMode.symbols;
      effectiveLabel = '#+=';
    }
    final semanticLabel = switch (target) {
      KeyboardMode.numbers => config.labels.numbersSemantics,
      KeyboardMode.symbols => config.labels.symbolsSemantics,
      KeyboardMode.letters || null => config.labels.lettersSemantics,
    };
    return KeyboardKeyWidget(
      label: effectiveLabel,
      flex: key.flex,
      isSpecial: true,
      config: config,
      theme: theme,
      semanticLabel: semanticLabel,
      onPressed: () => controller.onModeSwitch(target),
    );
  }
}

/// The raised look shared by the preview bubble and the alternates popup.
BoxDecoration _popupDecoration(
  FlutterFloatingKeyboardTheme theme,
  BorderRadius radius,
) {
  final border = theme.keyBorderColor;
  return BoxDecoration(
    color: theme.keyColor,
    borderRadius: radius,
    border: border == null ? null : Border.all(color: border),
    boxShadow: [
      BoxShadow(
        color: theme.popupShadowColor,
        offset: const Offset(0, 10),
        blurRadius: 28,
        spreadRadius: -6,
      ),
      BoxShadow(color: theme.keyShadowColor, offset: const Offset(0, 1)),
    ],
  );
}

/// Renders the alternates popup above a held key.
class _KeyAlternatesLayer extends StatelessWidget {
  const _KeyAlternatesLayer({
    required this.alternates,
    required this.theme,
    required this.config,
  });

  final ValueNotifier<KeyAlternatesValue?> alternates;
  final FlutterFloatingKeyboardTheme theme;
  final FlutterFloatingKeyboardConfig config;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<KeyAlternatesValue?>(
      valueListenable: alternates,
      builder: (context, value, _) {
        if (value == null) return const SizedBox.shrink();
        final radius = BorderRadius.circular(config.keyBorderRadius + 4);
        return Positioned.fromRect(
          rect: value.rect,
          child: IgnorePointer(
            child: Container(
              decoration: _popupDecoration(theme, radius),
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  for (var i = 0; i < value.options.length; i++)
                    Expanded(
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == value.selected ? theme.accentColor : null,
                          borderRadius: BorderRadius.circular(
                            config.keyBorderRadius,
                          ),
                        ),
                        child: Text(
                          value.options[i],
                          style: TextStyle(
                            color: i == value.selected
                                ? theme.accentTextColor
                                : theme.keyTextColor,
                            fontSize: 22,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Renders the magnified key preview bubble above the pressed key.
class _KeyPreviewLayer extends StatelessWidget {
  const _KeyPreviewLayer({
    required this.preview,
    required this.theme,
    required this.config,
  });

  final ValueNotifier<KeyPreviewValue?> preview;
  final FlutterFloatingKeyboardTheme theme;
  final FlutterFloatingKeyboardConfig config;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<KeyPreviewValue?>(
      valueListenable: preview,
      builder: (context, value, _) {
        if (value == null) return const SizedBox.shrink();

        final keyRect = value.keyRect;
        final bubbleWidth = (keyRect.width * 1.45).clamp(44.0, 96.0);
        final bubbleHeight = config.keyHeight * 1.25;

        return Positioned(
          left: keyRect.center.dx - bubbleWidth / 2,
          top: keyRect.top - bubbleHeight - 6,
          child: IgnorePointer(
            child: Container(
              width: bubbleWidth,
              height: bubbleHeight,
              alignment: Alignment.center,
              decoration: _popupDecoration(
                theme,
                BorderRadius.circular(config.keyBorderRadius + 4),
              ),
              child: Text(
                value.label,
                style: TextStyle(
                  color: theme.keyTextColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A drag area that wins the gesture arena immediately on pointer down.
///
/// This prevents [TextFieldTapRegion] or parent gesture detectors from
/// stealing the drag gesture away from the keyboard handle.
class _EagerDragArea extends StatelessWidget {
  const _EagerDragArea({required this.onDragUpdate, required this.child});

  final GestureDragUpdateCallback onDragUpdate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: <Type, GestureRecognizerFactory>{
        _EagerPanGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<_EagerPanGestureRecognizer>(
          () => _EagerPanGestureRecognizer(),
          (_EagerPanGestureRecognizer recognizer) {
            recognizer.onUpdate = onDragUpdate;
          },
        ),
      },
      child: child,
    );
  }
}

/// A [PanGestureRecognizer] that immediately wins the gesture arena.
///
/// By resolving as accepted on the first allowed pointer, this recognizer
/// guarantees the drag handle always captures the gesture before competing
/// recognizers (e.g. from TextFieldTapRegion or parent Scrollable).
class _EagerPanGestureRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
