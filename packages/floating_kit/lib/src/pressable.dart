import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A tap target that sinks slightly under the finger instead of rippling.
class Pressable extends StatefulWidget {
  /// Makes [child] tappable.
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
  });

  /// Called on tap.
  final VoidCallback onTap;

  /// What is shown.
  final Widget child;

  /// Read aloud in place of the text inside [child].
  final String? label;

  /// Tells screen readers whether this is the current choice.
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _setDown(bool value) => setState(() => _down = value);

  void _tap() {
    HapticFeedback.selectionClick();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: _tap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => _setDown(true),
        onTapUp: (_) => _setDown(false),
        onTapCancel: () => _setDown(false),
        onTap: _tap,
        child: AnimatedScale(
          scale: _down && !still ? 0.95 : 1,
          duration: Duration(milliseconds: _down ? 90 : 260),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: widget.child,
        ),
      ),
    );
  }
}
