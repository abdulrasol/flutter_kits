import 'dart:math';
import 'dart:ui' show clampDouble;

import 'package:material_ui/material_ui.dart';

import 'floating_controls.dart';

/// Shows [builder] in a floating panel that rises from the bottom.
///
/// The panel moves up with the keyboard, and scrolls when its content is taller
/// than the screen. Pulling it down from anywhere closes it, once the content
/// is scrolled to its top.
Future<T?> showFloatingSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  // The panel follows the finger itself, as this would stop at a list.
  enableDrag: false,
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
    child: _PullToClose(child: Builder(builder: builder)),
  ),
);

class _PullToClose extends StatefulWidget {
  const _PullToClose({required this.child});

  final Widget child;

  @override
  State<_PullToClose> createState() => _PullToCloseState();
}

class _PullToCloseState extends State<_PullToClose>
    with SingleTickerProviderStateMixin {
  /// In logical pixels a second.
  static const _flingSpeed = 600.0;

  /// The part of the panel's height to pull before letting go closes it.
  static const _closeAt = 0.3;

  /// How far the panel is pulled down, in logical pixels.
  late final AnimationController _pull = AnimationController.unbounded(
    vsync: this,
  );
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _pull.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    _pull.stop();
    // Catches content that is still moving.
    _scroll.jumpTo(_scroll.offset);
  }

  void _update(DragUpdateDetails details) {
    // As if the panel and its content were one: where it stands is positive
    // while the panel is pulled down, and negative while its content is
    // scrolled up.
    final at = _pull.value - _scroll.offset + details.delta.dy;
    _pull.value = max(0, at);
    _scroll.jumpTo(clampDouble(-at, 0, _scroll.position.maxScrollExtent));
  }

  void _end(DragEndDetails details) {
    final speed = details.velocity.pixelsPerSecond.dy;
    if (_pull.value <= 0) {
      if (_scroll.position case final ScrollPositionWithSingleContext at) {
        at.goBallistic(-speed);
      }
      return;
    }
    final height = context.size!.height;
    if (speed > _flingSpeed ||
        (speed > -_flingSpeed && _pull.value > height * _closeAt)) {
      Navigator.of(context).maybePop();
    } else {
      _return();
    }
  }

  void _return() {
    if (_pull.value <= 0) return;
    _pull.animateTo(
      0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pull,
    builder: (_, child) =>
        Transform.translate(offset: Offset(0, _pull.value), child: child),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onVerticalDragStart: _start,
      onVerticalDragUpdate: _update,
      onVerticalDragEnd: _end,
      onVerticalDragCancel: _return,
      child: FloatingSurface(
        radius: 34,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Grip(),
            Flexible(
              child: ScrollConfiguration(
                // Fingers move the content through _update. A mouse wheel still
                // scrolls it directly.
                behavior: ScrollConfiguration.of(context)
                    .copyWith(dragDevices: const {}),
                child: SingleChildScrollView(
                  controller: _scroll,
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The short bar that shows the panel can be pulled.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 5,
    margin: const EdgeInsets.only(top: 10),
    decoration: ShapeDecoration(
      color: Theme.of(context).colorScheme.onSurfaceVariant
          .withValues(alpha: 0.4),
      shape: const StadiumBorder(),
    ),
  );
}
