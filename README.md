# flutter_kits

Shared Dart / Flutter libraries used across apps. Each package lives in `packages/` and can be used as a git dependency.

| Package | Type | Short description |
| :-- | :-- | :-- |
| [`geo_kit`](packages/geo_kit) | Pure Dart | Countries, flags, dial codes, currencies and Iraqi provinces. |
| [`dio_kit`](packages/dio_kit) | Pure Dart + Dio | API client for any REST backend. |
| [`inputs_kit`](packages/inputs_kit) | Flutter UI | Date, time and inline-edit input widgets. |
| [`floating_kit`](packages/floating_kit) | Flutter UI | Floating tab bar, round button, segments and sheet, in Liquid Glass or a clean opaque style. |

## What each kit contains

### geo_kit

Country data with no network and no dependencies. [Full documentation](packages/geo_kit/README.md)

| Contains | Short description |
| :-- | :-- |
| `Countries` | All countries; look up by ISO code, dial code or free text. |
| `Country` | One country: ISO code, names (Arabic, English, native), flag, dial code. |
| `Currency` | A country's currency: code, symbol, Arabic and English names. |
| `City` | The Iraqi provinces. |

### dio_kit

One API client with the parts every backend needs. [Full documentation](packages/dio_kit/README.md)

| Contains | Short description |
| :-- | :-- |
| `ApiClient`, `DioApiClient`, `ApiConfig` | Make calls; every HTTP answer comes back as an `ApiResponse`. |
| `ResponseParser` | Unwraps response envelopes (`DataErrorEnvelopeParser`, `StatusEnvelopeParser`, `RawBodyParser`). |
| `AuthInterceptor`, `TokenProvider` | Adds the token and retries once after a 401. |
| `ApiErrorKind`, `ApiException`, `AppError` | Sorts errors; your app supplies the text. |
| `ApiLogger`, `PrintApiLogger` | Call logs with secrets hidden. |
| `CursorPage` | Cursor paging. |
| `CachedFetcher`, `KeyValueStore` | Small cache: show the saved value, then refresh. |

### inputs_kit

Widgets that use your app's theme and localized strings. [Full documentation](packages/inputs_kit/README.md)

| Contains | Short description |
| :-- | :-- |
| `InputDateField` | Day / month / year boxes: type or pick. |
| `InputClickableField` | Tappable pill showing a title and value, for pickers. |
| `InputClockDial` | Analog dial to pick an hour or minute. |
| `InputPickBox` | The low-level pick box behind `InputDateField`. |
| `InputInlineEdit`, `InputInlineField` | A capsule that edits its value in place: text, numbers or choices. |
| `ResponsiveBuilder`, `Breakpoints` | Different layouts for phone, tablet and desktop. |
| `AppSpacing`, `AppGap`, `AppRadius`, `AppFontSize`, `AppDuration`, `AppSize` | Design tokens used by the widgets. |
| `westernDigits`, `parseDouble`, `parseInt`, `context.digits` | Handle Arabic and Western digits. |

### floating_kit

Controls that float over the content. [Full documentation](packages/floating_kit/README.md)

| Contains | Short description |
| :-- | :-- |
| `FloatingStyleScope` | Switches everything below it between Liquid Glass and a clean opaque style. |
| `FloatingTabBar`, `floatingTabBarClearance` | Main tab bar, and the space to leave under a list. |
| `FloatingRoundButton` | Round icon button. |
| `FloatingSegments` | A row of choices with a sliding highlight. |
| `FloatingSurface` | An empty panel for your own content. |
| `showFloatingSheet` | Bottom sheet that closes when pulled down. |
| `Pressable` | Makes any widget a button that sinks under the finger. |

New apps can also use [`frosted_ui_kit`](https://github.com/abdulrasol/frosted_ui_kit), which is becoming the one
interface kit. `floating_kit` stays here. The
[migration guide](https://github.com/abdulrasol/frosted_ui_kit/blob/main/doc/MIGRATING_FROM_FLOATING_KIT.md)
shows what can move today.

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

New shared packages (UI widgets, etc.) are added as new folders under `packages/`
and documented as described in [AGENTS.md](AGENTS.md).