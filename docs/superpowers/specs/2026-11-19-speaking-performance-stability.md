# Speaking Performance and Stability

## November 23 Backend History Status

User-approved contract update from `D:/api-docs (13).json`: GET reports includes
COMPLETED, EVALUATING and EVALUATION_FAILED sessions; ongoing and untouched ended
sessions are excluded by the backend. GET active still includes ongoing and
evaluating/failed sessions. Only backend ONGOING candidates can be resumed.

Discovery -> practice -> End -> pending report -> Back -> history -> report
remains the existing journey. Show localized history status and scores only for
COMPLETED; absent/future status is unknown, never inferred as completed. Pending
and failed rows open the existing report screen with bounded reads and explicit
retry. No mutations occur from listing history. Backend-confirmed End/report
status must immediately invalidate stale ongoing list entries. Refreshing
discovery or selecting Ongoing reloads active sessions; journal data remains for
recovery only. Preserve existing error/retry, pagination, empty states and the
newest-backend-session resume rule. Compact wrapping status labels use existing
theme roles, not new cards or loading loops.

Verify DTO statuses/null scores, live End -> no resume candidate, mixed backend
active states, discovery refresh, history navigation and narrow/large-text rows.
Run formatter, analyzer, Speaking tests and widget-render review; no app build.

Verification: 352 Speaking tests passed; the nine DTO tests passed again after
the analyzer's null-aware-map lint fix. `flutter analyze --no-pub lib test` and
`git diff --check` passed. Eight status widget cases passed at 390px/1x and
320px/1.6x; inspected completed/pending/failed renders under
`artifacts/ui-review/speaking-history-status-2026-11-23`. No app build or live
backend/device acceptance was performed.

## November 20 User Correction

- Speaking errors call the existing `AppNotification.showError`; remove the
  custom MaterialBanner UI. Retry stays on existing page controls, in accordance
  with the shared error policy. Notification ownership must not dismiss another
  feature's newer notification.
- Empty learner messages show the existing animated typing dots only while
  processing. Finished or interrupted turns with no server transcript show a
  localized unavailable label, never a waveform or fabricated transcript.
- A completed immediately following AI turn is sufficient evidence of a processed
  student input; independent pending evaluation must not block the next turn.
  Preserve server statuses and actual late transcripts.
- Backend samples previously contained empty `transcriptText`; request current
  input and transcript SSE payloads to distinguish server omission from parsing.
  Do not introduce simultaneous native STT/recording without a verified contract.

Verification: 337 Speaking tests passed, `flutter analyze --no-pub lib test`
passed, and `git diff --check` passed. Inspected widget-rendered screenshots of
the shared error notification and learner pending/unavailable/received transcript
states at 390px. Device/backend behavior still needs the user's Android check;
no application build was run.

## Approval and Scope

The attached production-performance task authorizes implementation on
`feature/speaking-performance-stability`, based on `origin/main-dev`.
Preserve backend-owned session/turn states and existing routes. No new packages,
commits, publishing, device builds or manual UI testing.

## Journey and State Contract

Discovery -> scenario -> guarded Start/recover -> greeting -> record -> retained
multipart input -> transcript/text snapshots -> audio -> next turn -> End/report.
History and foreground restoration reuse read-only report reconciliation.

| State | Presentation and ownership |
| --- | --- |
| Start/upload uncertainty | Original operation key and retained input; explicit retry |
| SSE snapshot | Replace same turn; unchanged history must not reset ready controls |
| Text finalized | Render immediately, independently of TTS readiness |
| Audio pending (409/8106) | Bounded read retries; no error banner, no endless spinner |
| Audio failed/missing | One contextual banner; never auto-retry a mutation |
| Network/read timeout | Cancel owned transport; preserve conversation and allow retry |
| No speech | Banner and record-again action, not an error row in the conversation |
| Evaluation pending | Existing short polling budget and static pending state |
| Background/route exit | Cancel streams/reads and playback; ignore obsolete results |

Keep existing selectors, theme roles, localized text, SafeArea and accessible
48dp actions. UI/UX Pro Max's recovery guidance supports one clear contextual
action; the explicit MaterialBanner requirement overrides generic inline-error
advice. No visual redesign or unsupported scoring/transcription inference.

## Verified Contract and Audit

`D:/api-docs (13).json` documents multipart `file`, required idempotency keys,
snapshot SSE semantics, report reconciliation and binary audio error codes.
Current code already implements journal ownership, bounded response/report
recovery, recorder lifecycle, MaterialBanner and per-bubble selectors.

Remaining defects: duplicate snapshots allocate/sort and emit unnecessarily;
historical snapshots reset the ready phase; playback treats pending as failure;
late player completion can clear a newer download; live report deadlines do not
cancel their HTTP request; no-speech skipped turns still render inline feedback.
Start also repeats the active-session guard within one operation, and recorder
startup previously ignored a failed native playback pause.

The segment download endpoint is documented, but `audio-segment` payload fields
and end-of-segments semantics are absent. Requested a real event from the owner.
Do not infer index/count/last fields or ship speculative segmented playback.
Full authenticated audio remains the supported fallback until this is resolved.

## Verification

### November 24 Implementation Addendum

This addendum supersedes older single-session selection and missing-transcript
presentation notes above; earlier verification entries remain historical.

