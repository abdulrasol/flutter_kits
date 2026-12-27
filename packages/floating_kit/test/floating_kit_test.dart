import 'dart:ui' show PointerDeviceKind;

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

      testWidgets('a panel can look like the round buttons', (tester) async {
        await show(
          tester,
          const FloatingSurface(radius: 20, tint: 0, child: Text('Today')),
        );
        expect(find.text('Today'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a lone button is an item of its own', (tester) async {
        await show(
          tester,
          Pressable(
            label: 'Cup',
            onTap: () {},
            child: const SizedBox.square(dimension: 48),
          ),
        );
        expect(
          tester.getSize(find.bySemanticsLabel('Cup')),
          const Size.square(48),
        );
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

      Future<void> openRows(WidgetTester tester, int rows) async {
        await show(
          tester,
          Builder(
            builder: (context) => Pressable(
              onTap: () => showFloatingSheet<void>(
                context,
                builder: (_) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < rows; i++)
                      SizedBox(height: 60, child: Text('Row $i')),
                  ],
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
      }

      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        testWidgets('pulling a sheet down closes it, by ${kind.name}', (
          tester,
        ) async {
          await openRows(tester, 4);
          await tester.timedDragFrom(
            tester.getCenter(find.text('Row 1')),
            const Offset(0, 40),
            const Duration(seconds: 1),
          );
          await tester.pumpAndSettle();
          expect(find.text('Row 1'), findsOneWidget);
          await tester.drag(
            find.text('Row 1'),
            const Offset(0, 200),
            kind: kind,
          );
          await tester.pumpAndSettle();
          expect(find.text('Row 1'), findsNothing);
        });
      }

      testWidgets('a quick flick is enough', (tester) async {
        await openRows(tester, 4);
        await tester.fling(find.text('Row 1'), const Offset(0, 60), 1200);
        await tester.pumpAndSettle();
        expect(find.text('Row 1'), findsNothing);
      });

      testWidgets('a tall sheet scrolls first, and closes from its top', (
        tester,
      ) async {
        await openRows(tester, 40);
        final top = tester.getTopLeft(find.text('Row 0')).dy;
        await tester.dragFrom(const Offset(400, 400), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text('Row 0')).dy, lessThan(top - 200));
        await tester.dragFrom(const Offset(400, 200), const Offset(0, 200));
        await tester.pumpAndSettle();
        expect(find.text('Row 0'), findsOneWidget);
        // The rest of the way to the top, and on.
        await tester.dragFrom(const Offset(400, 100), const Offset(0, 480));
        await tester.pumpAndSettle();
        expect(find.text('Row 0'), findsNothing);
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
