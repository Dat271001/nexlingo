# Adaptive Learning v2 and Vocabulary Review v2

Date: 2026-11-25. Branch: `feature/speaking-performance-stability`.

Implemented on the existing branch without commits, pushes, SDK upgrades, new
dependencies, CI changes, or backend changes. The worktree was clean at task start.

## Implemented

- Today Plan understands `SKILL_REFRESH` and optional recall, need, mastery,
  predicted-correctness and grammar metadata. Optional malformed metrics stay
  absent, not zero. Recommendations retain backend order and versions. Recall
  has concise EN/VI copy; internal algorithm fields are not exposed.
- Speaking recommendations with `ROADMAP_NEXT` use the existing typed scenario
  destination. Home scenery/layout and other activity destinations are retained.
- Vocabulary supports `PROFICIENT` throughout the shared status model, labels,
  server-side filters, summary DTO and persisted cache. `masteredCount` stays
  inclusive; `proficientCount` is never added to it. Unknown status values remain
  unknown in domain logic and use the documented MASTERED-equivalent display.
- Scheduled review routes now use the server-driven review engine. Legacy
  flashcards, idempotent `attemptId`, word rounds and assignments remain separate
  and functional. The legacy flashcard exit confirmation is retained. Leaving
  review v2 preserves recovery instead of completing the session.
- Word detail offers Known Check for unlearned words and an independently loaded,
  expandable word history with status, recall, next review and recent answers.

## API Coverage

Authenticated Retrofit/Dio uses the existing API origin and `/api/v1` prefix.
All seven operations under `/gamification/vocabulary-reviews` are implemented:

| Method | Path | Purpose |
| --- | --- | --- |
| POST | `/sessions` | Start/resume, optional words/topic |
| GET | `/sessions/{id}` | Recover authoritative state |
| POST | `/sessions/{id}/exercises/{position}/hint` | Server hints |
| POST | `/sessions/{id}/exercises/{position}` | Server grading |
| POST | `/sessions/{id}/complete` | Official summary |
| POST | `/known/{vocabularyId}` | One-word Known Check |
| GET | `/words/{vocabularyId}/history` | On-demand word evidence |

Implemented exercises: LISTEN_PICK_WORD, LISTEN_PICK_MEANING, IMAGE_PICK_WORD,
PICK_IPA, MATCH_PAIRS, SCRAMBLE, CLOZE_PICK, COLLOCATION_PICK, DIALOGUE_FILL,
PICK_CORRECT_USAGE, TYPE_FROM_MEANING, DICTATION and CLOZE_TYPE.

## Reliability and Synchronization

- Typed domain objects contain no JSON parsing. The mapper interprets documented
  dynamic question/hint payloads and rejects malformed identities and positions.
- Start, hints, answer submission and completion are single-flight. Choice sends
  keys; matching sends vocabulary IDs and keys; typing preserves entered content.
- A monotonic Stopwatch measures responses. Typing freezes at the first
  meaningful character. Retried submissions retain the original payload/time.
- An uncertain answer is reconciled with GET before replay. An already graded
  answer is displayed without resubmission. Backend `nextPosition`, not list
  indexing, drives progression. Completion is explicit and idempotent.
- Recovery persists only a session ID, scoped by account and Known Check word.
  Account changes/disposal ignore late Cubit results. No offline submission queue.
- Accepted answers invalidate statistics; final per-word results invalidate
  affected word snapshots and vocabulary aggregates. Recovered grades and
  official completion also invalidate relevant snapshots. No client XP addition.
- Existing VocabularyRevision and route-return refresh update word detail,
  vocabulary, Home/Today Plan and progress without introducing global polling.
- 9600 shows no-due state; 9601 clears invalid recovery; 9602/9603 reconcile once;
  9604 leaves the exercise usable; 9605 preserves editable input; 9606 triggers
  word-state refresh. Failed completion remains retryable, with no recursive loop.
- Existing authentication refresh is reused; an unauthorized mutation is not
  automatically replayed. Failures use the app's shared notification component.

## UI and Performance

Uses the shared blue AppBar, theme/spacing, image boundary, audio owner and EN/VI
localization. The CTA stays above the keyboard; long exercise content scrolls.
Server feedback includes correctness, expected text/pairs, rating, XP and word
transitions; long exercises scroll to feedback after submission. Hints restore
from the server and are unavailable in Known Check. Repeated scramble letters
have distinct identities; matching can be corrected before submission.