Owner confirms `D:/api-docs (13).json` is the requested contract and explicitly
keeps the existing shared `AppNotification` banner. No separate MaterialBanner,
new banner actions, local STT, or undocumented segmented audio is introduced.

Journey/state changes: discovery lists every backend ONGOING candidate for
explicit selection, while preserving unresolved mutation ownership. Heartbeats
reset transport inactivity only; the independent 130-second processing budget
ends with a report reconciliation. Authoritative pending work becomes a static
waiting state with explicit check/exit, not a fabricated server failure. Pending
End retains intent and checks safety before mutation. Completed text unlocks
speech independently of evaluation/TTS. Short nonzero recordings reach backend
validation. Missing transcripts never become fabricated chat utterances.

Reports retain the one-follow-up limit; transport gets 10 seconds while the
existing skeleton still stops after 3 seconds. Existing content remains visible.
Automated unit/widget verification only for this task; owner handles device and
visual acceptance. Backend segment payload/enabling remains unverified.

Deterministic unit/widget tests for snapshot deduplication, pending audio bounds,
cancellation, stale playback, banner lifecycle/actions and no-speech presentation.
Run FVM formatter, analyzer and Speaking regression suite. Product owner performs
real-device acceptance; do not claim latency or visual measurements not performed.

### November 24 Automated Verification

- Branch: `feature/speaking-performance-stability`; base `origin/main-dev`,
  commit `8d1145ced276958481be941aa8c4926713c6cc50`.
- Flutter 3.44.2: all **361 Speaking tests passed**, including heartbeat activity,
  bounded waiting, terminal failed/skipped pending-End recovery, explicit session
  selection, shared-banner deduplication, short recordings, late transcripts,
  slow reports and manual audio preparation after delayed TTS.
- `flutter analyze --no-pub lib test`: no issues (100.5 seconds).
- Scoped `dart format --output=none --set-exit-if-changed`: 83 files, zero changes.
  `git diff --check`: passed.
- Local logs: `artifacts/speaking-fast-production-test.log` and
  `artifacts/speaking-fast-analysis.log`.
- No app build, manual UI review, device testing or remote CI was run. Actual
  STT/TTS latency, Android permission/lifecycle behavior and network interruption
  acceptance remain for the owner. Missing backend transcripts are not invented;
  undocumented segmented audio remains deferred. No commit, push or deploy.

## Implemented Changes

- `speaking_event.dart`: preserve the existing turn list for identical/stale
  snapshots, avoiding sorting and replacement allocations.
- `speaking_session_cubit.dart`: deduplicate session/turn/audio events, preserve
  ready state on replayed history, cancel timed-out report transport. Fresh Start
  shares its active check; uncertain same-key retries still recheck backend state.
- `speaking_audio_cubit.dart`: at most two extra read attempts for 409/8106,
  static pending state after exhaustion, eight-second preparation deadline,
  cancellation and late media release. Native events cannot complete a new
  download; native playback errors/interruption clear active state. Full audio
  remains authenticated, reused and serialized; no automatic retry mutation.
- `speaking_recorder_cubit.dart`: require confirmed playback silence before
  requesting microphone access or starting capture.
- `speaking_error_feedback.dart`, `speaking_page.dart`, `speaking_message.dart`:
  shared backend-aware error copy/retry policy, no-speech banner instead of a chat
  row, contextual audio retry and banner cleanup on background/history. Audio
  controls rebuild only for their own turn's playback phase.

No new endpoint, dependency, isolate, transcript inference, session score,
idempotency policy, or report polling schedule was introduced. Existing tests
continue covering SSE framing, start recovery, retained-upload retry, session
identity, report states, recorder cancellation and MaterialBanner deduplication.

## Automated Evidence (2026-11-20)

- Base: `origin/main-dev`, commit `8d1145c`; clean tree at branch creation.
- FVM Flutter 3.44.2 / Dart 3.12.2, matching `.fvmrc`.
- Speaking baseline: 319 passed. Final Speaking suite: **334 passed**, zero
  failures, using `flutter test --no-pub test/features/speaking --reporter
  expanded --timeout 60s`.
- Added 15 regressions for identity-preserving snapshot upsert, 60 repeated SSE
  events with zero redundant emissions, one fresh active read per Start,
  pending/success/timeout/cancellation audio, late-file cleanup, native errors
  and interruption, silence confirmation, report cancellation, error policy
  and no-speech banner presentation/action.
- `flutter analyze --no-pub lib test`: no issues. Final focused Speaking
  analyzer: no issues. The earlier repository-wide analysis also included two
  pre-existing unused fields (`_vocabulary`, `_homeKey`) in the unchanged
  `artifacts/ui-review/rive-mascot/profile_fixture.dart`; these are not suppressed
  or changed. Newly introduced lint warnings were fixed and rechecked.
- `dart format --output=none --set-exit-if-changed`: zero changes across 53
  scoped files. `git diff --check`: passed.
- No manual interaction, device build, commit, push, merge or deployment.
  Remote CI and real-device latency/audio acceptance have not been verified.
- Full-audio playback is retained until the `audio-segment` event schema and
  completion semantics are confirmed. Backend STT/TTS latency and absent server
  transcripts cannot be corrected by fabricating learner text on the client.
