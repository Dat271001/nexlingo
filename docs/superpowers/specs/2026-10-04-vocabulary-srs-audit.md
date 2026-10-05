# Vocabulary SRS Audit

## Authority And Audit

The user's October 4 brief approves this scoped audit and implementation.
Contract inspected: D:/backend_new.json (October 3, latest local OpenAPI; the
task attachment contains only the brief). All four SRS endpoints already exist.
Summary and progress are server reads, due queues bypass cache, all five ratings
serialize backend enums, and submit validates UUID/identity. Retry already freezes
the entire payload. Mini-game writes map newVocabularyStatus and invalidate
summary/progress/topic/word caches. No client SM-2 or local due determination found.

Before this change, exploration flashcards only reveal/advance and never mutate
mastery. SRS is a separate route using the same card. Existing completion is
batch-only, not daily mastery. NEW first-exposure mutation was ambiguous in the
contract/code. The user explicitly confirmed in this task that NEW flashcards
also submit ratings. Both modes now share assessment, differing only in queue
source (catalog/topic/word vs server due queue). No automatic GOOD rating.

## Journey And Screen Contract

| Surface/state | Behavior |
| --- | --- |
| Overview | Existing blue summary, real learning/reviewing/mastered/due counts; review due words or learn new words. Review destination never silently opens dictionary. |
| Progress/topics/detail | Keep server status/due filters, topic count ratio, null progress without fabricated NEW; mastered stays inspectable. |
| Review loading/failure | Card skeleton; transient shared error banner and retry. No broken blank card. |
| Empty due queue | All due words reviewed, learn-new CTA, optional queue refresh. |
| Review front | Word/IPA/audio/recall prompt, explicit reveal, no answer/image clue. |
| Review back | Definition/context when provided, IPA/audio, five compact accessible ratings. Reveal is presentation only. |
| Submitting/failure | Synchronous lock; keep card and selected rating; retry same UUID/rating/id/duration; no automatic POST replay. |
| Accepted | Backend status/interval/XP feedback for 500ms, then advance automatically. Timer pauses while hidden/backgrounded and cancels on dispose. |
| Final card | Reviewed count and sum of returned XP only; batch-complete wording, Done/back, refresh due queue. |
| Learning cards | User-approved ratings through the same submit endpoint, never mastery on flip. Existing catalog/topic/word selection and exits retained. |

Use existing tokens, card, skeleton, banners and route frame. Ratings wrap at
small/large-text sizes with 48dp targets, labels plus restrained semantic accents.
No new dependency, persistence semantics, backend mutations or unrelated UI.

## Implementation Plan

1. Keep verified data integrations; improve SRS state timing/automatic progression
   and preserve frozen retry, server receipt and queue count.
2. Improve shared card faces and focused review controls/loading/empty/results;
   add missing overview counters and clear actions using existing components.
3. Add focused contract/state/widget tests, format changed Dart, generate l10n,
   run analyzer and vocabulary tests, then diff-check. No build/device/emulator,
   commits or push. Static-only verification as requested; no visual QA claim.

## Files Changed In This Increment

- Data: vocabulary_repository_impl.dart validates inconsistent due-count/items.
- State: srs_review_cubit.dart; flashcard_cubit.dart replaced by the shared
  word_session_state.dart (the obsolete reveal-only controller is removed).
- Pages: flashcard_page.dart, vocabulary_home_page.dart,
  vocabulary_topics_page.dart, vocabulary_progress_page.dart.
- Widgets: flashcard_view.dart, review_rating_controls.dart,
  vocabulary_session_frame.dart. Next-card fade is 220ms, isolated and disabled
  for reduced motion; card identity and flip state reset together.
- Localization: app_en.arb, app_vi.arb and all three generated localization files.
- Tests: vocabulary_contract_test.dart, srs_review_cubit_test.dart,
  srs_review_page_test.dart, vocabulary_state_test.dart, vocabulary_pages_test.dart,
  learning_overview_test.dart, widgets/flashcard_view_test.dart,
  vocabulary_games_ui_test.dart. The last only fixes an existing unsafe AppBar
  title cast to locate the rendered Text inside the shared wrapper.
- Docs: this spec, USER_FLOWS.md, SCREEN_CONTRACTS.md and COMPONENTS.md.

## Follow-Up: Compact Recall Card (User Approved)

The latest request supersedes reveal-before-rating: both modes use a 250-320dp
card with a persistent flip hint, no recall prompt/reveal button, and an answer
input plus Check below it. Check only reveals; input never grades or mutates SRS.
All five ratings are available from the front and back. Only in-flight/accepted
submissions lock them. Failure clears selection styling and keeps the card.
Errors use the shared transient banner without retry actions or in-page retry
buttons; initial-load recovery uses pull-to-refresh. No full-app banner API change.

Runtime 404/code 8005 explicitly means missing learner vocabulary progress, not
a missing HTTP route. Mobile sends vocabularyId, not progressId. Local OpenAPI
has no standalone learner progress-creation endpoint; do not invent one or call
mini-games to initialize it. Keep user-approved first-learning ratings, mapping
8005 to localized feedback without claiming the backend defect is resolved.
Re-tapping the same rating retries the frozen UUID/payload. After explicit 8005,
a different rating starts a new attempt; after an ambiguous failure, ask for the
previous rating in an actionless banner instead of silently changing a pending
write. No automatic POST replay or artificial progress/XP.

