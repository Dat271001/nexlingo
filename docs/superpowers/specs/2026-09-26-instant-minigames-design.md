# Instant Minigames

## Authorized Change

The supplied brief explicitly replaces the prior server-gated minigame flow.
Existing question generators already evaluate all four mechanics locally. No
backend/data contract, SRS, Placement, Speaking or Payment changes. No available
specialist skill; current product/component rules apply.

## Screen And State Contract

Picker -> existing game/content load -> ready -> local feedback -> 300ms -> ready
or local completion -> replay or existing caller/picker Back. Reduced motion uses
an immediate transition. Pause/background/exit confirmation pauses advancement.
Matching keeps the board until every pair is matched; a wrong pair clears for
another distinct attempt, preserving current rules. Questions are preloaded.

Accepted answers lock current interaction, increment local score and correct/wrong
streaks, allocate one UUID and enqueue frozen data. No submit state, receipt/XP
panel, next CTA, persistence error UI or level-up dialog. Content load/retry and
audio error UI remain. Optional information sheet uses loaded explanation only,
pauses active timing and returns to the same question. No new review feature.

One stable shared mascot is mounted across question/result states. Its local
reaction widget listens to answer counts; its return-to-idle timer never rebuilds
the game body. Correct -> success, 3+ correct -> celebrating, wrong -> encouraging.
Completion uses the same instance. No punitive animation, shake or scale effect.

## Queue Contract

Feature-owned in-memory FIFO, no second repository. Existing submitGame and cache
invalidation remain authoritative. One active POST; a lightweight per-repository
write lane prevents overlap with an in-flight request from a just-disposed game.
Transient timeout/network/server failure retries at 1s then 3s using identical
payload/UUID; after two retries drop and continue. Other failures drop immediately.
No guessed XP. Queue never emits gameplay state. No extra timeout that could
start a duplicate while the underlying POST is still running.

Dispose/account-generation change discards waiting items and cancels backoff;
an already-started request may finish through the existing repository but cannot
update disposed gameplay or the next account. Exit and completion never await
queue drain. No durable/offline service or process-kill guarantee. Optional debug
logs omitted; no identifiers or response content added to logs.

## Plan And Verification

- [x] Inspect all mechanics, API/repository, cache, route, mascot and existing tests.
- [x] Implement independent sync worker, local transitions and scoped reactions.
- [x] Update old blocking expectations; add deterministic queue/game/UI regressions.
- [x] Format/analyze, focused vocabulary/mascot/router tests and widget renders.

No full suite, APK, profile or physical device. Device game-feel/TalkBack/manual
acceptance remains with the user; sub-100ms/FPS targets are not measured claims.

## Verification Results

- Final vocabulary + shared mascot selection: 177/177 PASS, 26s. Includes 21
  instant-game tests, real native controller identity, retry identity/timing,
  serialization, disposal/account safety, completion/replay while pending,
  reduced motion, optional sheet pause/resume and confirmed exit while pending.
- Existing router completion-to-picker tests: 3/3 PASS (Home, Learn, direct).
- `fvm flutter analyze --no-pub`: no issues, 13.6s after fixing two test lints.
- Formatter: all 10 affected Dart source/test files formatted. Diff check PASS.
- Nine widget captures generated under
  `artifacts/ui-review/instant-minigames-2026-09-26/rendered/`. Inspected feedback
  and correct-answer surfaces for all four games and local completion at 320px,
  Vietnamese, text scale 1.6. No overlapping text observed in these samples;
  Matching's two-column board remains scrollable. Captures are layout evidence,
  not device performance evidence. Native execution is tested separately.
- Early development runs caught stale test keys, missing first animation pump,
  and duplicate fake-clock teardown; those runs are not final PASS results.

## Task File Manifest

Paths are relative to the repository; unrelated existing WIP is preserved.

- `lib/features/vocabulary/presentation/bloc/mini_game_cubit.dart`
- `lib/features/vocabulary/presentation/bloc/mini_game_submit_queue.dart` (new)
- `lib/features/vocabulary/presentation/pages/mini_game_page.dart`
- `lib/features/vocabulary/presentation/widgets/mini_game_question_view.dart`
- `lib/features/vocabulary/presentation/widgets/mini_game_reaction.dart` (new)
- `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`
- `lib/l10n/generated/app_localizations.dart`, `app_localizations_en.dart`,
  `app_localizations_vi.dart` (generated)
- `test/features/vocabulary/presentation/mini_game_instant_test.dart` (new),
  `session_cubits_test.dart`, `vocabulary_state_test.dart`,
  `vocabulary_pages_test.dart`
- `test/app/router/app_router_test.dart` (minigame expectation only for this task)
- `docs/product/USER_FLOWS.md` (minigame flow only for this task)
- This spec/plan.

Manual QA: game feel at 300ms, real audio, TalkBack, dark mode on a device, weak
network, repeated exit/re-entry and normal Home/Progress reconciliation. Pending
items are intentionally best effort and are not durable across feature disposal
or process death. No physical device, backend, APK/profile, full-suite or git
publication actions were performed for this task.
