# Contextual Vocabulary Implementation Plan

> For agentic workers: use superpowers:subagent-driven-development with focused
> task review and final whole-branch review. The user authorizes execution
> immediately after planning. Work in the existing checkout, no extra worktree.

**Goal:** Deliver Module 3's live catalog, contextual detail, flashcards, SRS
and four mini-games through the existing authenticated shell.

**Architecture:** Feature-first Retrofit/DTO/data source/repository boundary,
plain domain models, focused route Cubits and domain question/session use cases.
Existing shared player, network, session, theme and notifications remain owners.

**Tech stack:** Locked Flutter/FVM, flutter_bloc, Retrofit/json_serializable,
get_it/injectable, go_router, Material, existing just_audio repository.

**Spec:** docs/superpowers/specs/2026-09-11-contextual-vocabulary-design.md

## Global Constraints

- Branch feat/contextual-vocabulary from main 4bbdeb1; record full base in git.
- No AI Camera, admin APIs, demo production data or backend changes.
- Backend owns XP/streak/status/SRS. Client owns only local game evaluation.
- Stable UUID v4 per evaluation; explicit retry preserves entire payload.
- No automatic POST retry. Auth/session architecture stays unchanged.
- No Dio/DTO/JSON in presentation. No Flutter/Dio in domain.
- Existing playback repository is shared; no new player per card.
- All user-facing authored strings in lib/l10n/arb/app_en.arb and app_vi.arb.
- Use current responsive helpers/tokens and accessible wrapping controls.
- Do not run generation concurrently. Coordinator owns generation and commits.
- Tests use fake adapters/repositories, never mutate production accounts.

## Interface Contract

Domain files owned by Task 1:
`lib/features/vocabulary/domain/entities/vocabulary_models.dart` and
`lib/features/vocabulary/domain/repositories/vocabulary_repository.dart`.

Models have const named constructors and immutable fields:

```dart
enum VocabularyStatus { newWord, learning, reviewing, mastered, unknown }
enum CefrLevel { a1, a2, b1, b2, c1, c2 }
enum ReviewRating { again, hard, fair, good, easy }
enum MiniGameType { listenChoose, wordScramble, fillContext, matchingFlash }
// Each enum exposes backendValue (NEW, A1, AGAIN, LISTEN_CHOOSE etc.).
// Unknown progress status is display-only and never sent as a filter.
// VocabPage<T>(items, page, totalPages, totalElements), hasMore getter.
// VocabularyTopic: required id/nameEn/nameVi; iconUrl, vocabularyCount,
// masteredCount optional.
// VocabularyWord: required id/word; nullable topicId, topicNameEn,
// topicNameVi, ipaTranscription, cefrLevel (String), definitionVi, imageUrl,
// audioUsUrl, audioUkUrl, nuanceNote, progress; typed lists default empty.
// VocabularyExample(sentence, translationVi?), VocabularyCollocation(phrase,
// meaningVi?), VocabularyDialogueLine(speaker?, text, translationVi?).
// VocabularyUserProgress(status, lastReviewedAt?, nextReviewAt?).
// VocabularySummary: nullable total/newCount/learningCount/reviewingCount/
// masteredCount/dueTodayCount, never default unknown counts to zero.
// VocabularyProgress: required id/vocabularyId/word/status; nextReviewAt?,
// lastPracticedAt?, correctCount?, incorrectCount?.
// VocabularyStats: nullable totalXp/currentStreak/longestStreak.
// VocabularyDuePage: required items(List<VocabularyWord>), dueCount, page,
// totalPages, totalElements. Due DTO maps to VocabularyWord without invented
// examples or context; optional detail may be fetched explicitly.
// ReviewReceipt: required vocabularyId; optional previousStatus/newStatus/
// nextReviewAt/intervalDays/xpEarned/totalXp/currentStreak.
// MiniGameReceipt: optional xpEarned/totalXp/currentStreak/newVocabularyStatus/
// levelUp/resultId.
// MiniGameHistoryItem: required id; optional gameType/topicId/topicName/score/
// xpEarned/durationSeconds/playedAt.
```

