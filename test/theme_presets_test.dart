import 'package:flutter/material.dart';
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';
import 'package:flutter_floating_keyboard/src/keyboard_icons.dart';
import 'package:flutter_test/flutter_test.dart';

import 'flutter_floating_keyboard_test.dart'
    show focusField, keyFinder, pumpKeyboardApp, tapKey;

/// The icon drawn on the key found by [key].
KeyboardIconKind? iconOf(WidgetTester tester, Finder key) {
  final icons = find.descendant(of: key, matching: find.byType(KeyboardIcon));
  if (icons.evaluate().isEmpty) return null;
  return tester.widget<KeyboardIcon>(icons).kind;
}

/// The fill of the key found by [key].
Color? fillOf(WidgetTester tester, Finder key) {
  final box = tester.widget<AnimatedContainer>(
    find.descendant(of: key, matching: find.byType(AnimatedContainer)),
  );
  return (box.decoration as BoxDecoration?)?.color;
}

void main() {
  group('presets', () {
    test('Refined is the default, Refined Dark in dark mode', () {
      const config = FlutterFloatingKeyboardConfig();
      expect(
        config.resolveTheme(Brightness.light),
        same(FlutterFloatingKeyboardTheme.refined),
      );
      expect(
        config.resolveTheme(Brightness.dark),
        same(FlutterFloatingKeyboardTheme.refinedDark),
      );
      expect(
        FlutterFloatingKeyboardTheme.light,
        same(FlutterFloatingKeyboardTheme.refined),
      );
      expect(
        FlutterFloatingKeyboardTheme.dark,
        same(FlutterFloatingKeyboardTheme.refinedDark),
      );
    });

    test('the constructor defaults are Refined', () {
      const theme = FlutterFloatingKeyboardTheme();
      const refined = FlutterFloatingKeyboardTheme.refined;
      expect(theme.backgroundColor, refined.backgroundColor);
      expect(theme.keyColor, refined.keyColor);
      expect(theme.accentColor, refined.accentColor);
    });

    test('Midnight outlines its keys instead of shadowing them', () {
      const midnight = FlutterFloatingKeyboardTheme.midnight;
      expect(midnight.keyBorderColor, isNotNull);
      expect(midnight.keyShadowColor.a, 0);
      expect(FlutterFloatingKeyboardTheme.refined.keyBorderColor, isNull);
    });

    test('optional colors fall back to the key text color', () {
      const theme = FlutterFloatingKeyboardTheme(keyTextColor: Colors.red);
      expect(theme.effectiveSpecialKeyTextColor, Colors.red);
      expect(theme.effectiveSecondaryTextColor.a, closeTo(0.6, 0.01));
    });
  });

  testWidgets('shift shows outline, filled and caps lock icons', (
    tester,
  ) async {
    await pumpKeyboardApp(tester, fields: [const TextField()]);
    await focusField(tester, find.byType(TextField));

    expect(iconOf(tester, keyFinder('⇧')), KeyboardIconKind.shift);
    await tapKey(tester, '⇧');
    expect(iconOf(tester, keyFinder('⇧')), KeyboardIconKind.shiftOn);
    await tapKey(tester, '⇧');
    expect(iconOf(tester, keyFinder('⇪')), KeyboardIconKind.capsLock);

    expect(iconOf(tester, keyFinder('⌫')), KeyboardIconKind.backspace);
    expect(iconOf(tester, keyFinder('⌨↓')), KeyboardIconKind.dismiss);
    // A single layout has no globe key.
    expect(keyFinder('🌐'), findsNothing);
  });

  testWidgets('enter is a quiet return key, or the accent for an action', (
    tester,
  ) async {
    await pumpKeyboardApp(
      tester,
      fields: [
        const TextField(maxLines: 3),
        const TextField(textInputAction: TextInputAction.search),
      ],
    );
    const theme = FlutterFloatingKeyboardTheme.refined;

    await focusField(tester, find.byType(TextField).first);
    expect(iconOf(tester, keyFinder('⏎')), KeyboardIconKind.returnKey);
    expect(fillOf(tester, keyFinder('⏎')), theme.specialKeyColor);

    await focusField(tester, find.byType(TextField).last);
    final search = find.ancestor(
      of: keyFinder('search'),
      matching: find.byType(AnimatedContainer),
    );
    expect(
      (tester.widget<AnimatedContainer>(search).decoration as BoxDecoration)
          .color,
      theme.accentColor,
    );
  });

  testWidgets('the middle QWERTY row is inset by half a key', (tester) async {
    await pumpKeyboardApp(tester, fields: [const TextField()]);
    await focusField(tester, find.byType(TextField));

    Rect keyRect(String label) => tester.getRect(
          find.ancestor(
            of: keyFinder(label),
            matching: find.byType(AnimatedContainer),
          ),
        );
    final q = keyRect('q');
    final a = keyRect('a');
    expect(a.width, closeTo(q.width, 0.5));
    // Half a key (plus half the spacing) to the right of q.
    final pitch = keyRect('w').left - q.left;
    expect(a.left - q.left, closeTo(pitch / 2, 1));
  });

  testWidgets('custom labels on special keys stay text', (tester) async {
    const layout = FloatingKeyboardLayout(
      name: 'Custom',
      letters: [
        [
          FloatingKeyboardKey.character('x'),
          FloatingKeyboardKey.backspace(label: 'DEL'),
          FloatingKeyboardKey.dismiss(),
        ],
      ],
    );
    await pumpKeyboardApp(
      tester,
      fields: [const TextField()],
      overlayConfig: const FlutterFloatingKeyboardConfig(layouts: [layout]),
    );
    await focusField(tester, find.byType(TextField));

    expect(keyFinder('DEL'), findsOneWidget);
    expect(iconOf(tester, keyFinder('⌨↓')), KeyboardIconKind.dismiss);
  });

  testWidgets('Midnight keys get a border', (tester) async {
    await pumpKeyboardApp(
      tester,
      fields: [const TextField()],
      overlayConfig: const FlutterFloatingKeyboardConfig(
        theme: FlutterFloatingKeyboardTheme.midnight,
        darkTheme: FlutterFloatingKeyboardTheme.midnight,
      ),
    );
    await focusField(tester, find.byType(TextField));

    final q = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: keyFinder('q'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = q.decoration as BoxDecoration;
    expect(decoration.color, FlutterFloatingKeyboardTheme.midnight.keyColor);
    expect(decoration.border, isNotNull);
  });
}