Audio stops on route/background changes and exercise transitions. Missing audio
does not reveal a word fallback. Unsupported exercises cannot submit or skip.
No per-millisecond UI updates, list-item history requests, local scheduling or
grading engine. History is lazy; input rebuilds are confined to the exercise/CTA.

## Contracts and Compatibility

Sources: the two `mobile_changes_2026-11-24_*.md` documents and
`D:/api-docs (14).json`. Change documents define dynamic payload behavior and FSRS;
OpenAPI defines transport. Legacy SM-2 wording does not produce a client algorithm.
Legacy FAIR remains readable but is not a review-v2 rating choice. Older cached
summaries without proficientCount continue to decode. No material contract
unknown remains blocking implementation; real responses still require owner QA.

## Changed Areas

- `lib/features/adaptive_learning/`: reason entities, mapping and presentation.
- `lib/features/vocabulary/`: status/summary/cache, review API/mapper/repository,
  recovery, session Cubit, exercise/summary/history UI, detail and route integration.
- `lib/app/di/`: registrations and generated injection configuration.
- `lib/l10n/`: EN/VI resources and generated localization.
- `test/features/vocabulary/`, `test/features/adaptive_learning/`, and
  `test/app/router/app_router_test.dart`: contract, recovery, state, interaction,
  localization, layout and navigation regressions. No tests skipped.

## Verification

Pinned SDK: `C:/Users/HP/fvm/versions/3.44.2/bin/`. Commands below use its executables.

```text
dart run build_runner build
flutter gen-l10n
dart format lib/features/vocabulary lib/features/adaptive_learning lib/app/di/modules/network_module.dart test/features/vocabulary test/features/adaptive_learning test/app/router/app_router_test.dart
dart format --output=none --set-exit-if-changed <38 changed/new Dart files>
flutter analyze --no-pub lib/features/vocabulary lib/features/adaptive_learning lib/app/di/modules/network_module.dart lib/l10n test/features/vocabulary test/features/adaptive_learning test/app/router/app_router_test.dart
flutter test --no-pub test/features/vocabulary test/features/adaptive_learning test/features/home test/features/progress test/app/router/app_router_test.dart test/shared/widgets/network_image_boundary_test.dart --reporter expanded
flutter test --no-pub --dart-define=REVIEW_CAPTURE=true test/features/vocabulary/presentation/review_v2_widget_test.dart test/features/vocabulary/presentation/vocabulary_progress_test.dart test/app/router/app_router_test.dart --name "fits|choice selection|typing remains|scramble uses|tap matching|history loads|empty due|unsupported|missing listening|known-check|proficient filter|review v2|legacy flashcards" --reporter expanded
git diff --check
```

Code generation and localization generation succeeded. Initial validation found
and fixed the new-status switch, an async setState callback, a feedback-label
import, and outdated route fixtures/assertions. The 686-test feature/navigation
run and 55-test targeted UI/navigation run passed before final combined checking.
Final combined verification: **985 tests passed**, scoped analyzer **no issues**,
format check **38 files, zero changes**, and `git diff --check` passed.
Logs: `artifacts/adaptive-v2-release-tests.log` and
`artifacts/adaptive-v2-final-analysis.log` (local, ignored).

Automated layout tests cover all 13 exercises at 320px/1.6x VI, 390px/1x EN and
800px/1.3x VI, plus keyboard insets. Rendered matching, typing and choice images
were inspected under `artifacts/ui-review/adaptive-v2/`. These are test renders,
not real-device validation. No APK/IPA build, emulator, authenticated live API
request or full-repository suite was run. Remote CI/CD has not been run here.

## Owner QA

- Confirm real due sessions, 9600/no-due state and a topic-scoped entry.
- Exercise all 13 types with real audio/images, long translations and six pairs.
- Use hints, disconnect during submission, retry and confirm no duplicate XP.
- Leave/reopen a session, restart the app, then test expired and completed recovery.
- Test Known Check success, incorrect response and already-scheduled 9606.
- Verify PROFICIENT filtering and inclusive mastered totals against backend data.
- Return to Home/Today Plan/progress and verify refreshed authoritative values.
- Check EN/VI, system font enlargement, keyboard, background audio and account switch.

No unrelated failing tests were identified in the executed scope. Runtime network
latency, real-device media behavior and production backend compatibility remain
unverified; they are not claimed as passed.
