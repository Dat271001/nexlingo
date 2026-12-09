# Floating Root Navigation

## Approved Scope

The user requests a single floating rounded navigation surface, transparent
surroundings, compact labels below icons, and a selected capsule containing the
filled icon and label together. Use paired outlined/filled Material icons already
bundled with the app, not copied Facebook artwork or a new dependency. Changes
apply to the five navigation icons, not unrelated feature actions.

## Journey And Contract

Home / Roadmap / Practice / Progress / Profile keep their existing indexed shell,
branch retention, same-tab no-op, audio cleanup, Back and focused-learning guards.
AppShell chrome, AppBottomNavigationBar and the shell's branch container change.
Route destinations and data ownership remain unchanged.
Scaffold extends the body behind transparent navigation margins; inherited bottom
padding keeps final content scrollable above the bar. No opaque full-width strip.

| State | Decision |
| --- | --- |
| Active | Primary filled icon and small label within one tonal rounded capsule |
| Inactive | Neutral outlined icon and label, no capsule background |
| Press/focus | Keep focus/semantics and current no-grey-ink pointer behavior |
| Large text / VI / narrow phone | Measure labels, grow equal row height; compact navigation label scaling caps at 1.5x to avoid splitting words, page text scaling and full semantic labels are unchanged |
| Tablet / landscape | Center bounded bar, keep five destinations and 48dp targets |
| Dark / safe inset | Semantic surface/colors; transparent outer SafeArea |
| Reduced motion | Selection transition has zero duration |
| Detail / active session | Existing navigation hiding unchanged |

Explicit user direction approves this visual change. No blocking business
unknowns. No applicable installed specialist skill; use repository UX/design rules.

## Plan

- [x] Inspect shared component, shell, root flows and regression coverage.
- [x] Implement floating surface, selection capsule and icon pairs.
- [x] Test layout, transparent margins, selected semantics and branch behavior.
- [x] Inspect light/dark/small/large-text renders; format/analyze and record results.

## Verification

### Follow-Up: Compact Icons And Continuous Motion

User requests smaller icons/labels, a simpler Facebook-like house icon and
smooth transitions for arbitrary tab jumps. Use the bundled Cupertino house
outline/fill pair, 20dp icons and 11sp labels; keep touch targets unchanged.
One shared capsule slides continuously (320ms ease-out cubic), retargeting from
its painted position on repeat taps. A custom go_router navigator container
slides directly between selected branches, retaining Navigators and scroll state.
It never visits intermediate tabs or fetches data for animation. Only the active
branch is interactive, focused and exposed to accessibility; inactive tickers
are paused. Reduced motion switches immediately. Back, deep links, audio cleanup
and focused learning remain unchanged. No new dependency or business semantics.

- [x] Implement compact navigation and retargetable branch motion.
- [x] Verify long jumps, interrupted motion, retained state, semantics and RTL.
- [x] Run focused analyzer/regressions and inspect updated rendered evidence.

Follow-up verification: 277 tests passed across shared navigation, branch motion,
router and Home. Nine touched Dart files pass formatting and scoped analysis.
Motion tests cover 4->1, 3->1, 1->5, rapid retargeting, both text directions,
reduced motion, retained child state and outgoing accessibility isolation.
Real router renders also exercise nonadjacent returns with motion enabled.
Reviewed light/dark navigation, small-screen large text, Home, and an in-flight
Practice-to-Home frame in `artifacts/ui-review/floating-navigation-motion-2026-10-26/`.
No device frame-time profiling, release build or remote CI run was performed.

### Initial Floating Bar

- Formatter: four touched Dart files, no pending formatting changes.
- Scoped analyzer: shell, shared navigation and their two test files, no issues.
- Shared navigation tests: 7 passed, including transparent outer pixels, safe
  insets, selection, reduced motion, minimum touch targets and stable geometry.
- Router and Home regression suites: 260 passed. Updated obsolete 72dp-height
  expectations to the compact 60dp contract; retained 48dp touch-target checks.
- Reviewed rendered Home and Practice screens, 320dp Vietnamese large-text
  navigation, and dark English navigation. Render artifacts are under
  `artifacts/ui-review/floating-navigation-2026-10-26/`.
- No release build, physical-device check or remote CI run in this change.
