import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inputs_kit/inputs_kit.dart';

void main() {
  Future<List<List<String>>> pump(
    WidgetTester tester, {
    bool accept = true,
    bool fail = false,
    Map<String, String> choices = const {},
    String allow = r'[0-9.]',
    TextInputType keyboardType = TextInputType.number,
  }) async {
    final saved = <List<String>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: InputInlineEdit(
              icon: Icons.monitor_weight_outlined,
              tooltip: 'Edit',
              label: 'Weight',
              unit: 'kg',
              choices: choices,
              fields: [
                InputInlineField(
                  initial: '70',
                  allow: RegExp(allow),
                  keyboardType: keyboardType,
                ),
              ],
              onSave: (v) async {
                saved.add(v);
                if (fail && saved.length == 1) throw StateError('offline');
                return accept;
              },
              child: const Text('capsule'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('capsule'));
    await tester.pumpAndSettle();
    return saved;
  }

  testWidgets('saves a new number with the check button', (tester) async {
    final saved = await pump(tester);
    await tester.enterText(find.byType(TextField), '82.5');
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(saved, [
      ['82.5'],
    ]);
    expect(find.text('capsule'), findsOneWidget);
  });

  testWidgets('saves free text with Enter', (tester) async {
    final saved = await pump(
      tester,
      allow: r'.',
      keyboardType: TextInputType.text,
    );
    await tester.enterText(find.byType(TextField), ' hello ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(saved, [
      ['hello'],
    ]);
  });

  testWidgets('unchanged value closes without saving', (tester) async {
    final saved = await pump(tester);
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(find.text('capsule'), findsOneWidget);
  });

  testWidgets('close button and Escape discard', (tester) async {
    final saved = await pump(tester);
    await tester.enterText(find.byType(TextField), '99');
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('capsule'), findsOneWidget);

    await tester.tap(find.text('capsule'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('capsule'), findsOneWidget);
    expect(saved, isEmpty);
  });

  testWidgets('a refused value keeps the editor open', (tester) async {
    final saved = await pump(tester, accept: false);
    await tester.enterText(find.byType(TextField), '1.2.3');
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(saved, hasLength(1));
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('a save that throws can be tried again', (tester) async {
    final saved = await pump(tester, fail: true);
    await tester.enterText(find.byType(TextField), '82');
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isStateError);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(saved, hasLength(2));
    expect(find.text('capsule'), findsOneWidget);
  });

  testWidgets('picking a choice saves it', (tester) async {
    final saved = await pump(tester, choices: const {'a': 'Alpha'});
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    expect(saved, [
      ['a'],
    ]);
  });
}
