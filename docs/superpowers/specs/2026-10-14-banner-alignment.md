# Banner Alignment

The user approves vertical centering of the shared Material-style banner's
icon, text block and Close action. Keep horizontal text start-aligned for
readability. Preserve variants, localization, SafeArea, compact top offset,
timers, live semantics, dismissal and existing optional actions.

Use the existing row with center alignment. Only the text/action column scrolls
when content exceeds the existing height cap, keeping the icon and Close centered
and accessible. No screen layout, business behavior or host changes.

Plan: change the shared row; cover all variants, short/multiline/title content,
large text, long scrollable messages and Close/action behavior; format, analyze,
run notification tests and inspect a rendered banner. Repository design rules
apply; no applicable specialist skill or blocking business unknown.

## Verification

- All 32 tests in `test/shared/notifications` pass, including 13 added alignment
  and long-message cases. The test host now applies text scaling above the
  banner, so large-text checks exercise the actual overlay.
- Inspected captured multiline and 2x-text/dark banners under
  `artifacts/ui-review/banner-alignment/`; Close retains its 48 dp target.
- Only the shared banner layout and its tests changed in production/test code;
  the host, feedback ownership, dismiss timers and actions are unchanged.
- Formatting completed; `git diff --check` passes. Initial analyzer attempt
  crashed in the Dart JIT while memory was low. The separate retry,
  `fvm flutter analyze --no-pub lib/shared/notifications test/shared/notifications`,
  finished with no issues. No full suite, build, device run or Git publishing.
