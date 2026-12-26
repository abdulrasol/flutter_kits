# floating_kit

Floating controls for phone apps: a **tab bar, round button, segments, panel and sheet** that hover over the
content. One setting switches all of them between Liquid Glass and a clean opaque style. Nothing in it knows about
a particular app.

> العربية: أزرار وأشرطة عائمة لتطبيقات الموبايل: شريط تبويبات، زر دائري، اختيارات، لوحة، ونافذة سفلية. إعداد واحد
> يبدّلها كلها بين الزجاج السائل والشكل البسيط. تدعم الاتجاه من اليمين لليسار.

## What you get

| Piece | What it gives |
|---|---|
| `FloatingStyleScope` | sets `FloatingStyle.glass` or `FloatingStyle.clean` for everything below it |
| `FloatingTabBar` | the bar that switches between main tabs; `floatingTabBarClearance` is the space to leave under a list |
| `FloatingRoundButton` | a round icon button, such as back or info |
| `FloatingSegments` | a row of choices with a sliding highlight |
| `FloatingSurface` | an empty panel, for your own content |
| `showFloatingSheet` | a panel that rises from the bottom, moves up with the keyboard, and closes when pulled down |
| `Pressable` | any widget as a button that sinks slightly under the finger, with haptics |

## Install

```yaml
dependencies:
  floating_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/floating_kit
      ref: main
```

## Use

```dart
import 'package:floating_kit/floating_kit.dart';

MaterialApp(
  builder: (context, child) => FloatingStyleScope(
    style: FloatingStyle.glass, // or FloatingStyle.clean
    child: child!,
  ),
  home: Scaffold(
    extendBody: true, // so the content scrolls behind the bar
    body: pages[index],
    bottomNavigationBar: FloatingTabBar(
      selected: index,
      onSelected: (value) => setState(() => index = value),
      tabs: const [
        (icon: Icons.photo_outlined, activeIcon: Icons.photo, label: 'Photos'),
        (icon: Icons.people_outline, activeIcon: Icons.people, label: 'People'),
      ],
    ),
  ),
);
```

A complete app is in `example/example.dart`.

## Rules of the package

1. **No user-facing text here.** Pass labels that are already localized.
2. **Colours and type come from the app's theme**: `ColorScheme.primary`, `surface`, `surfaceContainer`,
   `surfaceContainerHigh`, `onSurface`, and `TextTheme`.
3. **Widgets come from `package:material_ui`**, so the app's `MaterialApp` must too (the default from Flutter 3.50).
4. **The glass is an imitation**, drawn by [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets)
   (MIT) on both Android and iOS. It is not Apple's native control.

## Verify

```bash
flutter pub get && flutter analyze && flutter test
```
