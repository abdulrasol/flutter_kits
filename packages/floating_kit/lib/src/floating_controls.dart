import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'floating_style.dart';
import 'pressable.dart';

/// One tab of a [FloatingTabBar].
typedef FloatingTab = ({IconData icon, IconData activeIcon, String label});

/// Space a scrolling page leaves at its end so the tab bar covers nothing.
double floatingTabBarClearance(BuildContext context) =>
    MediaQuery.viewPaddingOf(context).bottom + 110;

/// A floating panel, for sheets and pills.
class FloatingSurface extends StatelessWidget {
  /// Creates a panel around [child].
  const FloatingSurface({
    super.key,
    required this.child,
    required this.radius,
    this.padding = EdgeInsets.zero,
  });

  /// What the panel holds.
  final Widget child;

  /// Corner radius.
  final double radius;

  /// Space between the edge and [child].
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (FloatingStyleScope.of(context) == FloatingStyle.glass) {
      return GlassContainer(
        useOwnLayer: true,
        settings: _tinted(context, 0.8),
        shape: LiquidRoundedSuperellipse(borderRadius: radius),
        padding: padding,
        child: child,
      );
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        shadows: _shadows,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Standard glass with enough of the background colour in it that text stays
/// readable over a bright or busy photo.
LiquidGlassSettings _tinted(BuildContext context, double opacity) =>
    LiquidGlassSettings.ios27(context).copyWith(
      glassColor: Theme.of(context).colorScheme.surface
          .withValues(alpha: opacity),
    );

const _shadows = [
  BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
];

/// A round floating button.
class FloatingRoundButton extends StatelessWidget {
  /// Creates a round button.
  const FloatingRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  /// The icon to show.
  final IconData icon;

  /// Read aloud by screen readers.
  final String label;

  /// Called on tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (FloatingStyleScope.of(context) == FloatingStyle.glass) {
      return GlassIconButton(
        icon: Icon(icon),
        iconColor: scheme.onSurface,
        size: 48,
        iconSize: 22,
        useOwnLayer: true,
        semanticLabel: label,
        onPressed: onPressed,
      );
    }
    return Pressable(
      label: label,
      onTap: onPressed,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          shape: BoxShape.circle,
          boxShadow: _shadows,
        ),
        child: Icon(icon, size: 22, color: scheme.onSurface),
      ),
    );
  }
}

/// A row of choices with a sliding highlight.
class FloatingSegments extends StatelessWidget {
  /// Creates a row of choices.
  const FloatingSegments({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  /// The choices, already localized.
  final List<String> labels;

  /// Index of the current choice.
  final int selected;

  /// Called with the index of the tapped choice.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium!.copyWith(fontSize: 14);
    return GlassSegmentedControl(
      height: 44,
      segments: [for (final label in labels) GlassSegment(label: label)],
      selectedIndex: selected,
      onSegmentSelected: onSelected,
      quality: FloatingStyleScope.of(context) == FloatingStyle.glass
          ? null
          : GlassQuality.minimal,
      backgroundColor: theme.colorScheme.surfaceContainerHigh,
      selectedTextStyle: style,
      unselectedTextStyle: style.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// The floating bar that switches between the main tabs.
class FloatingTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const FloatingTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  /// The tabs, two to five.
  final List<FloatingTab> tabs;

  /// Index of the open tab.
  final int selected;

  /// Called with the index of the tapped tab.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (FloatingStyleScope.of(context) == FloatingStyle.glass) {
      return GlassTabBar.bottom(
        selectedIndex: selected,
        onTabSelected: onSelected,
        settings: _tinted(context, 0.45),
        selectedIconColor: scheme.primary,
        selectedLabelColor: scheme.primary,
        unselectedIconColor: scheme.onSurface,
        unselectedLabelColor: scheme.onSurface,
        textStyle: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
        ),
        tabs: [
          for (final tab in tabs)
            GlassTab(
              icon: Icon(tab.icon),
              activeIcon: Icon(tab.activeIcon),
              label: tab.label,
            ),
        ],
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 21),
        child: FloatingSurface(
          radius: 32,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (final (index, tab) in tabs.indexed)
                Expanded(
                  child: _CleanTab(
                    tab: tab,
                    selected: index == selected,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CleanTab extends StatelessWidget {
  const _CleanTab({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final FloatingTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.onPrimary : scheme.onSurface;
    return Pressable(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        height: 52,
        decoration: ShapeDecoration(
          color: selected ? scheme.primary : scheme.primary.withAlpha(0),
          shape: const StadiumBorder(),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? tab.activeIcon : tab.icon, size: 22, color: color),
            Text(
              tab.label,
              maxLines: 1,
              style: TextStyle(fontSize: 11, height: 1.4, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [builder] in a floating panel that rises from the bottom.
///
/// The panel moves up with the keyboard, and scrolls when its content is taller
/// than the screen.
Future<T?> showFloatingSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  builder: (context) => Padding(
    padding: EdgeInsets.fromLTRB(
      12,
      12 + MediaQuery.viewPaddingOf(context).top,
      12,
      12 +
          MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.viewPaddingOf(context).bottom,
    ),
    child: FloatingSurface(
      radius: 34,
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(child: builder(context)),
    ),
  ),
);
