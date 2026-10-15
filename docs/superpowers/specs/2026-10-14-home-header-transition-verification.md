# Home Header Transition Verification

## Changed Files

Production:

- `lib/features/home/presentation/home_page.dart`: remove the 16 dp separation;
  request width-adaptive 24-48 dp decorative overlap.
- `lib/features/home/presentation/seasonal/seasonal_home_header.dart`: natural
  foreground layout with extended Stack background, one bottom fade and no
  rounded image edge. Existing top readability scrim stays unchanged.
- `lib/features/home/presentation/seasonal/home_personalization_page.dart`:
  explicitly blend preview into its existing light-blue page background.

Tests: `test/features/home/presentation/home_page_test.dart` and
`test/features/home/presentation/home_personalization_test.dart`.
Documentation: `docs/product/COMPONENTS.md`, `docs/product/USER_FLOWS.md`, and
this task's October 14 spec, implementation plan and verification report.

## Composition

The plan itself remains the approved 24 dp rounded surface with a shared subtle
border/elevation, existing copy, progress, minutes and CTA. Its natural height
stays in document flow. Only the decorative header Stack extends below the
controls, so the following card paints over the lower image without a transform,
empty gap, measurement pass or fixed card height. The palette has 12 dp clearance.

A static linear gradient fades from transparent to the page background over
96 dp plus the overlap distance. Light Home uses white; dark Home blends into
its existing dark page surface rather than introducing a white seam. Preview
uses its own background color. Decoration ignores pointer input. No blur,
saveLayer, per-scroll callback, new animation controller or dependency was added.

All four local scenes, decoding bounds, retained-image crossfade, reduced motion,
preference persistence, Apply/Back semantics and API request ownership remain
unchanged. There is no new custom-image capability or data contract.

## Verification

- Format: five changed Dart files formatted, final check reports zero changes.
- `fvm flutter analyze --no-pub lib test`: no issues (final run 5.9 seconds).
- `fvm flutter test --no-pub test/features/home
  test/features/adaptive_learning/today_plan_widget_test.dart --reporter expanded`
  with Home capture defines: **168 passed**, 57 seconds.
- `fvm flutter test --no-pub
  test/features/home/presentation/home_personalization_test.dart --reporter expanded`
  with navigation capture defines: **12 passed**, 8 seconds (subset rerun for renders).
- `git diff --check`: passed, only existing LF/CRLF conversion notices.
- Initial targeted run found one subpixel exact-Rect comparison in the new test;
  the scrolling check now uses Flutter's rectangle matcher with 0.01 dp tolerance.
  No assertions were removed or tests skipped.

Expanded tests check positive overlap, natural-flow card placement, palette
clearance, matching content margins, unchanged 16 dp spacing to statistics,
gradient geometry/color/opacity, exactly one vertical Home scroll, simultaneous
scroll movement, safe insets, dark theme and responsive 320-1024 dp / 1-2x text.
Existing first-load, refresh, complete/empty, retry, CTA, season cancellation and
application tests still pass without additional backend reads.

Rendered captures: `artifacts/ui-review/home-header-transition/` and `preview/`.
Inspected all four Home seasons, narrow/large-text, dark Home and personalization.
Tests render real fonts and wait for image decoding before capture.

Snapshot comparison confirms Today Plan content is byte-identical, Home from
`_LearningContent` onward (including all statistics) is byte-identical, and
`_HomeHeader` identity/PRO/notification logic is byte-identical to the task start.
Previous dirty work was preserved. No routes, backend, state or asset changes.

Logs: `build/home-header-transition-tests-final.log`,
`build/home-header-transition-preview.log`,
`build/home-header-transition-analyze-final.log`.

## Limitations

This task ran focused tests, not the full suite or remote CI. Source/test analyzer
is clean; the previously reported root-analyzer lints in an ignored generated
`build/fcm_test_temp` listener were outside this task and were not modified.
No device launch, release build or physical-device FPS measurement was performed.
No branch creation, commit, push or merge.
