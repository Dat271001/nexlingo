# Floating Center Bottom Bar Design

Date: 2026-08-01

## Goal

Adapt the existing mobile bottom navigation to the supplied reference with the
smallest possible behavioral and code impact. The Practice destination remains
the center tab, shown as a raised circular microphone button with its existing
localized label underneath.

## Scope

- Change only the private mobile bottom-bar widgets in `app_router.dart`.
- Preserve all five shell branches, their indexes, navigation callbacks,
  semantics, localization labels, and existing widget keys.
- Leave the tablet `NavigationRail` unchanged.
- Use existing Material icons, theme colors, spacing tokens, and dependencies.

## Layout

- Give the mobile bar horizontal outer spacing and a compact floating surface
  with a 16 px corner radius, subtle border, and upward shadow.
- Keep Home and Learning on the left, Profile and Settings on the right.
- Reserve a stable center slot for Practice so side items never shift.
- Raise a 60 px circular primary-colored microphone button above the surface.
- Render the localized Practice label directly below the circle inside the bar
  footprint. Include the overlap in the bottom-bar height so page content and
  system insets are not covered.
- Continue using the selected and unselected icon/label colors for side tabs.
  The center circle remains visually primary because it is the main action;
  its label reflects selected state.

## Interaction And Accessibility

- Every destination remains one tap target and calls the existing
  `onDestinationSelected(index)` callback.
- Preserve selected semantics and labels for screen readers.
- Keep the existing `appShellBottomBar`, `appShellNavItem-*`, and
  `appShellCenterNavCircle` keys.

## Verification

- Format the edited Dart file.
- Run a targeted diff check and inspect the final widget structure.
- Avoid unrelated navigation, route, generated-file, and design-system edits.
