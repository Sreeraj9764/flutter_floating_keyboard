import 'package:flutter/material.dart';
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps an app with the floating keyboard installed and the given fields.
Future<FlutterFloatingKeyboardController> pumpKeyboardApp(
  WidgetTester tester, {
  required List<Widget> fields,
  FlutterFloatingKeyboardConfig? controllerConfig,
  FlutterFloatingKeyboardConfig? overlayConfig,
}) async {
  final controller = FlutterFloatingKeyboardController(
    config: controllerConfig,
  );
  controller.install();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => FlutterFloatingKeyboardOverlay(
        controller: controller,
        config: overlayConfig,
        child: child!,
      ),
      home: Scaffold(body: Column(children: fields)),
    ),
  );
  return controller;
}

/// Special keys show icons, so tests name them by their usual glyph and
/// find them by their screen reader label.
const iconKeyLabels = {
  '⇧': 'Shift',
  '⇪': 'Caps lock on',
  '⌫': 'Backspace',
  '⏎': 'Enter',
  '⌨↓': 'Dismiss keyboard',
  '🌐': 'Next keyboard layout',
};

/// Finds the key labelled [label] (text, or an icon key's glyph).
Finder keyFinder(String label) {
  final iconLabel = iconKeyLabels[label];
  return find.descendant(
    of: find.byType(FlutterFloatingKeyboard),
    matching:
        iconLabel == null ? find.text(label) : find.bySemanticsLabel(iconLabel),
  );
}

