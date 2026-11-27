# Adaptive Testing v2 Mobile Integration

Verified on 2026-11-26. Branch: `feature/speaking-performance-stability`.
Existing staged Adaptive Learning/Vocabulary Review changes were preserved.

## Implementation

- Placement DTO/domain now retain assessmentModel, assessmentType, disclaimer
  and the skills map, including nested completion responses. Shared skill
  evidence retains optional ability, posteriorSd, probabilities and answeredCount.
- Final completion now returns a typed result instead of discarding everything
  except assessmentId. Its ordered skill array remains distinct from placement's
  map. Cubit copyWith/report refresh retains evidence for the matching report;
  another report cannot display that evidence. No additional request is made.
- Results show backend skill scores as `/100`, separately from correct-answer
  counts. Per-skill probability uses the official skill CEFR, not the largest
  probability, and is converted to percent once. No overall confidence is inferred.
- Backend placement disclaimer wins; Bayesian results without one use localized
  estimate/not-a-certificate copy. Technical metrics stay off primary screens.
- Dynamic reports hide technical fields and unverified score deltas with a
  comparison note, retaining CEFR before/after and existing evidence flags.
- EN/VI layout retains existing tokens, skill grid, continuation and report
  actions. Two columns fit ordinary phones; narrow/large-text evidence stacks.
- No request-flow, question count, audio, resume, eligibility, grading, roadmap
  generation, authentication, dependencies or CI configuration changes.

## Contracts and Boundaries

Source: `mobile_changes_2026-11-25_adaptive_testing_v2.md` and
`D:/api-docs (16).json`. The change document supplies additive fields absent from
OpenAPI. Null, missing, malformed optional metadata and unknown model strings
remain safe; invalid probabilities are omitted without normalization or zeros.
Pronunciation scores are unchanged backend values, not converted abilities.

The completion skill schema supplies no skill identifier: fallback rows retain
backend order with numbered labels instead of inventing skill names. Persisted
report schemas do not guarantee Bayesian metadata; completion evidence is only
in the existing account-owned state, not a new persistent cache.

Audit found no student history/tests client or assessment radar widget in the
current app. No new history screen/chart was invented; radar data is preserved
unchanged by mapping tests. Progress/Profile use separate learner-profile data.

## Changed Files

- Placement: `domain/entities/{placement_result,assessment_skill_result}.dart`,
  `data/placement_test_repository_impl.dart`, `presentation/placement_result_view.dart`.
- Onboarding DTOs: `onboarding_dtos.dart`, generated counterpart and new
  `assessment_skill_result_dto.dart`.
- Final assessment: repository, domain, Cubit, pages and new
  `data/final_test_complete_dto.dart`.
- EN/VI ARB and generated localization; focused placement/final tests and fixtures.

## Verification

Pinned executables: `C:/Users/HP/fvm/versions/3.44.2/bin/`.

```text
dart run build_runner build --build-filter=lib/features/onboarding/data/dto/onboarding_dtos.g.dart
flutter gen-l10n
dart format --output=none --set-exit-if-changed <22 changed/new Dart files>
flutter analyze --no-pub lib/features/placement_test lib/features/onboarding/data/dto lib/features/final_assessment lib/l10n test/features/placement_test test/features/final_assessment
flutter test --no-pub test/features/placement_test test/features/final_assessment test/features/onboarding test/features/roadmap test/app/router/app_router_test.dart --reporter expanded
flutter test --no-pub --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/adaptive-testing-v2 test/features/placement_test/presentation/placement_result_view_test.dart test/features/final_assessment/final_assessment_pages_test.dart --name "Bayesian|completion metadata|legacy report keeps" --reporter expanded
git diff --check
```

Generation passed; formatter: 22 files, zero changes; scoped analyzer: no issues.
Rendered checks: 12 passed. Inspected VI 390px/1x, VI 320px/1.6x, EN 800px/2x
placement and VI 320px/1.6x final-report images. No overflow observed.
Final focused regression: **486 tests passed** (placement, final assessment,
onboarding, roadmap and router), exit code 0. `git diff --check` passed.
Logs: `artifacts/adaptive-testing-v2-{final-tests,final-analysis,final-render}.log`.
Initial legacy report assertion was updated from `score: 80` to `80/100`, keeping
untested/low-evidence assertions. No unrelated failure was found in executed checks.

No build, emulator/device run, authenticated backend call, full test suite,
commit or push. Remote CI and real-device/backend compatibility remain unverified.

## Owner QA

Complete/resume real placement and final tests; compare backend CEFR/skill scores
and optional probabilities. Open old, skipped and pending reports. Verify Back,
next-roadmap generation, EN/VI, large system text and missing pronunciation
metadata. Confirm backend's final skill-array identity/order before named labels.
