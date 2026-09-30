# Branded Loader

Approved scope: the user's NexLingo loader brief. No installed Superpowers or
UI specialist skill applies; existing UX/component rules guide this UI change.

## Contract

Splash waits for existing session resolution; success leaves through the existing
router, failure retains Retry and Logout without an active loading indicator.
No request, routing, minimum wait or business state changes. Shared
AppLoadingIndicator keeps its size/optional caption API while reusing the new
ring without adding a brand to inline feature loaders. Action spinners, skeletons
and determinate upload progress are outside scope.

NexLingoLoader defaults to a 46dp ring above a one-line two-span wordmark. Existing
blue100/blue70 tokens, weight 700, zero tracking; lighter blues in dark mode.
Track plus two rounded arcs, 3.5dp stroke, 1100ms rotation, subtly varying sweep.
CustomPainter listens directly to the controller inside a RepaintBoundary;
neither the wordmark nor page builds each frame. No shader, glow, blur or package.

Reduced motion displays a static arc. Hidden routes, TickerMode and inactive app
lifecycle pause the controller. Disposal cancels it. Semantics announce loading
once in the current locale; no fake percentage. Small widths constrain the ring;
wordmark remains one baseline and only fits down if scaled text cannot fit.
Failure/retry actions remain reachable; no new empty/offline behavior is needed.

## Plan

- [x] Inspect loading call sites, session flow, tokens and tests.
- [x] Implement shared painter/widget and integrate existing loading surfaces.
- [x] Verify semantics, size, repaint isolation, motion lifecycle and router.
- [x] Format, analyze, focused tests and inspect light/dark rendered captures.

Preserve existing auth/onboarding/branding work. No commits or pushes.

## Verification

- Loader/shared-state tests: 16 passed with both ordinary and real-font capture
  runs. Pixel checks verify nonblank rendering, motion, identical cycle endpoints,
  and unchanged parent/text widgets between frames. Lifecycle/route/TickerMode,
  reduced motion, theme repaint changes and disposal are covered.
- Focused Splash router tests: 2 passed, including recovery actions and no running
  loader after restoration failure. No business or route definitions changed.
- Six captures at 320px, light/dark, scales 1/1.6/2. Inspected normal light/dark
  and large-text light PNGs in `artifacts/ui-review/branded-loader-2026-09-29/`.
- Analyzer and diff check passed; changed Dart files formatted. No package added,
  full suite, build, profile or physical-device test performed. Render/pixel tests
  are not a device frame-rate benchmark.
