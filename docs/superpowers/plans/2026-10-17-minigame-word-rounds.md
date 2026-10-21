# Word Round Migration Plan

- [x] Inspect contract/OpenAPI, CodeGraph call paths and product/design rules.
- [x] Create branch from current remote main-dev; preserve clean base.
- [x] Confirm assignment scope and navigation boundary; extend supported module
      mapping to Vocabulary, Speaking and Pronunciation from verified API data.
- [x] Add typed round/word/history models, mapper and repository contracts/tests.
- [x] Implement server-owned state machine with frozen attempts and recovery.
- [x] Replace live entry/round/result/history routing and responsive UI.
- [x] Implement assignment detail/navigation and module-specific submission
      for Vocabulary, Speaking and Pronunciation using existing module screens.
- [x] Remove obsolete live mini-game calls; update affected tests/docs.
- [x] Format, scoped analyzer/tests, rendered review, diff check and final report.

## Verification (2026-10-17)

- Branch: `feature/minigame-word-rounds`, from `origin/main-dev` at `29868b3`.
- Scoped test run: `fvm flutter test --no-pub --concurrency=2 test/features/vocabulary test/app/router/app_router_test.dart`: 404 passed.
- After final scramble-slot polish: `fvm flutter test --no-pub test/features/vocabulary/presentation/word_round_pages_test.dart --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=build/word-round-review`: 17 passed.
- Scoped analyzer: vocabulary feature, network DI, app router and corresponding tests: no issues.
- Dart formatter: scoped 98-file check passed; final two edited files formatted again.
- Rendered review: question/result, assignment and submission captures in `build/word-round-review`; 320dp/1.6x Vietnamese light and 390dp English dark layouts. Scramble slots now have visible borders and stable 48dp targets; widget tests verify placement/removal without submitting.
- `git diff --check`: passed.
- No full-suite run, build, live-backend/device verification, remote CI, commit or push. CI success is not claimed from scoped local checks alone.

## Follow-up UI Refinement

- [x] Inline server-owned answer feedback, 16dp circular spinner, no live XP/streak or separate answer card.
- [x] Compact result metrics, one four-game report card, no correct-answer recap; refreshed history layout.
- [x] Separate Practice assignment entry and `/learning/assignments` routes, legacy redirects, themed segmented filters; no new entitlement rule.
- [x] Supported assignment modules open existing Vocabulary, Speaking or IPA
      flows; unknown/missing module identity remains unavailable.
- [x] 36 focused widget/Practice tests passed with screenshot capture; 4 focused router tests passed (word-round callers plus independent/legacy assignment routes).
- [x] Scoped analyzer clean; 9-file formatting check unchanged; `git diff --check` clean. Reviewed screenshots in `build/word-round-polish`, including 320dp/1.6x and dark result layout.
- Fixed a stale Practice navigation test to settle the scroll and assert hit-testability before tapping; destination assertions remain intact.

## Assignment Integration Follow-up (2026-10-18)

- [x] Submit `resultRefId` for Speaking/Pronunciation and an empty body for
  Vocabulary (corrected October 18); preserve the
      completed round ID, Speaking session ID, or IPA `practiceId` as returned.
- [x] Make overdue status presentation independent from local deadline gating;
      backend availability remains authoritative.
- [x] Add focused checks for module routing and completed-result identity.