Implementation: update state/data mapping, compact card and input, l10n, then
focused state/contract/widget checks and scoped analyzer. No device/build/commit.

### Follow-Up Verification

- 81 focused state, contract, card and page tests pass.
- Scoped analyzer (Vocabulary code/tests and localization): no issues.
- Widget-render capture run: 19 tests pass. Inspected 390px Vietnamese front
  and 320px Vietnamese large-text back; card/input/ratings remain non-overlapping.
  Captures are local under .dart_tool/recall-card-review, not tracked artifacts.
- Formatting and diff checks pass. No build, device test or real backend writes.

## Latest Follow-Up: Meaning Check Border

User explicitly requests local comparison on Check, superseding reveal-only
feedback. Empty/whitespace input disables Check. Keyboard Done only dismisses the
keyboard; it never reveals or checks. Only pressing Check reveals the answer and
compares against definitionVi, ignoring case and extra whitespace, preserving
accents. Per the latest user example, a full alternative separated by comma,
semicolon, slash or newline also matches; arbitrary partial phrases do not.
Match uses the existing success border;
mismatch uses error border only (no fill change, message or banner). Missing
definition stays neutral, never invents correctness. Edits and next card reset
the border. Check never submits ratings, grants XP or changes SRS progress.
Implementation stays page-local; verify focused widget tests and scoped analyzer.

## Follow-Up: In-Button Submission And Dedicated Result

Latest user request: keep submission feedback inside the selected rating, lock
all five ratings in flight, remove the appended loading/receipt area, and show
a more lively result screen using the existing mascot. No suitable installed
Superpowers/UI specialist is available; use the repository component contracts.

Clarification asked about per-card versus batch result. Until answered, preserve
the existing automatic queue progression and batch-only completion; do not add
a mandatory per-card result/Continue step. The result replaces the entire study
screen within its existing route, so Back/Done returns to the actual caller and
Study Again reloads without stacking routes or resubmitting accepted ratings.

States: selected button owns a compact shared circular loader; other ratings
and recall input are disabled. Accepted state keeps the existing short transition
without a receipt panel. Failure stops loading and re-enables controls, retains
the card/input, and uses the existing actionless error banner. Completion uses
one celebrating mascot, completion heading, equal statistic cards for reviewed
count and backend XP when supplied, Done and existing repeat/check-more actions.
No inferred accuracy, mastery, XP or additional backend calls. Keep reduced-motion,
small-screen/large-text support and lifecycle pause/disposal behavior.

Plan: isolate button loading; replace only flashcard completion presentation
(leave mini-games unchanged); add focused button/result/navigation assertions,
format, scoped analyze and widget captures. No build or device test.

Verification: 51 focused review Cubit/page and vocabulary page tests pass,
including stable in-button loading, all rating locks, failure unlock, hidden
inline receipts, next-card reset, completion/replay/Done navigation and missing
XP. Scoped analyzer is clean; formatter and diff check pass. Inspected widget
captures at 390px Vietnamese, 320px Vietnamese with 1.6x text and 360px English
submission. Result content wraps and remains scroll-accessible; the shared AppBar
uses its normal title ellipsis at large text. Captures are local under
.dart_tool/flashcard-feedback-review. No build/device run or backend mutation.

## Follow-Up: Quiet Empty Review

User requests no Learn New Words or Check More Reviews buttons on the empty
review screen. Center its existing icon/title in the available body below the
AppBar, retain pull-to-refresh, and use Back instead of Close throughout review.
Also omit Check More Reviews on review completion; Done/Back remain its exits.
Learning-card replay and mini-game Close behavior are unchanged. Reuse the
session frame with opt-in body centering/back leading; preserve its active
session exit confirmation and lifecycle handling. Verify empty/complete states,
navigation and small-screen layout with focused widget checks.

Verification: 43 focused review/vocabulary page tests pass, including centered
empty states at 320px/1.6x text, 390px portrait and 844px landscape, absence of
removed actions and Back navigation. Scoped analyzer has no issues; formatter
and diff check pass. Inspected Vietnamese 390px and 320px/1.6x widget captures
under .dart_tool/flashcard-empty-review. No build or device test.

## Earlier Audit Verification Details

- All 215 Vocabulary tests passed after implementation/fixture fixes.
- After adding the isolated next-card fade, all 45 affected card/page tests passed.
- Full flutter analyze: no errors/warnings, eight pre-existing info lints in
  Profile external-link tests (seven dynamic calls) and Roadmap test imports.
  Its exit code is 1 due to those existing infos; no clean full-analyze claim.
- Scoped flutter analyze for Vocabulary code/tests and localization: no issues.
- Changed Dart formatting and git diff --check passed.
- No real backend mutation, device/emulator run, Flutter build, commit or push.
  Widget layout checks cover 320-430px and large EN/VI text, but no manual rendered
  UI or device performance verification is claimed.
