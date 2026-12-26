import 'package:flutter/foundation.dart';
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
    this.onGlassDetail,
    required this.child,
  });

  /// The style to use.
  final FloatingStyle style;

  /// Called with the new level of detail, such as "standard", when the glass
  /// adjusts itself to the speed of the phone. For measuring.
  final ValueChanged<String>? onGlassDetail;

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
      adaptiveConfig: GlassAdaptiveScopeConfig(
        // The full detail costs more than one frame on many Android phones, and
        // the scope only notices after a few seconds of stutter.
        maxQuality: defaultTargetPlatform == TargetPlatform.android
            ? GlassQuality.standard
            : GlassQuality.premium,
        // Otherwise it is content with 60 frames a second on faster screens.
        adaptToDisplayRefreshRate: true,
        frostStep: true,
        onQualityChanged: (_, to) => onGlassDetail?.call(to.name),
      ),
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