Future<void> tapKey(WidgetTester tester, String label) async {
  await tester.tap(keyFinder(label));
  // Let the key's minimum-press timer finish.
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> focusField(WidgetTester tester, Finder field) async {
  await tester.tap(field);
  // Start, then finish, the show animation.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  layoutTests();

  testWidgets('typing inserts characters into the focused field', (
    tester,
  ) async {
    final text = TextEditingController();
    final controller = await pumpKeyboardApp(
      tester,
      fields: [TextField(controller: text)],
    );

    await focusField(tester, find.byType(TextField));
    expect(controller.visible.value, isTrue);

    await tapKey(tester, 'h');
    await tapKey(tester, 'i');
    await tapKey(tester, 'space');
    expect(text.text, 'hi ');
  });

  testWidgets('backspace removes a whole emoji, not half of it', (
    tester,
  ) async {
    final text = TextEditingController();
    await pumpKeyboardApp(tester, fields: [TextField(controller: text)]);
    await focusField(tester, find.byType(TextField));

    const value = 'a👍🏽👨‍👩‍👧';
    text.value = const TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    await tester.pump();

    await tapKey(tester, '⌫');
    expect(text.text, 'a👍🏽');
    await tapKey(tester, '⌫');
    expect(text.text, 'a');
  });

  testWidgets('shift uppercases one letter; double tap locks caps', (
    tester,
  ) async {
    final text = TextEditingController();
    await pumpKeyboardApp(tester, fields: [TextField(controller: text)]);
    await focusField(tester, find.byType(TextField));

    await tapKey(tester, '⇧');
    expect(keyFinder('A'), findsOneWidget);
    await tapKey(tester, 'A');
    await tapKey(tester, 'b');
    expect(text.text, 'Ab');

    await tapKey(tester, '⇧');
    await tapKey(tester, '⇧');
    await tapKey(tester, 'C');
    await tapKey(tester, 'D');
    expect(text.text, 'AbCD');
  });

  testWidgets('sentence capitalization shifts at the start of sentences', (
    tester,
  ) async {
    final text = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [
        TextField(
          controller: text,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
    await focusField(tester, find.byType(TextField));

    await tapKey(tester, 'H');
    await tapKey(tester, 'i');
    await tapKey(tester, '.');
    await tapKey(tester, 'space');
    await tapKey(tester, 'Y');
    await tapKey(tester, 'o');
    expect(text.text, 'Hi. Yo');
  });

  testWidgets('character capitalization keeps every letter uppercase', (
    tester,
  ) async {
    final text = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [
        TextField(
          controller: text,
          textCapitalization: TextCapitalization.characters,
        ),
      ],
    );
    await focusField(tester, find.byType(TextField));

    await tapKey(tester, 'A');
    await tapKey(tester, 'B');
    expect(text.text, 'AB');
  });

  testWidgets('next action moves focus to the next field', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await pumpKeyboardApp(
      tester,
      fields: [
        TextField(focusNode: first, textInputAction: TextInputAction.next),
        TextField(focusNode: second, textInputAction: TextInputAction.done),
      ],
    );
    await focusField(tester, find.byType(TextField).first);
    expect(first.hasFocus, isTrue);

    await tapKey(tester, 'next');
    expect(second.hasFocus, isTrue);
    expect(keyFinder('done'), findsOneWidget);
  });

  testWidgets('dismiss key unfocuses the field and hides the keyboard', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final controller = await pumpKeyboardApp(
      tester,
      fields: [TextField(focusNode: focus)],
    );
    await focusField(tester, find.byType(TextField));
    expect(focus.hasFocus, isTrue);

    await tapKey(tester, '⌨↓');
    await tester.pump(const Duration(milliseconds: 300));
    expect(focus.hasFocus, isFalse);
    expect(controller.visible.value, isFalse);
    expect(keyFinder('q'), findsNothing);

    // Focusing again brings the keyboard back.
    await focusField(tester, find.byType(TextField));
    expect(controller.visible.value, isTrue);
  });

  testWidgets('email fields get an @ key, URL fields get / and .com', (
    tester,
  ) async {
    final email = TextEditingController();
    final url = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [
        TextField(controller: email, keyboardType: TextInputType.emailAddress),
        TextField(controller: url, keyboardType: TextInputType.url),
      ],
    );

    await focusField(tester, find.byType(TextField).first);
    await tapKey(tester, 'a');
    await tapKey(tester, '@');
    expect(email.text, 'a@');

    await focusField(tester, find.byType(TextField).last);
    expect(keyFinder('@'), findsNothing);
    await tapKey(tester, '/');
    await tapKey(tester, '⇧');
    await tapKey(tester, '.com');
    expect(url.text, '/.com');
  });

  testWidgets('without a number pad, number fields open in numbers mode', (
    tester,
  ) async {
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        const TextField(
          keyboardType: TextInputType.numberWithOptions(decimal: true),
        ),
      ],
      overlayConfig: const FlutterFloatingKeyboardConfig(numberPad: null),
    );
    await focusField(tester, find.byType(TextField));
    expect(controller.activePad, isNull);
    expect(controller.keyboardMode.value, KeyboardMode.numbers);
    expect(keyFinder('1'), findsOneWidget);
    expect(keyFinder('#+='), findsOneWidget);
  });

  testWidgets('overlay config is shared with the controller', (tester) async {
    final controller = await pumpKeyboardApp(
      tester,
      fields: [const TextField(keyboardType: TextInputType.number)],
      overlayConfig: const FlutterFloatingKeyboardConfig(
        enableNumberMode: false,
        enableSymbolMode: false,
        numberPad: null,
      ),
    );
    expect(controller.config.enableNumberMode, isFalse);

    await focusField(tester, find.byType(TextField));
    // Number mode is disabled, so the keyboard stays on letters.
    expect(controller.keyboardMode.value, KeyboardMode.letters);
    expect(keyFinder('q'), findsOneWidget);
    expect(keyFinder('123'), findsNothing);
  });

  group('key preview', () {
    Future<void> pumpPhone(WidgetTester tester, {required bool obscure}) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpKeyboardApp(
        tester,
        fields: [TextField(obscureText: obscure)],
      );
      await focusField(tester, find.byType(TextField));
    }

    Future<int> labelsWhilePressing(WidgetTester tester, String label) async {
      final gesture = await tester.startGesture(
        tester.getCenter(keyFinder(label)),
      );
      await tester.pump();
      final count = keyFinder(label).evaluate().length;
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      return count;
    }

    testWidgets('shows a bubble on phones', (tester) async {
      await pumpPhone(tester, obscure: false);
      expect(await labelsWhilePressing(tester, 'q'), 2);
    });

    testWidgets('never shows a bubble in password fields', (tester) async {
      await pumpPhone(tester, obscure: true);
      expect(await labelsWhilePressing(tester, 'q'), 1);
    });
  });

  group('FlutterFloatingKeyboardConfig', () {
    test('brightness override wins over the ambient brightness', () {
      const config = FlutterFloatingKeyboardConfig(
        brightness: Brightness.dark,
      );
      expect(
        config.resolveTheme(Brightness.light),
        same(FlutterFloatingKeyboardTheme.dark),
      );
      expect(
        const FlutterFloatingKeyboardConfig().resolveTheme(Brightness.dark),
        same(FlutterFloatingKeyboardTheme.dark),
      );
    });

    test('computeKeyboardWidth follows breakpoints and max width', () {
      const config = FlutterFloatingKeyboardConfig();
      expect(config.computeKeyboardWidth(400), 380);
      expect(config.computeKeyboardWidth(800), 600);
      expect(config.computeKeyboardWidth(2000), 700);
      expect(
        const FlutterFloatingKeyboardConfig(
          widthFactor: 0.5,
        ).computeKeyboardWidth(800),
        400,
      );
    });
  });
}

