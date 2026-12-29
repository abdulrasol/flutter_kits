# inputs_kit

Reusable date/time and inline-edit input widgets for Flutter. No app-specific theme or
localization dependency: pass your own localized strings and the widgets use
`Theme.of(context)` colors/tokens provided by your app.

## Requirements

Flutter 3.47 or newer. The widgets are built on
[`material_ui`](https://pub.dev/packages/material_ui), so your app must use it
too (`MaterialApp` and `ThemeData` from `material_ui`, not from
`package:flutter/material.dart`). In an app on the old library the widgets do
not see your theme, and some fail to build.

## Install

```yaml
dependencies:
  inputs_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/inputs_kit
      ref: main
```

## Import

```dart
import 'package:inputs_kit/inputs_kit.dart';
```

## Widgets

### InputDateField

Three-box day / month / year input with typing (Western or Arabic digits, and
month names) or picking from a list. Calls `onChanged` with the date once all
three boxes form a valid date in range.

```dart
InputDateField(
  value: selectedDate,
  firstDate: DateTime(1900),
  lastDate: DateTime(2100),
  dayHint: 'Day',       // localize in your app
  monthHint: 'Month',
  yearHint: 'Year',
  invalidMessage: 'Enter a valid date',
  title: 'Date of birth',
  selectToday: true,
  onChanged: (date) => setState(() => selectedDate = date),
  onInvalidChanged: (invalid) { /* disable save if true */ },
);
```

### InputClickableField

A rounded, tappable pill field showing a title above a value and a trailing
icon. Useful for opening date/time pickers.

```dart
InputClickableField(
  title: 'Appointment date',
  value: '12/03/2026',
  icon: Icons.calendar_today,
  onTap: openDatePicker,
);
```

Props: `title`, `value`, `icon`, `onTap`, optional `placeholder`, `iconSize`,
`height` (default `46`).

### InputClockDial

Analog clock dial to pick an hour (1-12) or minute (0-59). Tap or drag to set,
with animated hands and a hover-following selected hand.

```dart
InputClockDial(
  time: selectedTime,
  pickingMinute: false, // false = hour, true = minute
  onPicked: (value) => setState(() {
    selectedTime = selectedTime.replacing(hour: value % 24);
  }),
  onPickEnd: () {
    setState(() => pickingMinute = true);
  },
  size: 176,
);
```

`onPicked` receives an hour (1–12) or minute (0–59) depending on
`pickingMinute`. `onPickEnd` fires when the tap/drag finishes.

### InputPickBox

Low-level box used by `InputDateField` (also exported for custom pickers). It
shows an autocomplete popup on desktop/tablet and a bottom sheet on phones.

### InputInlineEdit

A capsule that turns into its own editor where it stands: one or more text or
number boxes saved with ✓ or Enter, or a set of choices saved by picking one.
✕ or Escape leaves things as they were. An unchanged value is not saved.

```dart
InputInlineEdit(
  icon: Icons.monitor_weight_outlined,
  tooltip: 'Edit weight',     // localize in your app
  label: 'Weight',
  unit: 'kg',
  fields: [
    InputInlineField(
      initial: weight,
      // Also accepts digits from an Arabic keyboard.
      allow: RegExp(r'[0-9٠-٩۰-۹.٫]'),
    ),
  ],
  onSave: (values) async {
    final text = values.first;
    if (text.isNotEmpty && parseDouble(text) == null) return false;
    await saveWeight(parseDouble(text));
    return true;
  },
  child: Text('Weight $weight kg'),
);

InputInlineEdit(
  icon: Icons.wc,
  tooltip: 'Edit sex',
  choices: const {'m': 'Male', 'f': 'Female'}, // stored value → label
  selected: sex,
  onSave: (values) async {
    await saveSex(values.first);
    return true;
  },
  child: Text(sexLabel),
);
```

`onSave` gets one trimmed string per field (or the picked choice). Returning
`false`, or throwing, keeps the editor open and marks it invalid, so it can be
tried again (a thrown error is reported through `FlutterError`). Set `enabled: false` to
show only `child`. For a free-text box, set
`keyboardType: TextInputType.text`, `allow: RegExp(r'.')` and a wider `width`.

## Fonts and digits

`context.digits(value)` and `westernDigits(text)` in
`core/utils/localized_digits.dart` are exported for consistent digit handling.
