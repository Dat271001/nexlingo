# Responsive Layout Guide

The app uses Flutter-native layout constraints as the primary responsive strategy.

## Breakpoints

```dart
DeviceClass.compact  // width < 600
DeviceClass.medium   // 600 <= width < 840
DeviceClass.expanded // width >= 840
```

Use `ResponsiveBuilder` to derive layout from available constraints, not from device model names.

## Patterns

- Use `ConstrainedBox` to cap form and content widths.
- Use `Flexible` or `Expanded` for row text.
- Use `Wrap` when controls may need another line.
- Use lazy lists and slivers for long content.
- Use `SafeArea` at page boundaries, not repeatedly in nested widgets.
- Add keyboard-aware bottom padding from `viewInsets.bottom`.
- Let root-tab scroll viewports reach the bottom behind floating navigation.
  Put inherited bottom navigation clearance in trailing scroll padding, not
  an outer bottom SafeArea; keep fixed headers safe and final actions reachable.
- Keep `AppBottomNavigationBar` in portrait, landscape and wide layouts; do not
  switch to a rail at a width breakpoint. Preserve branch state on rotation and
  existing navigation hiding for focused learning/recording flows.

## Avoid

- Fixed full-screen Figma dimensions.
- Unconstrained long text inside `Row`.
- Global width/height scaling.
- `shrinkWrap: true` on large lists.
- Nested `SingleChildScrollView` without a documented reason.
- Hiding important content to suppress overflow.

`flutter_screenutil` is intentionally not used in this foundation. Add it later only for narrow visual adjustments with a documented design size.
