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

Finder keyFinder(String label) => find.descendant(
      of: find.byType(FlutterFloatingKeyboard),
      matching: find.text(label),
    );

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

  testWidgets('decimal number fields open in numbers mode', (tester) async {
    final controller = await pumpKeyboardApp(
      tester,
      fields: [
        const TextField(
          keyboardType: TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
    await focusField(tester, find.byType(TextField));
    expect(controller.keyboardMode.value, KeyboardMode.numbers);
    expect(keyFinder('1'), findsOneWidget);
  });

  testWidgets('overlay config is shared with the controller', (tester) async {
    final controller = await pumpKeyboardApp(
      tester,
      fields: [const TextField(keyboardType: TextInputType.number)],
      overlayConfig: const FlutterFloatingKeyboardConfig(
        enableNumberMode: false,
        enableSymbolMode: false,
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
