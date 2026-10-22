# Home Header Transition and Floating Plan

## Approval and Scope

The user's explicit October 14 prompt approves a soft scenic transition and
24-48 dp Today Plan overlap. It supersedes the separate-header placement in
the October 13 specs. Keep the new plan styling, statistics, vocabulary,
recommendations, bottom navigation, routes and backend behavior unchanged.
No applicable Superpowers or UI specialist skill is installed; repository
product/design/component rules govern this scoped implementation.

## Journey and Screen Contract

Home remains the entry point. The palette opens the existing season preview;
only Apply persists, Back cancels, and return retains scroll and learning state.
The existing plan/CTA opens Today Plan. No new data or business states.

Use the existing single vertical scroll and content width. The header Stack
paints its decorative background 24-48 dp past its naturally sized controls.
The next card remains in normal document flow, painted above that extension,
with no translated widget, fixed card height, measurement callback or blank gap.
Header controls retain SafeArea, and the palette has 12 dp clearance before
the card. A single static bottom linear gradient fades into the page background
(white in light mode, theme surface in dark mode). No bottom hard corner edge.
Preview uses the same fade into its own background without fake learning data.

## State Matrix

| State | Presentation and behavior |
| --- | --- |
| Initial preference/image load | Existing reserved scene and asset fallback, same fade/geometry |
| All four seasons | Same composition and bounded decoder; no season-specific sizing |
| First plan load | Existing card and field skeletons, unchanged disabled CTA |
| Ready/empty/complete/error | Unchanged plan content, natural height and existing feedback/retry |
| Refresh/Apply/Back | Retain state, one existing request owner, no new requests |
| Long text/small viewport/large scale | Natural header/card height, adaptive overlap and aligned insets |
| Reduced motion/background | Existing scene lifecycle and reduced-motion behavior retained |
| Scroll | Background, fade, controls and card move together; bottom nav stays shell-owned |

The fade is decorative and ignores pointers/semantics. No blur, saveLayer,
particle animation, per-scroll listener, dependencies or new business unknowns.

## Verification

Update stale separated-card assertions; verify positive 24-48 dp overlap,
palette clearance/hit target, margin alignment, no gap after card, one vertical
scroll, synchronized scrolling, gradient bounds/colors and existing CTA/return
behavior. Retain responsive, safe-inset, theme, all-season and delayed-image
tests. Render and inspect relevant Home/preview captures. Format, run source
analyzer and focused Home/Today Plan tests; report existing generated-file lint
separately. No commit, push, device launch or release build.
