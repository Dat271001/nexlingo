# Home final polish

## Approval and scope

The user's October 14 final-polish prompt approves this presentation-only change
on the current branch. Existing dirty changes are retained. No business unknowns
block implementation. No suitable installed UI specialist/Superpowers skill is
available; repository UX rules and existing components guide implementation.

## Journey and screen contracts

Home retains its scroll, learning state, scenic geometry, identity/actions and
all lower sections. The Today Plan action still opens the existing plan route;
its internal summary becomes a compact progress/action row, stacking only when
space or text scaling requires. Reuse the Vocabulary tonal action tokens.

The palette still opens personalization. Preview drafts do not persist. Swipe
or thumbnail selects; Apply saves once and returns; Back discards. Use the shared
AppBar with a local neutral-surface theme (explicit user requirement overrides
the documented primary AppBar default). Frame the existing shared header preview,
with one set of season names in the selector and no explanatory paragraphs.

## State matrix

| State | Presentation and invariant |
| --- | --- |
| Plan first load | Existing inline skeleton; action disabled |
| Ready/progress/complete/empty/error | Existing backend data and actions retained |
| Refresh | Retain visible data; existing banner/retry behavior |
| Image pending/failure | Decoded previous artwork or static fallback; no wrong-season animation |
| Visible current route | Small isolated glass-only ambient repaint |
| Offscreen/hidden/background | Stop ticker; retain image |
| Reduced motion/memory pressure | Static artwork, no repeating ticker |
| Preference loading | Existing disabled controls until restored |
| Saving/failure | Shared button spinner, prevent duplicate save/back; banner on failure |
| Narrow/large text/insets | Natural heights, stacked plan actions, scrollable preview, bottom SafeArea |

## Rendering diagnosis and approach

Existing particles traverse the entire source-image height, but only a short
control-free strip is visible. Tiny low-opacity snow is also beneath the bright
header scrim. Keep the existing controller/lifecycle system; put particles above
the scrim, distribute sparse particles in the visible glass intersections, and
bound the repaint layer to those intersections. Glass uses the same top-right
cover transform as the image, excluding mullion, desk, indoor plants and controls.
No new packages, blur, shaders, business logic or routes.

## Verification

Retain data/navigation/persistence assertions; update only superseded layout
expectations. Test tonal geometry, localization/text scales, masked moving pixels,
live decoded artwork and lifecycle. Review captured Home/preview renders.
Format changed Dart, analyze, focused tests, full suite once, diff check. Report
preexisting failures separately. No device, build, commit or push.
