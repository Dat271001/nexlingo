# Speaking Recovery And Evaluation

User requests fixing silent recordings, stalled SSE and invisible End results.
Verified response supplied by user: HTTP 200, session EVALUATING, null scores/
evaluation, final AI turn PENDING. This is pending evaluation, not completion.
Keep backend, journal identity, accepted-turn matching and mutation semantics.

## State Contract

| Condition | Presentation/recovery |
| --- | --- |
| Stream quiet, malformed, disconnected | Bounded read-only reconciliation; no automatic input replay. |
| Processing remains pending | Stop animated waiting after a bounded deadline; explicit Check status and Back remain available. |
| No-speech error/failed turn | Preserve authoritative turn and IDs; display localized silence guidance, no indefinite typing. |
| Uncertain upload | Preserve original key/file, explicit retry only. No new recording while acceptance is unknown. |
| End accepted/EVALUATING | Show report immediately, even if older turns remain PENDING or input acknowledgement is uncertain. |
| Report network error | Keep report surface and prior data, show retry; never return to chat typing. |
| Evaluation remains pending | Show available report data without polling; manual Check status performs one GET. |
| COMPLETED/EVALUATION_FAILED | Render backend scores/feedback or existing evaluation retry. |
| Leave/background | Cancel local timers/stream; ignore late events; preserve backend session and journal. |

Unknown: user has not yet provided the silence SSE payload. Do not invent
backend error codes, allow new input after failed persisted turns, fabricate
scores or locally classify speech from device-dependent amplitude thresholds.
Use the existing NO_SPEECH/errorCode contract when available, otherwise show
generic recoverable failure. A stuck server EVALUATING worker needs backend QA.

## Plan

1. Add bounded stream/report recovery and terminal session priority.
2. Make pending message animations aware of failure and expose recovery controls.
3. Keep report refresh/loading/error/delayed presentation separate from chat.
4. Reproduce silence, idle SSE, stale events, pending End, failed GET and polling
   exhaustion in focused Cubit/widget tests; formatter, analyzer, diff check and
   rendered review. No device testing, app build, commits or pushes.

## Implementation And Verification

### Follow-up: report still looks absent after HTTP 200

User reports repeated GETs and no visible report. The follow-up payload is a
session list (`data: [...]`, session id 3): EVALUATING, endedAt present, all scores
and evaluation null. This confirms no final evaluation is available. Confirmed UI
issue: the view hides all score/feedback content unless status is COMPLETED;
EVALUATING still triggers up to 20 automatic GETs. Adjust presentation, not
backend completion semantics:

- Remove report timer polling. A report response is displayed immediately;
  Check status performs one read, without scheduling another read. Foreground
  reconciliation remains one read and does not start a poll loop.
- Show known score/feedback fields for report states, with missing values marked
  not assessed. Never manufacture scores or infer COMPLETED from HTTP 200.
- Show progress only during actual End/GET/retry work, not while idle EVALUATING.
- Keep the report title and exit accessible. COMPLETED alone enables Done;
  unconfirmed End and processing retry keep their existing explicit actions.
- Verify no extra reads over elapsed time or rebuilds, one GET per refresh,
  partial/empty/completed content and small-screen rendering.

Follow-up verification: 42 focused recovery/active-session/page tests passed.
New cases cover the supplied session-list shape, immediate report while GET is
pending, partial scores/feedback while EVALUATING, no timer reads over five
minutes, one read per manual/foreground refresh, and no repeated End. Rendered
pending/idle/offline report at 320 and 390 widths; captures live under
`artifacts/ui-review/speaking-2026-09-13/report-visible-2026-10-01/`.
Final follow-up checks: analyzer clean, scoped diff check clean; the 320-width,
1.6 text-scale full journey passed again after reducing null-score label size.

### Initial implementation evidence (polling superseded above)

- Stream reads reconcile after 30 seconds without a terminal event. An overall
  90-second processing budget is not extended by heartbeat/pending snapshots.
  The final canonical read still uses the existing transport timeout. A typed
  stream error stops typing immediately and reconciles once, without replaying
  input. Explicit upload retry retains its original key and file.
- End opens the report surface immediately. EVALUATING/COMPLETED/
  EVALUATION_FAILED take priority over pending turns and uncertain uploads.
  Terminal sessions never replay retained input. Done clears a confirmed final
  session and releases any remaining retained input.
- Evaluation polls at the existing three-second interval, at most 20 times.
  Exhaustion shows delayed feedback, not an indefinite progress indicator.
  Check status is read-only; unconfirmed End has a separate explicit End retry.
- No-speech feedback uses existing symbolic error/analysis status. Stale pending
  turns show interrupted-response feedback, not fabricated FAILED status.
- Focused Speaking suite: 129 tests passed, including 12 new recovery cases,
  HTTP symbolic-error parsing, pending report contract, duplicate actions,
  lifecycle cancellation, and slow audio-stop handling during End.
- Widget renders exercised widths 320, 360, 390, 430 and 1024, including 1.6 text
  scaling. Inspected no-speech, pending/delayed and offline report captures;
  recovery controls remain reachable, and no typing/progress remains on errors.
  Captures: `artifacts/ui-review/speaking-2026-09-13/recovery-2026-10-01/`.
- Dart formatting and localization generation completed; `git diff --check`
  passed (only pre-existing working-tree line-ending notices).
- `fvm flutter analyze`: no issues found.
- No live backend mutation, device testing, APK build, commit or push performed.
  Real silent-recording SSE payload remains unavailable. A server worker stuck
  in EVALUATING still requires backend investigation; mobile does not invent
  scores, mark it completed or bypass failed-turn input rules.
