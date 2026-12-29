import 'package:material_ui/material_ui.dart';

/// Breakpoints for the responsive layout system.
abstract final class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 1024;
}

/// Builds different layouts based on screen width.
///
/// Usage:
/// ```dart
/// ResponsiveBuilder(
///   mobile: (context) => MobileLayout(),
///   tablet: (context) => TabletLayout(),
///   desktop: (context) => DesktopLayout(),
/// )
/// ```
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context) mobile;
  final Widget Function(BuildContext context)? tablet;
  final Widget Function(BuildContext context)? desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= Breakpoints.tablet) {
          return (desktop ?? tablet ?? mobile)(context);
        }
        if (constraints.maxWidth >= Breakpoints.mobile) {
          return (tablet ?? mobile)(context);
        }
        return mobile(context);
      },
    );
  }

  /// Returns true if the current screen width is mobile.
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < Breakpoints.mobile;

  /// Returns true if the current screen width is tablet.
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= Breakpoints.mobile && width < Breakpoints.tablet;
  }

  /// Returns true if the current screen width is desktop.
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
}
