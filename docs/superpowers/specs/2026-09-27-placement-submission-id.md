# Placement Submission Identity

User-approved mobile-only bug fix, September 27, 2026. Preserve current branch,
UI, recorder ownership and unrelated dirty work; no backend or learning-rule edits.
No applicable installed Superpowers skill; use existing feature boundaries.

## Verified Contract And Journey

The user's JSON contract and public Azure `/v3/api-docs` were read on September
27. Text answers require mobile UUID submissionId, sessionId, questionId and
answerGiven; timeSpentMs is optional. Pronunciation description explicitly says
multipart form fields submissionId/sessionId/questionId and audioFile. OpenAPI's
generated parameter list still labels the three fields as query parameters; the
explicit endpoint description takes precedence. No authenticated request is used
to probe or mutate a placement session.

Pronunciation returns PlacementPronunciationAnswerResponse: pronunciationResult,
nextQuestion and/or placementResult with session status. The existing UI consumes
question/result progression, not per-word pronunciation scores. Decode that
projection using the shared question response DTO; no extra GET next-question.
Text answers likewise consume the returned nextQuestion/placementResult. Start's
existing canonical-result read and legacy completion fallback are not redesigned.

## State Rules

| State/action | Submission identity / behavior |
| --- | --- |
| Valid answer first submit | Bloc creates one UUID v4 and immutable payload snapshot |
| Failure/timeout, same answer or recording | Keep snapshot, ID and original timeSpentMs; retry it |
| Changed answer or new recording | Discard old snapshot; create a fresh UUID at next valid submit |
| Accepted next question | Clear snapshots; next question gets its own UUID |
| In-flight repeated submit/retry | Existing busy guard plus droppable submit handler; one call |
| Exit | Clear in-memory snapshots and retain existing recording cleanup |
| Invalid/empty answer | Existing validation, no request or UUID attempt |

UUIDs are owned by PlacementTestBloc, never created in repositories/Dio. This
does not add persistence across process death; the existing start/resume flow
remains authoritative. UI states, errors, dismiss/retry and exits remain intact.

## Plan

- [x] Inspect Bloc/entities/mappers/DTO/Retrofit and verify live public schema.
- [x] Add required request identity and attempt-owned UUID snapshots.
- [x] Regenerate scoped JSON/Retrofit output; consume submit response progression.
- [x] Test request identity, exact key, retries, next question and double tap,
  including audio retry/new recording: 107/107 focused tests pass.
- [x] Format all 14 affected Dart files and pass git diff --check.
- [x] Complete flutter analyze: no issues, 93.1 seconds.

Only focused Placement-related tests. No full suite, APK, device or profile run.

## Files Changed For This Fix

- `pubspec.yaml`, `pubspec.lock`: promote the already resolved uuid 4.5.3 to a
  direct dependency; no version upgrades.
- `lib/features/placement_test/domain/entities/placement_question.dart`
- `lib/features/placement_test/presentation/bloc/placement_test_bloc.dart`
- `lib/features/placement_test/data/placement_test_repository_impl.dart`
- `lib/features/onboarding/data/onboarding_repository_impl.dart`
- `lib/features/onboarding/data/dto/onboarding_dtos.dart` and `.g.dart`
- `lib/features/onboarding/data/api/onboarding_api.dart` and `.g.dart`
- `lib/features/onboarding/data/data_sources/onboarding_remote_data_source.dart`
- `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`
- `test/features/placement_test/data/placement_test_repository_impl_test.dart`
- `test/features/onboarding/data/api/onboarding_api_test.dart`
- `test/features/onboarding/data/onboarding_repository_impl_test.dart`
- `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`: only
  align its unused remote fake with the required interface; no goal behavior.
- This bounded implementation spec.

## Verification

`fvm flutter test test/features/placement_test
test/features/onboarding/data/api/onboarding_api_test.dart
test/features/onboarding/data/onboarding_repository_impl_test.dart
--reporter expanded`: 107 passed, 14 seconds reported by the test runner.
The first run found missing nullable DTO fixture arguments/imports in two test
files; corrected fixtures and reran the entire focused selection successfully.
No delays were added to the new UUID tests: they use state predicates and
explicit request completers. No rendered UI change or visual claim is involved.
Final formatter check: 14 files, zero changes. Analyzer and diff-check pass.
No commit, push, merge or branch switch was performed.
