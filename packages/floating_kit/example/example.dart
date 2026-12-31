import 'package:floating_kit/floating_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

/// Two tabs, and a button that switches the style.
class ExampleApp extends StatefulWidget {
  /// Creates the example.
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  int _tab = 0;
  FloatingStyle _style = FloatingStyle.glass;

  @override
  Widget build(BuildContext context) => MaterialApp(
    builder: (context, child) =>
        FloatingStyleScope(style: _style, child: child!),
    home: Scaffold(
      extendBody: true,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FloatingSegments(
            labels: const ['Glass', 'Clean'],
            selected: _style.index,
            onSelected: (index) =>
                setState(() => _style = FloatingStyle.values[index]),
          ),
        ),
      ),
      bottomNavigationBar: FloatingTabBar(
        selected: _tab,
        onSelected: (index) => setState(() => _tab = index),
        tabs: const [
          (
            icon: Icons.photo_outlined,
            activeIcon: Icons.photo,
            label: 'Photos',
          ),
          (
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            label: 'People',
          ),
        ],
      ),
    ),
  );
}
