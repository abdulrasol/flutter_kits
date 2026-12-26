import 'package:floating_kit/floating_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = <FloatingTab>[
  (icon: Icons.photo, activeIcon: Icons.photo, label: 'Photos'),
  (icon: Icons.people, activeIcon: Icons.people, label: 'People'),
];

void main() {
  for (final style in FloatingStyle.values) {
    Future<void> show(WidgetTester tester, Widget body, {Widget? bar}) =>
        tester.pumpWidget(
          MaterialApp(
            builder: (context, child) =>
                FloatingStyleScope(style: style, child: child!),
            home: Scaffold(
              extendBody: true,
              body: Center(child: body),
              bottomNavigationBar: bar,
            ),
          ),
        );

    group(style.name, () {
      testWidgets('tab bar reports the tapped tab', (tester) async {
        int? tapped;
        await show(
          tester,
          const SizedBox(),
          bar: FloatingTabBar(
            tabs: _tabs,
            selected: 0,
            onSelected: (index) => tapped = index,
          ),
        );
        await tester.tap(find.text('People').first);
        await tester.pumpAndSettle();
        expect(tapped, 1);
      });

      testWidgets('round button is labelled and tappable', (tester) async {
        var taps = 0;
        await show(
          tester,
          FloatingRoundButton(
            icon: Icons.info,
            label: 'Info',
            onPressed: () => taps++,
          ),
        );
        expect(find.bySemanticsLabel('Info'), findsOneWidget);
        await tester.tap(find.byType(FloatingRoundButton));
        await tester.pumpAndSettle();
        expect(taps, 1);
      });

      testWidgets('sheet opens and returns a value', (tester) async {
        String? result;
        await show(
          tester,
          Builder(
            builder: (context) => Pressable(
              onTap: () async => result = await showFloatingSheet<String>(
                context,
                builder: (context) => Pressable(
                  onTap: () => Navigator.of(context).pop('done'),
                  child: const Text('Close'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(result, 'done');
      });
    });
  }

  testWidgets('glass is used outside a scope', (tester) async {
    late FloatingStyle style;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          style = FloatingStyleScope.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(style, FloatingStyle.glass);
  });
}
