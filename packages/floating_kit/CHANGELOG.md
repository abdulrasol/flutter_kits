# Changelog

## 0.2.3

- `FloatingSurface.tint` sets how much background colour is in the glass. With 0 it looks like the round buttons.
- `Pressable` is always an item of its own for screen readers.

## 0.2.2

- `FloatingRoundButton.scrolls` draws the button opaque, for buttons that are part of a scrolling page.
- `FloatingSegments` no longer runs a shader, as it lies on a plain background.

## 0.2.1

- Glass uses the lighter shader on Android, and keeps up with screens faster than 60 Hz.
- `FloatingStyleScope.onGlassDetail` tells which level of detail the glass has settled on.

## 0.2.0

- `showFloatingSheet` closes when pulled down from anywhere on it, also when its content scrolls. A short bar at its top shows this.

## 0.1.0

- First version, moved out of the gallery app so every app can share it.
- `FloatingTabBar`, `FloatingRoundButton`, `FloatingSegments`, `FloatingSurface`, `showFloatingSheet`, `Pressable`.
- `FloatingStyleScope` switches all of them between Liquid Glass and a clean opaque style.
