import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../theme/app_tokens.dart';
import '../utils/localized_digits.dart';
import 'pick_box.dart';

enum _Part { day, month, year }

/// A date entered as three boxes — day, month, year. Each can be typed into
/// (Western or Arabic digits; the month also by name) or picked from a list:
/// a menu under the box on desktop and tablet, a bottom sheet on phones.
///
/// [onChanged] gets the date once all three make a real one inside
/// [firstDate]..[lastDate], and null otherwise. [onInvalidChanged] says
/// whether something is typed that isn't such a date, so a form can refuse
/// to save instead of silently dropping it.
///
/// The box hints and the invalid-date message are parameters, so the app
/// passes its own localized strings instead of the package owning them.
class InputDateField extends StatefulWidget {
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime?> onChanged;
  final ValueChanged<bool>? onInvalidChanged;

  /// Optional label above the boxes.
  final String? title;

  /// Filled in when the field first appears with no [value]. Wins over
  /// [selectToday].
  final DateTime? initialDate;

  /// Fills in today when the field first appears with no [value].
  final bool selectToday;

  /// Hint of the day box. Localize before passing.
  final String dayHint;

  /// Hint of the month box. Localize before passing.
  final String monthHint;

  /// Hint of the year box. Localize before passing.
  final String yearHint;

  /// Message under the boxes when the three parts aren't a real date in
  /// range. Localize before passing.
  final String invalidMessage;

  const InputDateField({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.onInvalidChanged,
    this.title,
    this.initialDate,
    this.selectToday = false,
    this.dayHint = 'Day',
    this.monthHint = 'Month',
    this.yearHint = 'Year',
    this.invalidMessage = 'Enter a valid date',
  });

  @override
  State<InputDateField> createState() => _InputDateFieldState();
}

class _InputDateFieldState extends State<InputDateField> {
  final _text = {for (final p in _Part.values) p: TextEditingController()};
  final _focus = {for (final p in _Part.values) p: FocusNode()};

