import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// An analog clock that also picks: tap or drag to set the hour or the minute,
/// whichever [pickingMinute] says. The hands glide to each new time, and cast
/// shadows away from the mouse, as if it were the light. The selected hand
/// floats above the face and is drawn towards the mouse, as if by gravity.
class InputClockDial extends StatefulWidget {
  final TimeOfDay? time;
  final bool pickingMinute;

  /// An hour (1–12) or a minute (0–59), depending on [pickingMinute].
  final ValueChanged<int> onPicked;

  /// The tap or drag ended.
  final VoidCallback onPickEnd;
  final double size;

  const InputClockDial(
      {super.key,
      required this.time,
      required this.pickingMinute,
      required this.onPicked,
      required this.onPickEnd,
      this.size = 176});

  @override
  State<InputClockDial> createState() => _InputClockDialState();
}

class _InputClockDialState extends State<InputClockDial> {
  // Hand positions in turns. They accumulate, so 59 → 0 moves one step
  // forward instead of spinning all the way back.
  double _hour = 0;
  double _minute = 0;

  /// The mouse over the clock, from its top-left; null while it's elsewhere.
  final _light = ValueNotifier<Offset?>(null);

  @override
  void initState() {
    super.initState();
    _aim();
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(InputClockDial old) {
    super.didUpdateWidget(old);
    _aim();
  }

  void _aim() {
    final t = widget.time;
    if (t == null) return;
    _hour = _nearest(_hour, (t.hour % 12 + t.minute / 60) / 12);
    _minute = _nearest(_minute, t.minute / 60);
  }

  double _nearest(double from, double to) {
    final delta = (to - from) % 1;
    return from + (delta > 0.5 ? delta - 1 : delta);
  }

  void _pick(Offset at) {
    final v = at - Offset(widget.size / 2, widget.size / 2);
    // 0 at twelve o'clock, growing clockwise.
    final turns = (math.atan2(v.dx, -v.dy) / (2 * math.pi)) % 1;
    if (widget.pickingMinute) {
      widget.onPicked((turns * 60).round() % 60);
    } else {
      final hour = (turns * 12).round() % 12;
      widget.onPicked(hour == 0 ? 12 : hour);
    }
  }

  Widget _animated(double turns, Widget Function(double) builder) =>
      TweenAnimationBuilder<double>(
        tween: Tween(end: turns),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        builder: (_, value, __) => builder(value),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (e) => _light.value = e.localPosition,
      onExit: (_) => _light.value = null,
      // Both drag directions are claimed so a scrolling form doesn't take them.
      child: GestureDetector(
        onTapUp: (d) {
          _pick(d.localPosition);
          widget.onPickEnd();
        },
        onVerticalDragStart: (d) => _pick(d.localPosition),
        onVerticalDragUpdate: (d) => _pick(d.localPosition),
        onVerticalDragEnd: (_) => widget.onPickEnd(),
        onHorizontalDragStart: (d) => _pick(d.localPosition),
        onHorizontalDragUpdate: (d) => _pick(d.localPosition),
        onHorizontalDragEnd: (_) => widget.onPickEnd(),
        child: _animated(
          _hour,
          // 0 selects the hour hand, 1 the minute hand.
          (hour) => TweenAnimationBuilder<double>(
            tween: Tween(end: widget.pickingMinute ? 1 : 0),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (_, lift, __) => ValueListenableBuilder<Offset?>(
              valueListenable: _light,
              // Retargeting on every move makes the hand trail the mouse
              // and settle softly.
              builder: (_, mouse, __) => TweenAnimationBuilder<Offset>(
                tween: Tween(end: _pull(mouse)),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutBack,
                builder: (_, pull, __) => TweenAnimationBuilder<double>(
                  // Hands lift only while the mouse is over the clock.
                  tween: Tween(end: mouse == null ? 0 : 1),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  builder: (_, hover, __) => _animated(
                    _minute,
                    (minute) => CustomPaint(
                      size: Size.square(widget.size),
                      painter: _DialPainter(
                        hour: hour,
                        minute: minute,
                        hasTime: widget.time != null,
                        pickingMinute: widget.pickingMinute,
                        light: mouse,
                        pull: pull,
                        lift: lift,
                        hover: hover,
                        style: theme.textTheme.labelLarge ?? const TextStyle(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How far the floating hand's tip is drawn towards the mouse: strongest
  /// from the rim outwards, nothing at the very centre.
  Offset _pull(Offset? mouse) {
    if (mouse == null) return Offset.zero;
    final towards = mouse - Offset(widget.size / 2, widget.size / 2);
    final distance = towards.distance;
    if (distance == 0) return Offset.zero;
    return towards /
        distance *
        (7 * math.min(1.0, distance / (widget.size / 2)));
  }
}

/// The look of the iOS clock face: white, inside a dark round border.
class _DialPainter extends CustomPainter {
  static const _ink = Color(0xFF1C1C1E);
  static const _faintTick = Color(0xFFB4B4B8);
  static const _accent = Color(0xFFF2A33C);

  final double hour;
  final double minute;
  final bool hasTime;
  final bool pickingMinute;
  final Offset? light;
  final Offset pull;
  final double lift;
  final double hover;
  final TextStyle style;

  _DialPainter({
    required this.hour,
    required this.minute,
    required this.hasTime,
    required this.pickingMinute,
    required this.light,
    required this.pull,
    required this.lift,
    required this.hover,
    required this.style,
  });

  Offset _at(Offset center, double turns, double length) =>
      center +
      Offset(math.sin(turns * 2 * math.pi), -math.cos(turns * 2 * math.pi)) *
          length;

  /// A thin stem out of the centre, then the thick rounded blade.
  void _hand(Canvas canvas, Offset center, double turns, double length,
      double width, Paint paint, Offset bend) {
    final neck = _at(center, turns, length * 0.2) + bend * 0.2;
    canvas.drawLine(center, neck, paint..strokeWidth = width * 0.4);
    canvas.drawLine(
        neck, _at(center, turns, length) + bend, paint..strokeWidth = width);
  }

  Offset _shadowDirection(Offset center, double radius) {
    final at = light;
    if (at == null) return const Offset(0.5, 0.8);
    final away = center - at;
    final distance = away.distance;
    if (distance == 0) return Offset.zero;
    return away / distance * math.min(1.0, distance / radius);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;
    canvas.drawCircle(center, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _ink,
    );

    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      canvas.drawLine(
        _at(center, i / 60, radius - 3),
        _at(center, i / 60, radius - 8),
        Paint()
          ..color = major ? _ink : _faintTick
          ..strokeWidth = major ? 1.8 : 1.2,
      );
    }
    for (var i = 0; i < 12; i++) {
      final value = pickingMinute ? i * 5 : (i == 0 ? 12 : i);
      final text = TextPainter(
        text: TextSpan(
          text: pickingMinute ? '$value'.padLeft(2, '0') : '$value',
          style: style.copyWith(
              color: _ink,
              fontSize: radius * (pickingMinute ? 0.14 : 0.17),
              fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
          canvas,
          _at(center, i / 12, radius * 0.76) -
              Offset(text.width / 2, text.height / 2));
      text.dispose();
    }

    if (hasTime) {
      final direction = _shadowDirection(center, radius);
      // [selected] runs from 0 to 1 and makes the hand larger. Under the
      // mouse the selected hand also floats: higher (a longer, softer
      // shadow) and bent towards it.
      void hand(double turns, double length, double width, double selected) {
        final floating = selected * hover;
        final height = 3 + 8 * math.max(0.0, floating);
        final thickness = width * (1 + 0.6 * selected);
        final bend = pull * floating;
        _hand(
          canvas,
          center + direction * height.toDouble(),
          turns,
          length,
          thickness,
          Paint()
            ..color = Colors.black.withValues(alpha: 0.25)
            ..strokeCap = StrokeCap.round
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, height * 0.4),
          bend,
        );
        _hand(
          canvas,
          center,
          turns,
          length,
          thickness,
          Paint()
            ..color = _ink
            ..strokeCap = StrokeCap.round,
          bend,
        );
      }

      void hourHand() => hand(hour, radius * 0.52, radius * 0.085, 1 - lift);
      void minuteHand() => hand(minute, radius * 0.88, radius * 0.065, lift);
      // The floating hand is drawn last, above the other.
      if (pickingMinute) {
        hourHand();
        minuteHand();
      } else {
        minuteHand();
        hourHand();
      }
    }
    canvas.drawCircle(center, radius * 0.07, Paint()..color = _ink);
    canvas.drawCircle(center, radius * 0.045, Paint()..color = _accent);
    canvas.drawCircle(center, radius * 0.018, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      hour != old.hour ||
      minute != old.minute ||
      hasTime != old.hasTime ||
      pickingMinute != old.pickingMinute ||
      light != old.light ||
      pull != old.pull ||
      lift != old.lift ||
      hover != old.hover ||
      style != old.style;
}
