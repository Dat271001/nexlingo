# Server-Owned Vocabulary Rounds

## Evidence And Scope

The October 17 request and supplied mobile integration document authorize the
breaking change from locally graded topic/game sessions to server-owned word
rounds. OpenAPI `api-docs (2).json` confirms the new routes, schemas and the
module-specific assignment submission bodies. Vocabulary uses an empty body;
Speaking/Pronunciation use `resultRefId`. This supersedes the instant-game scoring/queue contract, not
Flashcards, SRS review, daily missions or placement. CodeGraph inspected existing
routes, repository, Cubit, cache and history callers. No installed Superpowers
or UI specialist skill was found; use the repository's spec/plan/test workflow.

Branch: `feature/minigame-word-rounds`, based on `origin/main-dev` at `29868b3`.
Initial worktree was clean. No commit or push is authorized by this request.

## Approved Core Journey

Practice/Home/topic entry -> topic selection when needed -> ordered playable
words -> start/resume one word -> four server questions -> completed server
result -> refreshed word list, replay or next suggested word. Existing callers
and Back behavior are retained. Old game-type links must route to the supported
word flow, never call removed endpoints or choose a local question generator.

Backend owns question order, grading, score, XP, speed bonus, progress, learning
status and review date. Round answers never submit isCorrect, duration or
resultRefId. Vocabulary assignment submission is separate and sends an empty
body; the server snapshots the completed words. Matching is one word with meaning
options; Fill is text input, not old multiple-choice. Scramble uses server letters/wordLengths and
keeps duplicate tiles distinct by index. Listen auto-plays once per question;
its replay control remains beneath answers, with shared audio ownership.

## Screen Contracts

| Screen | Primary action | Exit / data |
| --- | --- | --- |
| Game entry | Select a topic | Back to caller; existing topic catalog |
| Word list | Play next or any word | Back; server order/status, done/total, optional last score/image |
| Round | Answer current question | Confirm exit; server retains IN_PROGRESS |
| Feedback | Continue after accepted answer | Correct answer and returned XP, no local grade |
| Result | Next word / return | Completed server score, correct count, XP, duration, review/topic data when present |
| History | Open round | One-based response pagination mapped to zero-based request; missing score stays absent |
| Topic summary | Open recent round/word | Server average/XP/frequently wrong words only |

## State And Recovery Matrix

| State | Behavior |
| --- | --- |
| First read | Geometry-matched skeleton; no fake learning values |
| Refresh | Retain list and scroll, reconcile on return |
| Empty | Localized message and Back, no fabricated words |
| Sending | Spinner in selected action, block duplicate answers; keep question visible |
| Failed answer | Transient shared Material banner; retain frozen answer/UUID for retry |
| Retry | Exact round/question/answer/attemptId; no best-effort dropping |
| 8015 / 8011 / 8012 | Fetch round snapshot; reconcile current question or result |
| 8010 / 8003 / 8016 | Leave invalid round and refresh word list |
| 8001 | Return to topic picker with banner |
| Completion pending | Keep last feedback; call complete, idempotent retry |
| Background / exit / account replacement | Stop audio; suppress stale callbacks and clear account-owned state |
| Large text / keyboard | Scroll content, wrapping options, stable footer and 48dp targets |
| Reduced motion | Static transitions; mascot feedback never changes grading |

Null/missing optional fields remain absent, not zero. Unknown/malformed questions
fail safely without submitting. ISO timestamps without offsets are VN wall time;
do not call toLocal/toUtc and shift them by device timezone. Display optional
images through the shared image component. Mascot reacts only to acknowledged
server answers. No continuous decorative animation or new UI framework.

## Approved Assignment Scope

The user confirmed "Lam ca bai tap tu vung" and later explicitly requested
Speaking and Pronunciation assignments too. Include student assignment
lists/details/submissions and immutable vocabulary result snapshots. No Course
screens exist: do not invent course membership screens or teacher flows. Keep
Today Plan and assignment-list entry points connected to the same detail route.

Supported assignment module mapping uses existing screens only:

- `VOCABULARY`: shared word list and word-round flow. Submit an empty body when
  server `canSubmit` and `available` permit it; no local round ID is required.
- `SPEAKING`: `refId` is `scenarioId`; submit the generated report's `sessionId`.
- `PRONUNCIATION`: `refId` is the existing IPA phoneme ID; practice an example
  through the IPA flow and submit the server-returned `practiceId`.

Speaking/Pronunciation submissions POST `{ "resultRefId": <server result id> }`.
Vocabulary submissions POST `{}` per the mobile migration document. See the
October 18 polish spec for the correction to the earlier generic-ID assumption.
Backend-owned availability and graded state control actions; local deadline
comparison must not disable an assignment returned by the API. `GRADED` is
read-only while other server states may submit/resubmit when the endpoint allows.
Unknown module types or missing required identity remain unavailable rather
than being redirected into an unrelated flow. Handle 9014 by refresh and
highlight/scroll missingVocabularyIds; 9015/4001 refresh; 9005 return to
assignment list; 9007/9008 exit inaccessible content; 9013 offer existing
Premium route. Support old submission snapshots when the backend omits them.

## Verification

### Approved UI Refinement

Use server feedback directly on the submitted answer (green/red border, light
tonal background and accessible result icon), no separate feedback card or live
XP/streak line. Keep a small square-constrained spinner until the server responds;
never guess correctness locally. Group the four result rows into one report,
without correct-answer text. History uses compact score/status/date hierarchy.
Assignments have an independent Learning route and Practice entry, no game-catalog
or topic shortcuts. No Pro Max entitlement is introduced yet. Unknown modules
remain unavailable before tapping. Use themed segmented status filters with
horizontal scrolling for small/large-text viewports. Verify feedback, retry,
grouped report, filter requests, supported assignment routes/result IDs,
unavailable unknown modules, route/back behavior and rendered layouts.

Contract tests: payloads, omitted optionals, numeric IDs, question variants,
multi-word scramble, VN dates, pagination, missing/error data and no old calls.
State tests: duplicates, frozen retries, all four answers, complete recovery,
cross-device conflict, resume, disposed/account-changed responses and audio.
Widget/router tests: entry/back, feedback/result, loading/error/empty, list
refresh, 320dp/large text, EN/VI, dark mode. Adapt stale local-scoring/old-picker
expectations; do not skip or weaken tests. Format, analyze touched area and run
affected vocabulary/router/mascot tests. Review rendered captures. No full
suite/build/device/remote CI unless separately requested; report exact results.
