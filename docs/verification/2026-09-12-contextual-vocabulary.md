# Contextual Vocabulary Delivery Verification

Date: 2026-09-12. Branch: `feat/contextual-vocabulary`.
Implementation base: `4bbdeb1b423888481138af51412f5fd0cd05b174`.
Verified production-code head: `63ad07f` (subsequent delivery documentation does
not change production code). Work remained in the original repository checkout.

## Implemented

Module 3 replaces the Learning placeholder with Vocabulary Home, topics,
server search, A1-C2 filtering, pagination, contextual word detail, flashcards,
bounded due SRS review, progress/history, and four mini-games. Production uses
the existing authenticated backend; fake data exists only in tests.

AI Camera was intentionally excluded from the Module 3 implementation scope.
No admin, curriculum, offline synchronization, local award formulas or new
auth/backend contracts were introduced.

## Files And Architecture

- `lib/features/vocabulary/data/`: Retrofit API and generated client,
  serializable typed DTOs, remote data source, Result/AppFailure repository.
- `lib/features/vocabulary/domain/`: immutable models, repository interface,
  UUID generator, bounded session loader and typed game question generator.
- `lib/features/vocabulary/presentation/`: route Cubits, pages, account-keyed
  route entry, and private-to-feature rendering/session/audio widgets.
- `lib/app/di/modules/network_module.dart` and generated DI: lazy vocabulary
  registration using the existing authenticated Dio/TokenManager/coordinator.
- `lib/app/router/app_router.dart`: Learning entry and vocabulary routes;
  existing shell indexes, labels, redirects and NavigationRail preserved.
- English/Vietnamese ARBs and generated localization: all authored feature copy.
- Shared `audio_playback_repository_impl.dart`: nine-line generation guard for
  stale source loads; no interface change or recording behavior change.
- `test/features/vocabulary/`, existing router/audio tests, concise product
  documents, spec/plan execution record and this report.
- `.gitignore`: local vocabulary screenshot PNGs excluded. Existing environment
  files, dependency versions, workflows and platform configuration unchanged.

Catalog/search/detail/progress Cubits own paginated display state. Session Cubits
own reveal, evaluation, acknowledgement, timing and explicit retry. Account
revision guards suppress stale awards. No Dio/DTO crosses into presentation.

## API Mapping

Declared OpenAPI inspected 2026-09-11 at the production Azure `/v3/api-docs`.
The exact URL and DTO field mapping are in the
[design](../superpowers/specs/2026-09-11-contextual-vocabulary-design.md).

| Endpoint | Consumer |
| --- | --- |
| GET `/api/v1/topic`, `/api/v1/topic/{id}` | Home/topics/topic-scoped catalog |
| GET `/api/v1/vocabulary`, `/api/v1/vocabulary/{id}` | Search/detail/flashcards/question pools |
| GET `/api/v1/gamification/vocabulary-summary` | Vocabulary Home summary |
| GET `/api/v1/gamification/stat` | Server XP/streak presentation |
| GET `/api/v1/gamification/vocabulary-progress` | Continue preview and paginated progress |
| GET `/api/v1/gamification/vocabulary-reviews/due` | Bounded review queue loaded before mutation |
| POST `/api/v1/gamification/vocabulary-reviews/submit` | Explicit AGAIN/HARD/FAIR/GOOD/EASY rating |
| POST `/api/v1/vocabularies/minigames/submit` | Explicit evaluated answer |
| GET `/api/v1/gamification/minigame-results` | Paginated game history |

Optional display fields remain nullable, not fabricated zero/NEW values. Identity
and page metadata are validated. Server receipts alone supply awards/status.
Both writes freeze UUID, answer/rating and duration across explicit Retry.
401 recovery refreshes credentials through the existing coordinator, but never
replays the POST automatically. Refresh failure uses existing session expiration.

## UI And Games

- Home prioritizes due review when the backend reports it; otherwise learning.
- Catalog uses 350ms server-search debounce, lazy rows and explicit page retry.
- Detail shows available context, image fallback, and separately labeled US/UK
  audio. Audio controls do not accidentally open the word route.
- Flashcard exploration never writes progress on reveal. SRS waits for server
  acknowledgement before advancing and does not paginate a shrinking due queue.
- Listen & Choose uses actual catalog audio and unique word distractors.
- Word Scramble preserves spaces/punctuation, requires a usable target hint,
  and uses accessible tap/return/reset/check tiles.
- Fill in Context blanks whole-word case-insensitive matches in real examples.
- Matching uses three or four unique real pairs; matched pairs stay locked.
  Failed pair evaluations retain their attempt identity through retries.
- Immediate answer feedback is distinct from confirmed server awards. Reveal
  uses 250ms motion, question transition about 220ms, and feedback about 240ms;
  reduced-motion settings suppress these effects. No frame-rate claim is made.

Reused: ThemeData, AppColorScheme, AppSpacing/AppRadius, shared loading/empty/error
presentation, existing audio playback repository, authenticated transport,
localization, SessionBloc/router and current notification infrastructure.
No new global design-system abstraction or player per card was added.