  /// What the parent was last told, to tell its own changes from ours.
  DateTime? _reported;
  bool _filled = false;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    for (final node in _focus.values) {
      node.addListener(_onFocus);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onInvalidChanged?.call(false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Needs the locale (month names, digits), so not in initState.
    if (!_filled) {
      _filled = true;
      _show(widget.value);
      if (widget.value == null) _autoSelect();
    }
  }

  /// Shows [InputDateField.initialDate] or today, and tells the parent, so
  /// what's on screen is also what gets saved. A date outside the allowed
  /// range is left out.
  void _autoSelect() {
    final wanted =
        widget.initialDate ?? (widget.selectToday ? DateTime.now() : null);
    if (wanted == null) return;
    final date = _dateOnly(wanted);
    if (date.isBefore(_dateOnly(widget.firstDate)) ||
        date.isAfter(_dateOnly(widget.lastDate))) {
      return;
    }
    _show(date);
    // After the frame: the parent may call setState in response.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _reported == date) widget.onChanged(date);
    });
  }

  @override
  void didUpdateWidget(InputDateField old) {
    super.didUpdateWidget(old);
    final value = widget.value == null ? null : _dateOnly(widget.value!);
    final before = old.value == null ? null : _dateOnly(old.value!);
    if (value != before && value != _reported) _show(value);
  }

  void _show(DateTime? date) {
    _reported = date == null ? null : _dateOnly(date);
    _text[_Part.day]!.text = date == null ? '' : context.digits(date.day);
    _text[_Part.month]!.text = date == null ? '' : _monthLabel(date.month);
    _text[_Part.year]!.text = date == null ? '' : context.digits(date.year);
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  String _monthName(int month) => DateFormat.MMMM(
        Localizations.localeOf(context).toLanguageTag(),
      ).format(DateTime(2000, month));

  String _monthLabel(int month) =>
      '${context.digits(month)} - ${_monthName(month)}';

  int? _parse(_Part part) {
    final raw = westernDigits(_text[part]!.text.trim()).toLowerCase();
    if (raw.isEmpty) return null;
    final number = int.tryParse(raw.split(' ').first);
    if (part != _Part.month) return number;
    if (number != null) return number >= 1 && number <= 12 ? number : null;
    final matches = [
      for (var m = 1; m <= 12; m++)
        if (_monthName(m).toLowerCase().startsWith(raw)) m,
    ];
    return matches.length == 1 ? matches.single : null;
  }

  /// The date the boxes hold, if they hold a real one in range.
  DateTime? get _date {
    final day = _parse(_Part.day);
    final month = _parse(_Part.month);
    final year = _parse(_Part.year);
    if (day == null || month == null || year == null || year < 1000) {
      return null;
    }
    final date = DateTime(year, month, day);
    // DateTime rolls 31 February over into March; that isn't what was typed.
    if (date.day != day || date.month != month) return null;
    if (date.isBefore(_dateOnly(widget.firstDate)) ||
        date.isAfter(_dateOnly(widget.lastDate))) {
      return null;
    }
    return date;
  }

  bool get _isEmpty => _text.values.every((c) => c.text.trim().isEmpty);

  void _changed() {
    final date = _date;
    setState(() => _reported = date);
    widget.onInvalidChanged?.call(date == null && !_isEmpty);
    widget.onChanged(date);
  }

  /// Shown once the user has finished: not while they are still typing.
  String? get _error {
    if (_isEmpty || _date != null) return null;
    final typing = _focus.values.any((f) => f.hasFocus);
    final complete = _text.values.every((c) => c.text.trim().isNotEmpty) &&
        (_parse(_Part.year) ?? 0) >= 1000;
    return typing && !complete ? null : widget.invalidMessage;
  }

  List<int> _values(_Part part) => switch (part) {
        _Part.day => [for (var d = 1; d <= 31; d++) d],
        _Part.month => [for (var m = 1; m <= 12; m++) m],
        // Newest first: recent years are the common picks.
        _Part.year => [
            for (var y = widget.lastDate.year; y >= widget.firstDate.year; y--)
              y,
          ],
      };

  String _label(_Part part, int value) =>
      part == _Part.month ? _monthLabel(value) : context.digits(value);

  /// The list for [part], narrowed by [query]. When the query is already a
  /// whole value, the full list starting at it: Enter takes the first option,
  /// so that has to be what was typed.
  Iterable<int> _options(_Part part, String query) {
    final q = westernDigits(query.trim()).toLowerCase();
    final all = _values(part);
    if (q.isEmpty) return all;
    final exact = all.indexWhere(
      (v) => westernDigits(_label(part, v)).toLowerCase() == q,
    );
    if (exact >= 0) return [...all.skip(exact), ...all.take(exact)];
    return all.where(
      (v) =>
          '$v'.startsWith(q) ||
          (part == _Part.month && _monthName(v).toLowerCase().startsWith(q)),
    );
  }

  Widget _box(_Part part, String hint, bool hasError) => InputPickBox(
        boxKey: ValueKey('inputs-date-${part.name}'),
        controller: _text[part]!,
        focusNode: _focus[part]!,
        hint: hint,
        hasError: hasError,
        options: (query) => _options(part, query),
        label: (v) => _label(part, v),
        selected: () => _parse(part),
        keyboardType:
            part == _Part.month ? TextInputType.text : TextInputType.number,
        maxLength: switch (part) {
          _Part.day => 2,
          _Part.month => null,
          _Part.year => 4,
        },
        onChanged: _changed,
        onNext: part == _Part.year
            ? null
            : () => _focus[_Part.values[part.index + 1]]!.requestFocus(),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              widget.title!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: _box(_Part.day, widget.dayHint, error != null),
            ),
            AppGap.w8,
            Expanded(
              flex: 5,
              child: _box(_Part.month, widget.monthHint, error != null),
            ),
            AppGap.w8,
            Expanded(
              flex: 4,
              child: _box(_Part.year, widget.yearHint, error != null),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              error,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ),
      ],
    );
  }
}
