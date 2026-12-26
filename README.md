# flutter_kits

Shared Dart / Flutter libraries used across apps. Each package lives in `packages/` and can be used as a git dependency.

| Package | What it is |
| :-- | :-- |
| [`geo_kit`](packages/geo_kit) | Countries, ISO codes, names, flags, dial codes, currencies and Iraqi provinces. Pure Dart. |
| [`dio_kit`](packages/dio_kit) | Dio-based API client: token handling, response envelopes, cursor paging, error classification, redacted logging, small cache. Pure Dart + Dio. |
| [`inputs_kit`](packages/inputs_kit) | Reusable date/time input widgets: `InputDateField`, `InputClickableField`, `InputClockDial`, `InputPickBox`. Flutter UI. |
| [`floating_kit`](packages/floating_kit) | Floating tab bar, round button, segments and sheet, in Liquid Glass or a clean opaque style. Flutter UI. |

## Use

```yaml
dependencies:
  geo_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/geo_kit
      ref: v0.1.0
  dio_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/dio_kit
      ref: v0.1.0
  inputs_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/inputs_kit
      ref: main
  floating_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/floating_kit
      ref: main
```

Then import the barrel file:

```dart
import 'package:inputs_kit/inputs_kit.dart';
```

### inputs_kit example

```dart
class AppointmentDatePicker extends StatefulWidget {
  const AppointmentDatePicker({super.key});

  @override
  State<AppointmentDatePicker> createState() => _AppointmentDatePickerState();
}

class _AppointmentDatePickerState extends State<AppointmentDatePicker> {
  DateTime? _date;

  @override
  Widget build(BuildContext context) {
    return InputDateField(
      value: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      dayHint: 'Day',
      monthHint: 'Month',
      yearHint: 'Year',
      invalidMessage: 'Enter a valid date',
      title: 'Appointment date',
      selectToday: true,
      onChanged: (date) => setState(() => _date = date),
    );
  }
}
```

See [`packages/inputs_kit/README.md`](packages/inputs_kit/README.md) for
`InputClickableField` and `InputClockDial` examples and props.

New shared packages (UI widgets, etc.) are added as new folders under `packages/`.