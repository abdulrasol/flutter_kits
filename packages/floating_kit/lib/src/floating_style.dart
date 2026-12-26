import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// How floating controls are drawn.
enum FloatingStyle {
  /// Liquid Glass, in the manner of iOS 26 and later.
  glass,

  /// Opaque, for people who prefer it and for slower phones.
  clean,
}

/// Sets the [FloatingStyle] of every floating control below it.
///
/// Put it in `MaterialApp.builder`, so that sheets and other routes are below
/// it too.
class FloatingStyleScope extends StatelessWidget {
  /// Applies [style] to the controls in [child].
  const FloatingStyleScope({
    super.key,
    required this.style,
    required this.child,
  });

  /// The style to use.
  final FloatingStyle style;

  /// The part of the app that uses it, usually all of it.
  final Widget child;

  /// The style around [context], or [FloatingStyle.glass] outside a scope.
  static FloatingStyle of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_InheritedFloatingStyle>()
          ?.style ??
      FloatingStyle.glass;

  @override
  Widget build(BuildContext context) => _InheritedFloatingStyle(
    style: style,
    child: LiquidGlassWidgets.wrap(
      // Lowers glass detail by itself on phones that cannot keep up.
      adaptiveQuality: true,
      brightnessResolver: Theme.maybeBrightnessOf,
      child: child,
    ),
  );
}

class _InheritedFloatingStyle extends InheritedWidget {
  const _InheritedFloatingStyle({required this.style, required super.child});

  final FloatingStyle style;

  @override
  bool updateShouldNotify(_InheritedFloatingStyle oldWidget) =>
      style != oldWidget.style;
}
