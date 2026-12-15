import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';

import 'flutter_floating_keyboard_test.dart'
    show focusField, keyFinder, pumpKeyboardApp, tapKey;

List<String> digitOrder(FloatingKeyboardLayout layout) => [
      for (final row in layout.letters)
        for (final key in row)
          if (RegExp(r'^\d$').hasMatch(key.value)) key.value,
    ];

double keyboardWidth(WidgetTester tester) => tester
    .getSize(find.descendant(
      of: find.byType(FlutterFloatingKeyboard),
      matching: find.byKey(const ValueKey('flutter_floating_keyboard.deck')),
    ))
    .width;

void main() {
  testWidgets('number fields get a narrow number pad', (tester) async {
    final text = TextEditingController();
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        TextField(controller: text, keyboardType: TextInputType.number),
      ],
    );
    await focusField(tester, find.byType(TextField));

    expect(controller.currentLayout, same(FloatingKeyboardLayout.numberPad));
    expect(keyboardWidth(tester), lessThanOrEqualTo(360));
    expect(keyFinder('q'), findsNothing);
    // A plain number field takes neither a sign nor decimals.
    expect(keyFinder('-'), findsNothing);
    expect(keyFinder('.'), findsNothing);

    for (final key in ['4', '2', '0', '⌫', '7']) {
      await tapKey(tester, key);
    }
    expect(text.text, '427');
  });

  testWidgets('signed decimal fields get - and . keys', (tester) async {
    final text = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [
        TextField(
          controller: text,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
        ),
      ],
    );
    await focusField(tester, find.byType(TextField));

    for (final key in ['-', '3', '.', '5']) {
      await tapKey(tester, key);
    }
    expect(text.text, '-3.5');
  });

  testWidgets('phone fields get a phone pad; hold 0 for +', (tester) async {
    final text = TextEditingController();
    final controller = await pumpKeyboardApp(
      tester,
      fields: [TextField(controller: text, keyboardType: TextInputType.phone)],
    );
    await focusField(tester, find.byType(TextField));
    expect(controller.currentLayout, same(FloatingKeyboardLayout.phonePad));

    final gesture = await tester.startGesture(
      tester.getCenter(keyFinder('0')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
    for (final key in ['4', '4', '*', '#']) {
      await tapKey(tester, key);
    }
    expect(text.text, '+44*#');
  });

  testWidgets('PIN fields get the PIN pad, and text fields the full layout', (
    tester,
  ) async {
    final pin = TextEditingController();
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        TextField(
          controller: pin,
          keyboardType: TextInputType.number,
          obscureText: true,
        ),
        const TextField(),
      ],
    );
    await focusField(tester, find.byType(TextField).first);
    expect(controller.currentLayout, same(FloatingKeyboardLayout.pinPad));
    expect(keyboardWidth(tester), lessThanOrEqualTo(300));
    for (final key in ['1', '9', '8', '4']) {
      await tapKey(tester, key);
    }
    expect(pin.text, '1984');

    await focusField(tester, find.byType(TextField).last);
    expect(controller.currentLayout, same(FloatingKeyboardLayout.english));
    expect(keyFinder('q'), findsOneWidget);
    expect(keyboardWidth(tester), greaterThan(360));
  });

  testWidgets('pinPad: null uses the number pad for PIN fields', (
    tester,
  ) async {
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        const TextField(
          keyboardType: TextInputType.number,
          obscureText: true,
        ),
      ],
      overlayConfig: const FlutterFloatingKeyboardConfig(pinPad: null),
    );
    await focusField(tester, find.byType(TextField));
    expect(controller.currentLayout, same(FloatingKeyboardLayout.numberPad));
  });

  testWidgets('shuffled PIN pad: new order per field, stable while typing', (
    tester,
  ) async {
    final pin = TextEditingController();
    final controller = FlutterFloatingKeyboardController(
      config: const FlutterFloatingKeyboardConfig(shufflePinPad: true),
      random: Random(42),
    )..install();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => FlutterFloatingKeyboardOverlay(
          controller: controller,
          child: child!,
        ),
        home: Scaffold(
          body: Column(
            children: [
              TextField(
                controller: pin,
                keyboardType: TextInputType.number,
                obscureText: true,
              ),
              const TextField(),
            ],
          ),
        ),
      ),
    );

    await focusField(tester, find.byType(TextField).first);
    final first = digitOrder(controller.currentLayout);
    expect(first.toSet(), {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9'});
    expect(first, isNot(digitOrder(FloatingKeyboardLayout.pinPad)));

    // The keys show the shuffled order, and typing keeps it.
    await tapKey(tester, '7');
    await tapKey(tester, '3');
    expect(pin.text, '73');
    expect(digitOrder(controller.currentLayout), first);

    // Leaving and focusing the PIN field again reshuffles.
    await focusField(tester, find.byType(TextField).last);
    await focusField(tester, find.byType(TextField).first);
    expect(digitOrder(controller.currentLayout), isNot(first));
  });

  testWidgets(
      'a pad dragged to the edge does not push the full keyboard off screen',
      (tester) async {
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        const TextField(keyboardType: TextInputType.number),
        const TextField(),
      ],
    );
    Rect keyboardRect() => tester.getRect(
          find.descendant(
            of: find.byType(FlutterFloatingKeyboard),
            matching:
                find.byKey(const ValueKey('flutter_floating_keyboard.deck')),
          ),
        );

    await focusField(tester, find.byType(TextField).first);
    // Drag the 360-wide pad by its handle to the right edge of the
    // 800-wide test screen.
    final handle = keyboardRect().topCenter + const Offset(0, 10);
    await tester.dragFrom(handle, const Offset(400, 0));
    await tester.pump();
    expect(controller.position.value.dx, closeTo(220, 1));

    await focusField(tester, find.byType(TextField).last);
    await tester.pump();
    expect(keyboardRect().right, lessThanOrEqualTo(800));
    expect(keyboardRect().left, greaterThanOrEqualTo(0));
  });

  test('shuffledDigits keeps the special keys in place', () {
    final shuffled = FloatingKeyboardLayout.numberPad.shuffledDigits(
      Random(1),
    );
    List<KeyAction> actions(FloatingKeyboardLayout l) => [
          for (final row in l.letters)
            for (final k in row) k.action
        ];
    expect(actions(shuffled), actions(FloatingKeyboardLayout.numberPad));
    expect(shuffled.maxWidth, FloatingKeyboardLayout.numberPad.maxWidth);
    expect(digitOrder(shuffled).toSet(), hasLength(10));
  });
}
