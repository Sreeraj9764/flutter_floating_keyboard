import 'package:flutter/material.dart';
import 'package:flutter_floating_keyboard/flutter_floating_keyboard.dart';
import 'package:flutter_floating_keyboard_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

Finder keyFinder(String label) => find.descendant(
      of: find.byType(FlutterFloatingKeyboard),
      matching: find.text(label),
    );

Finder field(String label) => find.widgetWithText(TextField, label);

/// Scrolls the fields list to [label] and focuses that field.
Future<void> focus(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    field(label),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  // Bring the field near the top, clear of the keyboard, before tapping.
  await Scrollable.ensureVisible(tester.element(field(label)), alignment: 0.1);
  await tester.pump();
  await tester.tap(field(label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Scrolls back to the status card and checks it shows [text].
Future<void> expectStatus(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    -200,
    scrollable: find.byType(Scrollable).first,
  );
  expect(find.text(text), findsOneWidget);
}

void main() {
  testWidgets('number fields open the number pad', (tester) async {
    await tester.pumpWidget(const PlaygroundApp());

    await focus(tester, 'Amount');
    expect(keyFinder('.'), findsOneWidget);
    expect(keyFinder('q'), findsNothing);
    await expectStatus(tester, 'pad: 123');

    await focus(tester, 'Phone');
    expect(keyFinder('#'), findsOneWidget);
    await expectStatus(tester, 'pad: Phone');
  });

  testWidgets('settings change the keyboard live', (tester) async {
    await tester.pumpWidget(const PlaygroundApp());

    // On a narrow screen the settings are in the end drawer.
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    final drawerList = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Number pad'),
      200,
      scrollable: drawerList,
    );
    await tester.tap(find.text('Number pad'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Drawer))).pop();
    await tester.pumpAndSettle();

    // Without the number pad, number fields get the numbers row.
    await focus(tester, 'Amount');
    expect(keyFinder('#+='), findsOneWidget);
    await expectStatus(tester, 'pad: none');
  });

  testWidgets('copy config shows the non-default options', (tester) async {
    await tester.pumpWidget(const PlaygroundApp());
    await tester.tap(find.byTooltip('Copy config'));
    await tester.pumpAndSettle();

    final code = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(code.data, contains('FlutterFloatingKeyboardConfig('));
    expect(code.data, contains('FloatingKeyboardLayout.malayalam'));
    expect(code.data, contains('brightness: Theme.of(context).brightness'));
    expect(code.data, isNot(contains('keyHeight')));
  });

  testWidgets('wide screens show the settings beside the fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlaygroundApp());

    expect(find.byTooltip('Settings'), findsNothing);
    expect(find.text('Floating keyboard'), findsOneWidget);
  });
}
