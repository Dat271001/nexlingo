# Compact Learning Surfaces Verification

## Scope

- Compact pinned Home identity without avatar requests; smaller pill-shaped PRO
  action retains the existing Premium destination and 48 px touch target.
- Read-only personal information is a separate authenticated root route with
  live session fields, preserved Profile Back navigation and direct-entry fallback.
  Its AppBar measures wrapped title height for narrow/large-text layouts.
- Placement retake/discard use matching plain icon buttons with tooltips.
- Shared mascot titles and supporting copy are shortened in VI/EN; titles stay
  on one line, with the full message retained in live-region semantics.
- Result CEFR description uses secondary typography. Strengths/focus share a
  feedback table with two columns, stacking only for narrow large-text layouts.
- Ready uses the shorter daily XP label and omits the redundant completion body.
- Today Plan activities have compact icon/title/time/reason layout and 32 px
  visible CTA surfaces, retaining 48 px touch targets and existing action states.

## Verification

- Localization generation completed with `fvm flutter gen-l10n`.
- Format check: 22 Dart files, zero changes.
- Scoped `fvm flutter analyze --no-pub`: 19 items, no issues.
  Log: `build/compact-learning-analyze.log`.
- Final targeted rendered run: 330 passed.
  Log: `build/compact-learning-rendered-tests.log`.
- Real-router checks: 4 passed (Profile entry/Back, direct entry/Back, auth
  protection, and Home PRO/Premium/Back preserving scroll).
  Log: `build/compact-learning-router.log`.
- `git diff --check`: passed, with existing line-ending notices only.

The initial checks caught a clipped personal-information title at large text
and an overly long English mascot title. Both were fixed. The new semantics
test releases its handle before Flutter's end-of-test verification.

Targeted feature command (use the repository's test temp-directory setup):

```powershell
fvm flutter test --no-pub test/features/home/presentation/home_page_test.dart test/features/profile/profile_page_test.dart test/features/placement_test/presentation/placement_result_view_test.dart test/features/placement_test/presentation/placement_test_view_test.dart test/app/account_setup/account_setup_page_test.dart test/features/adaptive_learning/today_plan_widget_test.dart test/shared/mascot/mascot_reaction_overlay_test.dart test/features/vocabulary/presentation/mini_game_instant_test.dart
fvm flutter test --no-pub test/app/router/app_router_test.dart --name 'Profile information|Home Pro opens Premium'
```

## Rendered Review

Inspected screenshots of Home VI 390/1.0, placement results VI 320/1.0 and
390/1.0, personal information VI 320/1.6, recording-ready controls EN 347/1.0,
Ready VI 390, placement mascot greeting/encouragement VI 320/1.6, and Today Plan
390/1.0 plus 360/2.0. The enlarged Today Plan remains scrollable and all actions
are reached by the layout tests. No clipping or overlap was observed in the
reviewed changed surfaces.

- Home/details/results/recording/mascot: `artifacts/ui-review/compact-learning/`.
- Today Plan: `artifacts/ui-review/today-plan-2026-10-07/plan-*.png` (regenerated).
- Rendering flags: `HOME_CAPTURE=true`, `NAVIGATION_CAPTURE=true`,
  `PLAN_CAPTURE=true`; Home/navigation output directories point to the paths above.

No backend contract, scoring, account editing or progression behavior changed.
No assertion weakening, skips, full suite, build, commit, push or remote CI run.
CI/CD readiness here means successful local scoped checks, not a verified remote run.
