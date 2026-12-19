# inputs_kit

Reusable date/time input widgets for Flutter. No app-specific theme or
localization dependency: pass your own localized strings and the widgets use
`Theme.of(context)` colors/tokens provided by your app.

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

## Fonts and digits

`context.digits(value)` and `westernDigits(text)` in
`core/utils/localized_digits.dart` are exported for consistent digit handling.
