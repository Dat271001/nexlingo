# Home Loading And Scenario Detail Verification

## Changes

- Today Plan renders its blue card immediately with ring/minutes placeholders.
  A failed first read retains the card and existing retry action; refresh retains
  prior real values. Unknown values are not converted to zero.
- Home reserves the backend date line and uses an 8px mastery placeholder.
  Journey metrics keep the real icon/card layout with numeric placeholders.
- Both scenario previews share a SafeArea footer outside the scrolling body.
  Title, character, level, setting, goals and hints have distinct hierarchy.
  Existing Start/Continue, Back, edit and delete behavior is unchanged.

## Verification

- Formatter: eight changed Dart files, zero pending formatting changes.
- Scoped analyzer: eight changed production/test files, no issues.
  Log: `build/home-detail-analyze-final.log`.
- Targeted tests: **183 passed**. Log: `build/home-detail-final-tests.log`.
- Real-font rendering tests: **8 passed** across Home and scenario previews.
  Log: `build/home-detail-rendered-tests.log`.
- Final Home ring refinement: **3 real-font rendering tests passed**.
  Log: `build/home-loading-rendered-final.log`.
- `git diff --check`: passed (existing CRLF warnings only).

The new deterministic tests check pending reads, truthful loading, card geometry,
single reads, retained refresh content, first-load error/retry and fixed-footer
hit targets during scrolling. A metric placeholder baseline mismatch found by
the geometry tests was fixed in production, without relaxing the assertions.

## Rendered Review

Inspected cold/loaded Home at 390px, 320px with 1.6 text scale, and dark 720px
with 1.6 text scale. Inspected owned scenario detail at all three variants and
the narrow system/ongoing flow via its widget rendering tests. The CTA remains
outside the content viewport; long text and secondary actions remain scrollable.

- Home: `build/home-detail-captures/`
- Owned detail: `build/speaking-v2-captures/*-detail.png`
- System/ongoing detail: `artifacts/ui-review/speaking-2026-09-13/rendered/scenario-detail-*.png`

## Rerun

```powershell
fvm flutter test --no-pub test/features/home/presentation/home_page_test.dart test/features/adaptive_learning/today_plan_widget_test.dart test/features/speaking/presentation/speaking_page_test.dart test/features/speaking/presentation/custom_scenario_pages_test.dart
```

No full suite, build, device run, commit, push or remote CI run was performed.