```dart
abstract interface class VocabularyRepository {
  Future<Result<VocabPage<VocabularyTopic>>> getTopics({int page = 0,
    int size = 20, String? nameSearch});
  Future<Result<VocabularyTopic>> getTopic(int id);
  Future<Result<VocabPage<VocabularyWord>>> getWords({int page = 0,
    int size = 20, int? topicId, CefrLevel? cefrLevel, String? wordSearch});
  Future<Result<VocabularyWord>> getWord(int id);
  Future<Result<VocabularySummary>> getSummary();
  Future<Result<VocabularyStats>> getStats();
  Future<Result<VocabPage<VocabularyProgress>>> getProgress({int page = 0,
    int size = 20, VocabularyStatus? status, bool dueOnly = false});
  Future<Result<VocabularyDuePage>> getDueReviews({int page = 0,
    int size = 20, int? topicId, CefrLevel? cefrLevel});
  Future<Result<ReviewReceipt>> submitReview({required int vocabularyId,
    required ReviewRating rating, required String attemptId,
    required int durationSeconds});
  Future<Result<MiniGameReceipt>> submitGame({required int vocabularyId,
    required MiniGameType gameType, required bool isCorrect,
    required String attemptId, required int durationSeconds});
  Future<Result<VocabPage<MiniGameHistoryItem>>> getGameHistory({int page = 0,
    int size = 20});
}
```

## Task 1: Contract / Data Vertical

Create the two domain files above plus:
`data/api/vocabulary_api.dart`, `data/dto/vocabulary_dtos.dart`,
`data/data_sources/vocabulary_remote_data_source.dart`,
`data/repositories/vocabulary_repository_impl.dart` under the feature.
Tests: `test/features/vocabulary/data/vocabulary_repository_test.dart` and
`test/features/vocabulary/data/vocabulary_contract_test.dart`.

- [ ] Write adapter-driven tests for typed optional context, C2, all page
  formats, failed success envelope, malformed identity, 5xx and submit payloads.
- [ ] Verify behavioral RED with compiling API surface/stub before mapping.
- [ ] Implement Retrofit student-only endpoints and nullable serializable DTOs.
  Data source unwraps through existing error architecture; mapper validates
  actionable ids and pagination. Retain failures, show localized copy in UI.
- [ ] Run focused data tests after coordinator generates code. Assert no DTO
  escapes, no source-string JSON parsing, stable attemptId transmitted verbatim.
- [ ] Review scope and commit `feat: integrate vocabulary backend contracts`.

Example behavioral expectations:
```dart
expect((await repository.getWords(cefrLevel: CefrLevel.c2))
    .dataOrNull!.items.single.exampleSentences.single.sentence, 'A real sentence');
expect(adapter.requests.single.queryParameters['cefrLevel'], 'C2');
expect((await repository.getWord(0)).isFailure, isTrue);
```

## Task 2: Learning / Game State Machines

Create `domain/use_cases/vocabulary_session_loader.dart`,
`domain/use_cases/mini_game_generator.dart`, `domain/entities/mini_game_question.dart`,
`domain/use_cases/attempt_id_generator.dart`,
`presentation/bloc/flashcard_cubit.dart`, `srs_review_cubit.dart`,
`mini_game_cubit.dart`, `vocabulary_revision.dart` under the feature.
Tests under `test/features/vocabulary/domain/` and `presentation/`.

- [ ] Add meaningful failing tests for all four generators, unique distractors,
  missing audio, repeated/case-sensitive target text, punctuation, 3-4 pairs.
- [ ] Implement bounded pool loader and seedable generators outside widgets.
  Generate UUID through secure random v4; no new dependency is necessary.
- [ ] Test then implement reveal/answer/submit/retry/next/result states with
  synchronous duplicate guards, frozen payload/timing, no auto advancement on
  failure, and stale/dispose guards. Use Stopwatch with pause/resume.
- [ ] Matching evaluates one selected word against a meaning, keeps matched
  pairs locked and prevents unresolved submissions from advancing.