void layoutTests() {
  final dvorak = FloatingKeyboardLayout.fromCharacters(
    name: 'Dvorak',
    rows: ["',.pyfgcrl", 'aoeuidhtns', ';qjkxbmwvz'],
  );

  group('FloatingKeyboardLayout.fromCharacters', () {
    test('splits rows into keys and adds shift, backspace and bottom row', () {
      final layout = FloatingKeyboardLayout.fromCharacters(
        name: 'Test',
        rows: ['abc', 'd e f'],
      );
      final letters = layout.rowsFor(KeyboardMode.letters);
      expect(letters, hasLength(3));
      expect(letters[0].map((k) => k.value), ['a', 'b', 'c']);
      expect(letters[1].first.action, KeyAction.shift);
      expect(letters[1].last.action, KeyAction.backspace);
      expect(letters[1].map((k) => k.value).where((v) => v.isNotEmpty), [
        'd',
        'e',
        'f',
      ]);
      expect(letters[2].any((k) => k.action == KeyAction.space), isTrue);
    });

    test('keeps combined characters together and allows multi-char keys', () {
      final layout = FloatingKeyboardLayout.fromCharacters(
        name: 'Test',
        rows: ['ने कि', 'éá'],
      );
      final letters = layout.rowsFor(KeyboardMode.letters);
      expect(letters[0].map((k) => k.value), ['ने', 'कि']);
      // 'é' (precomposed) and 'á' (a + combining accent) are one key each.
      expect(
        letters[1].where((k) => k.action == KeyAction.character),
        hasLength(2),
      );
    });

    test('adapts the bottom row to email and URL fields', () {
      List<String> bottom(TextInputType type) => dvorak
          .rowsFor(KeyboardMode.letters, inputType: type)
          .last
          .map((k) => k.value)
          .toList();
      expect(bottom(TextInputType.emailAddress), contains('@'));
      expect(bottom(TextInputType.url), containsAll(['/', '.com']));
      expect(bottom(TextInputType.text), contains(','));
    });

    test('custom layouts without email rows fall back to letters', () {
      const layout = FloatingKeyboardLayout(
        name: 'Minimal',
        letters: [
          [FloatingKeyboardKey.character('x')],
        ],
      );
      expect(
        layout.rowsFor(
          KeyboardMode.letters,
          inputType: TextInputType.emailAddress,
        ),
        same(layout.letters),
      );
    });
  });

  group('FloatingKeyboardKey', () {
    test('shifted value defaults to uppercase only when length is kept', () {
      expect(
        const FloatingKeyboardKey.character('a').valueFor(shifted: true),
        'A',
      );
      expect(
        const FloatingKeyboardKey.character('ß').valueFor(shifted: true),
        'ß',
      );
      expect(
        const FloatingKeyboardKey.character(
          'ß',
          shiftedValue: 'ẞ',
        ).valueFor(shifted: true),
        'ẞ',
      );
    });

    test('special keys have standard labels', () {
      expect(
          const FloatingKeyboardKey.backspace().labelFor(shifted: false), '⌫');
      expect(
        const FloatingKeyboardKey(
          action: KeyAction.modeSwitch,
          modeTarget: KeyboardMode.symbols,
        ).labelFor(shifted: false),
        '#+=',
      );
    });
  });

  testWidgets('types with a custom layout and its shifted values', (
    tester,
  ) async {
    final text = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [TextField(controller: text)],
      overlayConfig: FlutterFloatingKeyboardConfig(
        layouts: [
          FloatingKeyboardLayout.fromCharacters(
            name: 'German-ish',
            rows: ['qwertzuiopü', 'asdfghjklß'],
            shiftedValues: const {'ß': 'ẞ'},
          ),
        ],
      ),
    );
    await focusField(tester, find.byType(TextField));

    // A single layout has no globe key and keeps the plain space label.
    expect(keyFinder('🌐'), findsNothing);
    expect(keyFinder('space'), findsOneWidget);

    await tapKey(tester, 'z');
    await tapKey(tester, '⇧');
    await tapKey(tester, 'ẞ');
    await tapKey(tester, 'ü');
    expect(text.text, 'zẞü');
  });

  testWidgets('globe key cycles layouts and names them on the space bar', (
    tester,
  ) async {
    final text = TextEditingController();
    final controller = await pumpKeyboardApp(
      tester,
      fields: [TextField(controller: text)],
      overlayConfig: FlutterFloatingKeyboardConfig(
        layouts: [FloatingKeyboardLayout.english, dvorak],
      ),
    );
    await focusField(tester, find.byType(TextField));

    expect(keyFinder('English'), findsOneWidget);
    expect(keyFinder('q'), findsOneWidget);
    await tapKey(tester, 'q');

    await tapKey(tester, '🌐');
    expect(controller.currentLayout, same(dvorak));
    expect(keyFinder('Dvorak'), findsOneWidget);
    await tapKey(tester, 'p');
    await tapKey(tester, 'Dvorak');
    expect(text.text, 'qp ');

    // Numbers mode keeps the globe key too.
    await tapKey(tester, '123');
    await tapKey(tester, '🌐');
    expect(controller.currentLayout, same(FloatingKeyboardLayout.english));
  });

  testWidgets('README calculator pad replaces the number pad', (
    tester,
  ) async {
    const calculatorPad = FloatingKeyboardLayout(
      name: 'Calculator',
      maxWidth: 320,
      letters: [
        [
          FloatingKeyboardKey.character('7'),
          FloatingKeyboardKey.character('8'),
          FloatingKeyboardKey.character('9'),
          FloatingKeyboardKey.backspace(flex: 1),
        ],
        [
          FloatingKeyboardKey.character('4'),
          FloatingKeyboardKey.character('5'),
          FloatingKeyboardKey.character('6'),
          FloatingKeyboardKey.character('%'),
        ],
        [
          FloatingKeyboardKey.character('1'),
          FloatingKeyboardKey.character('2'),
          FloatingKeyboardKey.character('3'),
          FloatingKeyboardKey.enter(flex: 1),
        ],
        [
          FloatingKeyboardKey.character('0', flex: 2),
          FloatingKeyboardKey.decimalSeparator(),
          FloatingKeyboardKey.dismiss(flex: 1),
        ],
      ],
    );
    final text = TextEditingController();
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        TextField(
          controller: text,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
      overlayConfig: const FlutterFloatingKeyboardConfig(
        numberPad: calculatorPad,
      ),
    );
    await focusField(tester, find.byType(TextField));

    expect(controller.currentLayout, same(calculatorPad));
    for (final key in ['1', '0', '.', '5', '%', '9', '⌫']) {
      await tapKey(tester, key);
    }
    expect(text.text, '10.5%');
  });

  test('config changes keep the layout index valid', () {
    final controller = FlutterFloatingKeyboardController(
      config: FlutterFloatingKeyboardConfig(
        layouts: [FloatingKeyboardLayout.english, dvorak],
      ),
    );
    addTearDown(controller.dispose);
    controller.selectLayout(1);
    expect(controller.currentLayout, same(dvorak));
    expect(() => controller.selectLayout(2), throwsRangeError);

    controller.config = const FlutterFloatingKeyboardConfig();
    expect(controller.layoutIndex.value, 0);
    expect(controller.currentLayout, same(FloatingKeyboardLayout.english));

    controller.config = const FlutterFloatingKeyboardConfig(layouts: []);
    expect(controller.currentLayout, same(FloatingKeyboardLayout.english));
  });
}
