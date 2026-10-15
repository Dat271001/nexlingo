# Home Plan and Statistics Verification

## Scope

This revision changes only these production components:

- `lib/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart`:
  existing NexLingoCard, 24 dp radius, interactive elevation 1, themed thin border,
  16 dp padding, contextual supporting copy, slim progress and bottom CTA row.
- `lib/features/home/presentation/home_page.dart`: only `_HomeStats` and
  `_Metric`, with one lightly tinted 20 dp rounded group, equal columns,
  32 dp icon wells and subtle dividers. Natural inline rows handle large text
  without clipping or horizontal scrolling.

Tests changed: `test/features/home/presentation/home_page_test.dart`.
Documentation changed: component registry and this task's spec/plan/report.
No new localization keys or dependencies.

The Home file before `_HomeStats` and after `_Retry` was compared with the
pre-task snapshot and is unchanged. Hashes of all five seasonal presentation
files are unchanged. This preserves header, artwork, personalization, sections,
spacing inside lower learning content, navigation and Home loading ownership.
The worktree already contained previous seasonal work; none was reverted.

## Behavior

Plan CTA destinations, status, minutes and progress remain backend-owned.
Existing ready/in-progress/complete/empty labels and retry behavior are retained.
Supporting sentences reuse current localized state copy. No fake XP, rewards,
completion counters or additional requests. Zero metrics remain visible and
unknown metrics are not fabricated. Cached refresh data remains in place.

## Rendered Review

Local captures: `artifacts/ui-review/home-plan-statistics/`.
Inspected normal Home, loading, zero and large values, completed/empty plans,
320 dp screens at normal and 2x text, Vietnamese/English and dark mode.
The lower learning surfaces were not redesigned. At large text, cards grow
naturally and are reachable through existing scrolling.

No new blur, image, shadow stack, controller or per-scroll update. The plan uses
the shared low-elevation material; statistics use a border-only material.
Existing progress and loading animations are retained with reduced-motion rules.

## Checks

Focused Home and Today Plan tests cover visual grouping, actual zero/nonzero
metrics, stable refresh frames, card shape, localized long states, CTA routes,
single backend reads, small screens, safe areas and unchanged seasonal behavior.
Final results:

- `fvm dart format --output=none --set-exit-if-changed` on the two production
  files and the Home test: 3 files, 0 changes.
- `fvm flutter test --no-pub test/features/home/presentation/home_page_test.dart
  test/features/adaptive_learning/today_plan_widget_test.dart --reporter expanded`
  with `HOME_CAPTURE=true` and the capture directory: 145 passed in 41 seconds.
- `fvm flutter test --reporter expanded`: the complete suite was run once during
  final verification, 2,058 passed in 3 minutes 31 seconds, no failures.
- `fvm flutter analyze --no-pub lib test`: no issues.
- `fvm flutter analyze` initially found one missing test brace, now fixed, plus
  pre-existing generated-file lint. Final `fvm flutter analyze --no-pub` exits 1
  with only the same 10 informational lints in
  `build/fcm_test_temp/flutter_tools.4648e224/flutter_test_listener.3a2720fd/listener.dart`.
  No lint suppression, dependency changes or CI changes were introduced.
- `git diff --check`: passed. Git reports existing LF/CRLF conversion notices.
- Final source snapshot and seasonal file hash comparison: unchanged outside
  the two requested production components.

Logs are in `build/home-plan-statistics-targeted-final.log`,
`build/home-plan-statistics-full-suite.log`,
`build/home-plan-statistics-source-analyze.log` and
`build/home-plan-statistics-analyze-final.log`. Tests used the existing external
temporary directory `D:/nexlingo-seasonal-test-temp`, avoiding new temporary
Dart files under the repository's build directory.

No device launch, release build, commit, push or remote CI trigger. UI/raster FPS
was not measured; widget rendering is not a physical-device performance benchmark.