- [ ] SRS loads a bounded server queue before mutation, not offset-paginating
  a shrinking queue. Flashcards do not write progress merely on reveal.
- [ ] Successful write increments shared revision once; no optimistic XP.
- [ ] Verify domain/state tests and commit `feat: add vocabulary learning sessions`.

Required retry assertion:
```dart
expect(requests[1].attemptId, requests[0].attemptId);
expect(requests[1].durationSeconds, requests[0].durationSeconds);
expect(requests.length, 2); // one failed explicit submit, one explicit retry
```

## Task 3: Catalog / Progress Presentation

Create `presentation/bloc/vocabulary_home_cubit.dart`,
`vocabulary_list_cubit.dart`, `vocabulary_detail_cubit.dart`,
`vocabulary_progress_cubit.dart`, `vocabulary_audio_cubit.dart` and
`presentation/pages/vocabulary_home_page.dart`, `vocabulary_topics_page.dart`,
`vocabulary_list_page.dart`, `vocabulary_detail_page.dart`,
`vocabulary_progress_page.dart`, `vocabulary_game_history_page.dart` plus
feature-local widgets under `presentation/widgets/`.

- [ ] Test paged loading, 350ms search, stale requests, independent Home failures,
  no fake counters, retry, status/due filters, scoped revision refresh.
- [ ] Implement screens using existing theme/state widgets. Widget constructors
  accept VocabularyRepository and AudioPlaybackRepository, optional topic/word
  id. Navigation uses AppRoutes constants provided by Task 5.
- [ ] Typed context/image fallback and separate US/UK controls; audio tap does
  not open detail. One shared player controlled at route scope. Serialize
  source setup and reject stale operations; background and cover stop audio.
- [ ] Widget tests assert real tap behavior, missing/long content, responsive
  constraints and all captured Flutter errors empty.
- [ ] Verify focused tests; commit `feat: add contextual vocabulary catalog`.

## Task 4: Flashcard / SRS / Four Game UI

Create `presentation/pages/flashcard_page.dart`, `srs_review_page.dart`,
`mini_game_hub_page.dart`, `mini_game_page.dart`,
`presentation/widgets/flashcard_view.dart`, `mini_game_question_view.dart`,
`learning_result_view.dart`. Consume Task 2's published typed state.

- [ ] Test real reveal/rating/tile/pair/replay/answer/retry/exit interactions.
- [ ] Use one shared game shell with feature-local typed question widgets,
  immediate selection/answer feedback, submitted XP only, in-place transitions.
- [ ] SRS has five accessible wrapping ratings. Flashcard flip/reveal 250ms,
  question transition approximately 220ms, reduce-motion respected.
- [ ] Keep answer/error during failed POST, require explicit retry before Next.
  Handle exit confirmation after progress; never erase already submitted data.
- [ ] Verify 320px/large-text games and result layouts, audio/lifecycle and
  no overlapping request/player behavior. Commit focused UI change.

## Task 5: Localization / DI / Router Integration

Modify `lib/l10n/arb/app_en.arb`, `app_vi.arb` and generated localization,
`lib/app/di/modules/network_module.dart`, generated `injection.config.dart`,
`lib/app/router/app_router.dart`, and `lib/features/learning/presentation/learning_page.dart`.
Keep `AppDependencies` constructor compatible, resolving the new registered
repository only when visiting feature routes; no startup vocabulary requests.

Public AppRoutes additions:
```dart
static const vocabulary = '/learning/vocabulary';
static const vocabularyTopics = '/learning/vocabulary/topics';
static const vocabularyWords = '/learning/vocabulary/words';
static String vocabularyTopic(int id) => '/learning/vocabulary/topics/$id';
static String vocabularyDetail(int id) => '/learning/vocabulary/words/$id';
static const vocabularyProgress = '/learning/vocabulary/progress';
static const vocabularyFlashcards = '/learning/vocabulary/flashcards';
static const vocabularyReview = '/learning/vocabulary/review';
static const vocabularyGames = '/learning/vocabulary/games';
static String vocabularyGame(String type) => '/learning/vocabulary/games/$type';
static const vocabularyGameHistory = '/learning/vocabulary/game-history';
```

