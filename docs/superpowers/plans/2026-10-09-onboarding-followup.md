# Onboarding Follow-up Plan

- [x] Read product/design contracts and inspect placement, roadmap, intro, root routing and tests.
- [x] Record explicitly requested presentation and immediate-Login contract.
- [x] Share overview cards and roadmap loading/review layout; reduce supporting copy.
- [x] Open Login immediately after intro; keep persistence safe and startup restoration unchanged.
- [x] Update stale transition expectations and add delayed-operation/layout regressions.
- [x] Format, analyze, targeted/full tests, rendered review, and diff verification.

## Verification

- Targeted onboarding/router/account-setup tests: 306 passed; session tests:
  38 passed after correcting a positional argument in the new regression test.
- Full suite: `fvm flutter test --no-pub --reporter expanded`, 1,849 passed.
  Log: `build/onboarding-followup-full-suite.log`.
- `fvm flutter analyze --no-pub`: no issues. Initial three import-order infos
  corrected, clean final log: `build/onboarding-followup-analyze-final.log`.
- Format check across 17 changed/new Dart files: zero changes.
- Render runs: six tests passed. Inspected generated/loaded roadmap captures at
  390px, narrow 320px with 1.6 text scale, and 740x390 landscape; header/footer
  geometry is also asserted across generation, fetch and data replacement.
- Inspected placement overview card captures at 347px and 320px/1.6, including
  transient error notification state. Narrow content remains scrollable.
- Captures: `build/onboarding-followup-review/`. These are reduced-motion widget
  renders, not on-device animation/performance measurements.
- `git diff --check`: passed. No APK build, commit, push or remote CI run.