## Tests And Rendered Review

Tests cover typed payload/envelope/page mapping; malformed identifiers; unknown
progress values; bounded generation and queues; unique distractors; frozen retry;
duplicate locks; acknowledgement-only next; account/disposal guards; search races;
loading/failure retention; actual route taps; flashcards and all four game controls.

Rendered widget evidence covers Vietnamese surfaces at:

| Viewport | Text scale |
| --- | --- |
| 390 x 844 | 1.0 |
| 320 x 568 | 1.0 |
| 320 x 568 | 1.6 |
| 1024 x 768 | 1.0 |

Home, detail, SRS, matching, scramble and listening states were captured with
Flutter fonts, scrolled, and required an empty captured Flutter error list.
Context-choice large-text rendering and real error/retry/loading interactions
have focused widget tests. PNG evidence was inspected for readable wrapping,
constrained tablet layout and unclipped controls. Capture uses test fixtures,
not an authenticated device or proof of live media/CDN availability.

Regenerate local PNG evidence with:

```powershell
fvm flutter test test/features/vocabulary/presentation/vocabulary_pages_test.dart --dart-define=VOCAB_CAPTURE=true
```

PNGs stay locally in `artifacts/vocabulary-ui/` and are ignored by Git.
The larger proposed visual matrix (including 360/430 widths and a dedicated
dark-theme render pass) was not independently inspected in this delivery pass.

## Review Findings And Fixes

The initial independent read-only review found two Important issues. Six new
tests compiled and failed behaviorally before the corresponding production fix:

1. Each submission endpoint refreshed zero times after 401 instead of once.
   Fixed by vocabulary-only recovery through the existing refresh coordinator,
   preserving the original failure and requiring explicit POST Retry. Added
   refresh-failure expiration and stale-account tests for both endpoints.
2. Stop/close waited on a source that never became ready; shared URL/file loads
   could invoke `play()` after stop. Fixed ownership release plus stale-source
   generation guards. Tests also cover handover without readiness and retaining
   the current owner's playback when an old owner closes.

All focused regression tests now pass. Additional self-review fixed an
unanswerable scramble with no meaning/image hint (behavioral RED then GREEN).
No remaining Critical/Important issue was identified by the coordinator's
post-fix review. The independent follow-up reviewer hit its quota, so a second
independent approval is not claimed.

## Final Verification

| Command/check | Observed result |
| --- | --- |
| `fvm flutter gen-l10n` | PASS |
| `fvm dart run build_runner build --delete-conflicting-outputs` | PASS; two cached outputs reported as same |
| `git diff --exit-code -- lib test android ios linux macos web windows` after generation | PASS; no generated/source drift |
| `fvm dart format --output=none --set-exit-if-changed lib test android ios linux macos web windows` | PASS; 379 files, zero changed |
| `fvm flutter analyze` | PASS; no issues |
| Vocabulary + router + shared playback focused suites, with capture enabled | PASS; 116/116 |
| `fvm flutter test` | PASS; 636/636 on final production tree |
| `fvm flutter build apk --profile --flavor development -t lib/main_development.dart` | PASS; rebuilt final production tree, 79.3 MB APK |
| `git diff --check` including whole implementation range | PASS |

The workflow's exact root formatter command (`dart format ... .`) was attempted
but directory enumeration failed inside an old ignored `.superpowers/.../gradle-home`
cache on this Windows checkout. No source formatting error caused that failure.
All tracked Dart sources reside in the explicitly checked directories above.
The ignored cache and CI workflow were not changed; clean-checkout CI remains
the final independent gate.

## Runtime Limits And Delivery

- No live Module 3 account credentials were supplied, so no authenticated SRS or
  mini-game writes were made against production. Real duplicate-id handling,
  award persistence and backend data quality still need an authorized E2E pass.
- No live physical-device verification or profile frame-time measurement was
  performed. Device audio lifecycle and actual external media availability
  remain runtime checks, not proven by adapter/widget tests.
- No additional backend schema gap was established during implementation.
  Missing optional content is handled honestly; no learning data is invented.
- GitHub CLI is not installed in this environment; authenticated PR API access
  was unavailable during delivery. Do not interpret branch push as PR creation
  or a green GitHub Actions result. The configured workflow runs for PRs, main,
  develop and `feature/**`, not a standalone push to `feat/**`.

## Suggested Pull Request

Title: `feat: add contextual vocabulary learning and mini-games`

Base: `main`. Head: `feat/contextual-vocabulary`.

Summary: replace the Learning placeholder with the live vocabulary catalog,
typed context/audio, flashcards, server SRS, progress and four mini-games; preserve
server-owned awards and stable attempt retry; reuse shared auth/audio; include
English/Vietnamese, routing, responsive and lifecycle regressions.

Verification: analyzer PASS, focused 116/116, full 636/636, profile APK PASS,
generated freshness PASS, source formatter and diff checks PASS. Note the runtime,
visual matrix and independent-review limitations above. Do not auto-merge before
the clean-checkout CI gate is available and successful.