- [ ] Add all feature copy as `vocab*` ARB keys, natural English/Vietnamese.
  Existing common keys reused. Backend enum raw values never appear as copy.
- [ ] Generate l10n/Retrofit/json/injectable once writers have finished.
- [ ] Add route-tap proof from Learning through live repository boundary to
  topics/detail/game/SRS with fakes only in tests; protected routes remain gated.
- [ ] Account switch remounts Learning owner and clears revision; preserve
  shell destinations and placement/audio behavior.
- [ ] Verify router + Module 1/2 regressions; commit integration.

## Task 6: Whole Feature Review / Delivery

- [ ] Update only affected facts in `docs/product/PRODUCT.md`,
  `USER_FLOWS.md`, `SCREEN_CONTRACTS.md`, `COMPONENTS.md`.
- [ ] Run `fvm flutter gen-l10n` and
  `fvm dart run build_runner build --delete-conflicting-outputs`.
- [ ] Run `fvm dart format lib test`, `fvm flutter analyze`,
  `fvm flutter test test/features/vocabulary`, router regressions and full
  `fvm flutter test` once integrated.
- [ ] Inspect rendered phone/narrow/large-text/tablet states on available target;
  record actual evidence and unavailable physical/backend checks accurately.
- [ ] Run `git diff --check`; review full branch for server truth, request
  lifecycle, media ownership, source scope, generated freshness and usability.
- [ ] Fix Critical/Important findings with targeted regression tests; repeat
  impacted checks. Commit only scoped files, push feature branch and create PR
  against main. Check CI without claiming a run passed before terminal evidence.

## Execution Record

### 2026-09-12 Delivery Review

Implementation base: `4bbdeb1b423888481138af51412f5fd0cd05b174`.
Branch: `feat/contextual-vocabulary`, in the original checkout (no new worktree).

| Task | Execution status |
| --- | --- |
| 1 | Implemented; typed API/DTO/repository tests cover request/response boundaries and malformed data. Data and domain committed as `c6328bd`. |
| 2 | Implemented; four generators, bounded sessions, stable attempts, explicit retry, acknowledgement-only advancement and stale/account guards tested. |
| 3 | Implemented; catalog/progress/media and route-owned state, debounce/paging and responsive widget tests pass. |
| 4 | Implemented; flashcard/SRS and four game surfaces, real tap tests and render review completed. |
| 5 | Implemented; localized English/Vietnamese, generated DI, Learning-shell entry and existing router regressions pass. |
| 6 | Local verification complete: analyzer, focused 116/116, full 636/636, generation freshness, source formatter, profile APK and diff checks pass. Push/PR delivery is tracked separately; authenticated PR creation is currently unavailable. |

The task checklists above describe the planned steps; this dated execution
record records actual implementation and verification rather than claiming
every provisional filename or example test was used verbatim.

Scoped file grouping choices: SRS and flashcards share `flashcard_page.dart`;
game hub and session share `mini_game_page.dart`; progress and history share
`vocabulary_progress_page.dart`; result lives in `vocabulary_session_frame.dart`.
The Learning route now renders Vocabulary Home; the unused existing Learning
page file was not rewritten. Widgets remain feature-local.

Final review found two Important issues, reproduced with six compiling
behavioral RED failures, then fixed with focused GREEN verification:

- Vocabulary POST 401 recovery reuses the existing TokenManager and refresh
  coordinator without replaying a write. Explicit Retry retains its payload.
- A stalled audio source no longer blocks stop/close/handover. A nine-line
  generation guard in the shared playback repository prevents late URL/file
  playback after cancellation; no shared interface or feature behavior changes.

The first read-only review completed. Its follow-up review could not finish
because the reviewer quota was exhausted; the coordinator performed the final
code review and regression verification. No independent post-fix approval is
claimed. Authenticated vocabulary backend writes, physical-device media playback
and measured frame performance remain unverified without a live account/device.

Full evidence and remaining checks:
[delivery verification](../../verification/2026-09-12-contextual-vocabulary.md).
