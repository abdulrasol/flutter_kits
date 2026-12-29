import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';

/// One box of an [InputInlineEdit].
class InputInlineField {
  final String initial;
  final String? hint;
  final TextInputType keyboardType;

  /// Characters that may be typed.
  final RegExp allow;
  final double width;

  const InputInlineField({
    required this.initial,
    required this.allow,
    this.hint,
    this.keyboardType = TextInputType.number,
    this.width = 56,
  });
}

/// A capsule that turns into its own editor where it stands: text boxes
/// ([fields]) saved with ✓ or Enter, or [choices] saved by picking one.
/// ✕ or Escape leaves things as they were.
class InputInlineEdit extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final IconData icon;
  final String tooltip;

  /// Names the value while editing, and its unit.
  final String? label;
  final String? unit;
  final List<InputInlineField> fields;

  /// Stored value → label. When set, [fields] is ignored.
  final Map<String, String> choices;
  final String? selected;

  /// Receives one text per field, or the picked choice. False keeps the
  /// editor open and marks it as invalid.
  final Future<bool> Function(List<String> values) onSave;

  const InputInlineEdit({
    super.key,
    required this.child,
    required this.icon,
    required this.tooltip,
    required this.onSave,
    this.label,
    this.unit,
    this.enabled = true,
    this.fields = const [],
    this.choices = const {},
    this.selected,
  });

  @override
  State<InputInlineEdit> createState() => _InputInlineEditState();
}

class _InputInlineEditState extends State<InputInlineEdit> {
  List<TextEditingController>? _controllers;
  bool _editing = false;
  bool _saving = false;
  bool _invalid = false;

  void _open() => setState(() {
    _controllers = [
      for (final f in widget.fields) TextEditingController(text: f.initial),
    ];
    _invalid = false;
    _editing = true;
  });

  void _close() {
    final old = _controllers;
    setState(() {
      _editing = false;
      _controllers = null;
    });
    // After the fields using them have left the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in old ?? const <TextEditingController>[]) {
        c.dispose();
      }
    });
  }

  Future<void> _save(List<String> values) async {
    if (_saving) return;
    setState(() => _saving = true);
    var ok = false;
    try {
      ok = await widget.onSave(values);
    } catch (error, stack) {
      // A save that throws counts as refused, so it can be tried again.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'inputs_kit',
          context: ErrorDescription('while saving an InputInlineEdit'),
        ),
      );
    }
    if (!mounted) return;
    _saving = false;
    if (ok) {
      _close();
    } else {
      setState(() => _invalid = true);
    }
  }

  void _submit() {
    final values = [for (final c in _controllers!) c.text.trim()];
    final unchanged = [
      for (var i = 0; i < values.length; i++)
        values[i] == widget.fields[i].initial,
    ].every((same) => same);
    // Leaving a value as it was must not record it again.
    if (unchanged) {
      _close();
    } else {
      _save(values);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers ?? const <TextEditingController>[]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    // The capsule glides to the editor's size and back.
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.centerStart,
      clipBehavior: Clip.none,
      child: _content(context),
    );
  }

  Widget _content(BuildContext context) {
    if (!_editing) {
      return Tooltip(
        message: widget.tooltip,
        child: InkWell(
          borderRadius: AppRadius.pillAll,
          onTap: _open,
          child: widget.child,
        ),
      );
    }
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final accent = _invalid ? cs.error : cs.primary;

    Widget action(
      IconData icon,
      VoidCallback onTap, {
      required Color fill,
      required Color ink,
    }) => Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
      child: Material(
        color: fill,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Icon(icon, size: 16, color: ink),
          ),
        ),
      ),
    );

    Widget box(int i, InputInlineField field) => Container(
      width: field.width,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      // No InputDecorator: its own padding and baseline rules sit the text
      // low. A bare field is one line tall, so the box centers it exactly.
      child: Stack(
        alignment: Alignment.center,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controllers![i],
            builder: (context, value, _) => value.text.isEmpty
                ? Text(
                    field.hint ?? '—',
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  )
                : const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: TextField(
              controller: _controllers![i],
              autofocus: i == 0,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              keyboardType: field.keyboardType,
              inputFormatters: [FilteringTextInputFormatter.allow(field.allow)],
              cursorColor: accent,
              style: tt.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
                leadingDistribution: TextLeadingDistribution.even,
              ),
              onSubmitted: (_) => _submit(),
              decoration: null,
            ),
          ),
        ],
      ),
    );

    final editor = Material(
      color: Color.alphaBlend(accent.withValues(alpha: 0.10), cs.surface),
      elevation: 3,
      shadowColor: accent.withValues(alpha: 0.35),
      shape: StadiumBorder(side: BorderSide(color: accent, width: 1.5)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.xxs,
          AppSpacing.xs,
          AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 16, color: accent),
            const SizedBox(width: AppSpacing.sm),
            if (widget.label != null) ...[
              Text(
                widget.label!,
                style: tt.labelMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            for (final choice in widget.choices.entries)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Material(
                  color: choice.key == widget.selected ? accent : cs.surface,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => _save([choice.key]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        choice.value,
                        style: tt.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: choice.key == widget.selected
                              ? cs.onPrimary
                              : cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.choices.isEmpty) ...[
              // Numbers and phone numbers read left to right.
              Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                children: [
                  for (final (i, field) in widget.fields.indexed) ...[
                    if (i > 0) Text(' / ', style: tt.titleSmall),
                    box(i, field),
                  ],
                  if (widget.unit != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      widget.unit!,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: AppSpacing.xxs),
              action(
                Icons.check_rounded,
                _submit,
                fill: accent,
                ink: _invalid ? cs.onError : cs.onPrimary,
              ),
            ],
            action(
              Icons.close_rounded,
              _close,
              fill: cs.surface,
              ink: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      // A soft pop as it takes the capsule's place.
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
        ),
        child: editor,
      ),
    );
  }
}
