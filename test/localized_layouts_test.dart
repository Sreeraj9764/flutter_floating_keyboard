import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';

import 'flutter_floating_keyboard_test.dart'
    show focusField, keyFinder, pumpKeyboardApp, tapKey;

/// Every character a layout's letters mode can type: key values, shifted
/// values, and the alternates offered by holding a key.
Set<String> reachable(FloatingKeyboardLayout layout) => {
      for (final row in layout.letters)
        for (final key in row)
          if (key.action == KeyAction.character) ...[
            key.value,
            key.effectiveShiftedValue,
            ...key.alternatesFor(shifted: false),
            ...key.alternatesFor(shifted: true),
          ],
    };

List<String> chars(String s) => s.runes.map(String.fromCharCode).toList();

void main() {
  group('built-in layouts can type their whole alphabet', () {
    final cases = <String, (FloatingKeyboardLayout, String)>{
      'French': (
        FloatingKeyboardLayout.french,
        'azertyuiopqsdfghjklmwxcvbn'
            "'àâæçéèêëîïôœùûüÿ"
      ),
      'German': (
        FloatingKeyboardLayout.german,
        'abcdefghijklmnopqrstuvwxyz'
            'äöüß'
      ),
      'Spanish': (
        FloatingKeyboardLayout.spanish,
        'abcdefghijklmnñopqrstuvwxyz'
            'áéíóúü¿¡'
      ),
      'Swedish': (
        FloatingKeyboardLayout.swedish,
        'abcdefghijklmnopqrstuvwxyz'
            'åäö'
      ),
      'Norwegian': (
        FloatingKeyboardLayout.norwegian,
        'abcdefghijklmnopqrstuvwxyz'
            'åæø'
      ),
      'Danish': (
        FloatingKeyboardLayout.danish,
        'abcdefghijklmnopqrstuvwxyz'
            'åæø'
      ),
      'Russian': (
        FloatingKeyboardLayout.russian,
        'абвгдеёжзийклмнопрстуфхцчшщъыьэюяАЁЯ'
      ),
      'Greek': (
        FloatingKeyboardLayout.greek,
        'αβγδεζηθικλμνξοπρσςτυφχψωάέήίόύώΑΩ'
      ),
      'Arabic': (
        FloatingKeyboardLayout.arabic,
        'ابتثجحخدذرزسشصضطظعغفقكلمنهويءأإآؤئةى،'
      ),
      'Hebrew': (FloatingKeyboardLayout.hebrew, 'אבגדהוזחטיכךלמםנןסעפףצץקרשת'),
      'Hindi': (
        FloatingKeyboardLayout.hindi,
        'अआइईउऊऋएऐओऔकखगघङचछजझञटठडढणतथदधनपफबभमयरलवशषसह'
            'ािीुूृेैोौ्ंँः।ॉऑ'
      ),
      'Malayalam': (
        FloatingKeyboardLayout.malayalam,
        'അആഇഈഉഊഋഎഏഐഒഓഔകഖഗഘങചഛജഝഞടഠഡഢണതഥദധനപഫബഭമയരലവശഷസഹളഴറ'
            'ാിീുൂൃെേൈൊോൌൗ്ംഃൺൻർൽൾ'
      ),
    };
    for (final MapEntry(key: name, value: (layout, alphabet))
        in cases.entries) {
      test(name, () {
        final missing = chars(alphabet).toSet().difference(reachable(layout));
        expect(missing, isEmpty, reason: 'cannot type: ${missing.join(' ')}');
      });
    }

    test('multi-character alternates (Hindi conjuncts, Arabic lam-alef)', () {
      expect(
        reachable(FloatingKeyboardLayout.hindi),
        containsAll(['क्ष', 'ज्ञ', 'त्र', 'श्र', 'ड़', 'ढ़']),
      );
      expect(reachable(FloatingKeyboardLayout.arabic), contains('لا'));
    });
  });

  test('every built-in layout has a unique name and locale', () {
    final layouts = FloatingKeyboardLayout.builtIn;
    expect(layouts.first, same(FloatingKeyboardLayout.english));
    expect(layouts.map((l) => l.name).toSet(), hasLength(layouts.length));
    expect(
      layouts.map((l) => l.locale!.languageCode).toSet(),
      hasLength(layouts.length),
    );
  });

  test('caseless scripts have no shift key', () {
    for (final layout in [
      FloatingKeyboardLayout.arabic,
      FloatingKeyboardLayout.hebrew,
    ]) {
      final actions = layout.letters.expand((row) => row).map((k) => k.action);
      expect(actions, isNot(contains(KeyAction.shift)), reason: layout.name);
    }
    final hindiActions = FloatingKeyboardLayout.hindi.letters
        .expand((row) => row)
        .map((k) => k.action);
    expect(hindiActions, contains(KeyAction.shift));
  });

  test('forLocale maps languages, including aliases', () {
    expect(
      FloatingKeyboardLayout.forLocale(const Locale('fr', 'CA')),
      same(FloatingKeyboardLayout.french),
    );
    expect(
      FloatingKeyboardLayout.forLocale(const Locale('fi')),
      same(FloatingKeyboardLayout.swedish),
    );
    expect(
      FloatingKeyboardLayout.forLocale(const Locale('no')),
      same(FloatingKeyboardLayout.norwegian),
    );
    expect(
      FloatingKeyboardLayout.forLocale(const Locale('iw')),
      same(FloatingKeyboardLayout.hebrew),
    );
    expect(
      FloatingKeyboardLayout.forLocale(const Locale('ml')),
      same(FloatingKeyboardLayout.malayalam),
    );
    expect(FloatingKeyboardLayout.forLocale(const Locale('ja')), isNull);
  });

  group('holding a key', () {
    Future<TestGesture> hold(WidgetTester tester, String label) async {
      final gesture = await tester.startGesture(
        tester.getCenter(keyFinder(label)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      return gesture;
    }

    testWidgets('slide to an alternate and release to type it', (
      tester,
    ) async {
      final text = TextEditingController();
      await pumpKeyboardApp(tester, fields: [TextField(controller: text)]);
      await focusField(tester, find.byType(TextField));

      final gesture = await hold(tester, 'e');
      expect(keyFinder('é'), findsOneWidget);
      await gesture.moveTo(tester.getCenter(keyFinder('é')));
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));

      expect(text.text, 'é');
      expect(keyFinder('é'), findsNothing);
    });

    testWidgets('releasing without sliding types the first alternate', (
      tester,
    ) async {
      final text = TextEditingController();
      await pumpKeyboardApp(tester, fields: [TextField(controller: text)]);
      await focusField(tester, find.byType(TextField));

      final gesture = await hold(tester, 'n');
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      expect(text.text, 'ñ');

      // A quick tap still types the key itself.
      await tapKey(tester, 'n');
      expect(text.text, 'ñn');
    });

    testWidgets('alternates follow shift', (tester) async {
      final text = TextEditingController();
      await pumpKeyboardApp(tester, fields: [TextField(controller: text)]);
      await focusField(tester, find.byType(TextField));

      await tapKey(tester, '⇧');
      final gesture = await hold(tester, 'A');
      await gesture.moveTo(tester.getCenter(keyFinder('Ä')));
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      // Shift is released after typing, like a normal key.
      expect(text.text, 'Ä');
      expect(keyFinder('a'), findsOneWidget);
    });
  });

  group('layout from locale', () {
    Future<FlutterFloatingKeyboardController> pumpWithLocale(
      WidgetTester tester,
      Locale locale, {
      required FlutterFloatingKeyboardConfig config,
    }) async {
      final controller = FlutterFloatingKeyboardController()..install();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                const TextField(),
                // Only the keyboard gets the locale, so Material widgets
                // don't need localizations for it.
                Positioned.fill(
                  child: Builder(
                    builder: (context) => Localizations.override(
                      context: context,
                      locale: locale,
                      child: Stack(
                        children: [
                          FlutterFloatingKeyboard(
                            controller: controller,
                            config: config,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      return controller;
    }

    testWidgets('selects the layout for the app locale', (tester) async {
      final controller = await pumpWithLocale(
        tester,
        const Locale('fr'),
        config: FlutterFloatingKeyboardConfig(
          layouts: [
            FloatingKeyboardLayout.english,
            FloatingKeyboardLayout.french,
          ],
        ),
      );
      expect(controller.currentLayout, same(FloatingKeyboardLayout.french));

      await focusField(tester, find.byType(TextField));
      expect(keyFinder('Français'), findsOneWidget);
      expect(keyFinder('a'), findsOneWidget);
    });

    testWidgets('can be turned off', (tester) async {
      final controller = await pumpWithLocale(
        tester,
        const Locale('fr'),
        config: FlutterFloatingKeyboardConfig(
          layouts: [
            FloatingKeyboardLayout.english,
            FloatingKeyboardLayout.french,
          ],
          selectLayoutFromLocale: false,
        ),
      );
      expect(controller.currentLayout, same(FloatingKeyboardLayout.english));
    });
  });

  testWidgets('labels can be translated', (tester) async {
    await pumpKeyboardApp(
      tester,
      fields: [const TextField(textInputAction: TextInputAction.next)],
      overlayConfig: const FlutterFloatingKeyboardConfig(
        labels: FloatingKeyboardLabels(space: 'espace', next: 'suivant'),
      ),
    );
    await focusField(tester, find.byType(TextField));

    expect(keyFinder('espace'), findsOneWidget);
    expect(keyFinder('suivant'), findsOneWidget);
    // Each key is one node, labelled for screen readers.
    final backspace = tester.getSemantics(keyFinder('⌫'));
    expect(backspace.label, 'Backspace');
    expect(backspace.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
  });

  testWidgets('types Malayalam ശ്രീ with the shift layer, or by holding ശ', (
    tester,
  ) async {
    final text = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [TextField(controller: text)],
      overlayConfig: FlutterFloatingKeyboardConfig(
        layouts: [FloatingKeyboardLayout.malayalam],
      ),
    );
    await focusField(tester, find.byType(TextField));

    // ശ is Shift + സ, and the സ key shows ശ as a hint.
    final hint = find.descendant(
      of: find
          .ancestor(
            of: keyFinder('സ'),
            matching: find.byType(Stack),
          )
          .first,
      matching: find.text('ശ'),
    );
    expect(hint, findsOneWidget);

    await tapKey(tester, '⇧');
    // While shifted the key shows ശ itself, without a hint.
    expect(keyFinder('സ'), findsNothing);
    await tapKey(tester, 'ശ');
    for (final key in ['്', 'ര', 'ീ']) {
      await tapKey(tester, key);
    }
    expect(text.text, 'ശ്രീ');

    // Or hold ശ (shifted സ) for the ശ്ര conjunct.
    text.clear();
    await tester.pump();
    await tapKey(tester, '⇧');
    final gesture = await tester.startGesture(
      tester.getCenter(keyFinder('ശ')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
    await tapKey(tester, 'ീ');
    expect(text.text, 'ശ്രീ');
  });

  testWidgets('Latin layouts show no shift hints', (tester) async {
    await pumpKeyboardApp(tester, fields: [const TextField()]);
    await focusField(tester, find.byType(TextField));
    expect(keyFinder('Q'), findsNothing);
    expect(
        FloatingKeyboardLayout.english.letters
            .expand((row) => row)
            .where((k) => k.shiftHint != null),
        isEmpty);
  });

  testWidgets('types Hindi with the shift layer', (tester) async {
    final text = TextEditingController();
    await pumpKeyboardApp(
      tester,
      fields: [TextField(controller: text)],
      overlayConfig: FlutterFloatingKeyboardConfig(
        layouts: [FloatingKeyboardLayout.hindi],
      ),
    );
    await focusField(tester, find.byType(TextField));

    // नमस्ते: न म स ् त े
    for (final key in ['न', 'म', 'स', '्', 'त', 'े']) {
      await tapKey(tester, key);
    }
    expect(text.text, 'नमस्ते');

    await tapKey(tester, '⇧');
    await tapKey(tester, 'आ');
    expect(text.text, 'नमस्तेआ');
  });
}
