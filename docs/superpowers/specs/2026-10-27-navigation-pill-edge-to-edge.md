# Root Navigation Pill And Edge-To-Edge Content

## Compact Spacing Follow-Up

Second user adjustment: keep icons, labels, 2dp gap and shadow unchanged; reduce
normal surface height again from 62 to 54dp. Item minimum remains accessible at
48dp; vertical item padding is 4dp and outer vertical padding 3dp. Large labels
still expand height as needed, without shrinking type or clipping text.

Second adjustment verified: nine bar tests and one real five-tab render test
pass; scoped analyzer and formatter pass. Reviewed Home render in
`artifacts/ui-review/navigation-short-2026-10-27/`. No release build or remote CI.

User requests a slightly shorter bar, closer icon/label and more surrounding
shadow. Reduce the normal item height from 60 to 54dp (surface 68 to 62dp),
icon-label gap 4 to 2dp, vertical item padding 8 to 6dp. Measured labels still
grow the bar for large text. Keep 48dp targets and all navigation/scroll behavior.
Raise Material elevation 6 to 9 with shadow alpha .23 instead of .16. Verify
gap, geometry, existing motion/semantics and real-tab light/dark renders.

Follow-up: nine shared navigation tests and three real five-tab render runs pass.
Inspected normal Vietnamese Home, 320px large-text Practice and dark Profile at
`artifacts/ui-review/navigation-compact-2026-10-27/`. Three Dart files pass format.

Approved user reference: floating white capsule, soft shadow, tonal selected
capsule containing icon and label; compact outlined/filled icons, chimney-free
rounded Home. Reuse bundled Material icons and existing motion/semantics.

All five tab scroll viewports must reach the bottom of the shell, including the
gesture area behind the floating bar. Keep top headers safe/pinned as currently
implemented. Put inherited bottom navigation clearance inside scroll content,
not outside its viewport, so final controls can scroll above the capsule. Home
already uses SafeArea inside its scroll content and needs no structural change.
Roadmap needs trailing clearance; Practice/Profile/Progress overview need their
outer bottom SafeArea disabled and equivalent trailing list padding. Progress
detail screens keep their current safe area and fixed actions.

Existing routes, tab retention, direct animated jumps, reduced motion, focused
learning hiding, network/cache/session behavior are unchanged. Error/loading
content inherits the same scroll layout. No backend or product-state changes.
No applicable installed specialist skill; use repository design tokens and
prior floating-navigation spec. Explicit user requirements approve this scope.

Plan: update capsule/icon; fix root viewports and trailing padding; cover all
five real tab viewport bounds, final-content clearance, safe inset, small/large
text, light/dark and existing navigation motion; format/analyze/test and inspect
renders before finalizing.

## Verification

- 245 focused tests pass: shared bar, branch motion, router, Practice, Profile,
  Progress and Roadmap. Real-root checks cover viewport bottom bounds and trailing
  navigation clearance at six screen sizes, both locales and large text.
- Three additional render runs pass: 320px/1.6x Vietnamese, 390px Vietnamese and
  430px English dark. Inspected Home, scrolled Practice, Progress and Profile.
  Captures: `artifacts/ui-review/navigation-pill-2026-10-27/`.
- Capture tests enable real shadows and restore the debug flag before test exit.
  Practice layout tests now load real fonts even without capture mode; existing
  compact-card constraints were inaccurate with Flutter's synthetic test font.
- Ten touched Dart files pass formatter and scoped analyzer; diff whitespace
  check passes. No release build, physical-device profiling or remote CI run.
