# Speaking Lifecycle Production Pass

## Approved Contract

Implements attachment d8747c44. Supersedes older manual-only report refresh and
zero-turn End restrictions. No backend changes, history endpoint, provider,
parallel service, broad redesign, commit or push.

User directed API lookup to D:/. Available newest file is D:/api-docs (2).json
(October 1); the exact `(2)(1)` filename is absent. Its Speaking paths confirm
the supplied prompt: stable Idempotency-Key for Start/input, per-response SSE,
snapshot replacement by ID, End 200 with report, active newest-first (up to 20),
and no automatic resumption of another device's session. Keep explicit selection.

## Journey / State Matrix

Picker -> active guard -> Start persisted before POST -> greeting SSE -> ready
-> validate recording -> persist logical input -> accepted bubble -> response
SSE -> ready -> explicit End (deferred during accepted processing) -> evaluation
report -> lifecycle-aware polling -> completed or retryable evaluation failure.

| Situation | Required behavior |
| --- | --- |
| Unresolved Start | Recover original key before active; retry same key only. |
| ONGOING | Blocks every new Start; newest candidate is shared by card/sheet. |
| Legacy multiple ongoing | End only explicitly selected ID; refresh active and show next conflict. |
| Evaluating / failed evaluation | Does not block Start; persist minimal report references separately. |
| Unresolved input | No End, no new key, explicit same-payload retry. |
| Accepted pending response + End | Persist deferred intent, reconcile response, then End once. |
| End conflict | Keep ongoing ID; clear rejected intent, allow speaking/retry. |
| SSE disconnect | Read report then bounded reconnect; never replay input. |
| SSE done | Close response only; never invent session completion. |
| Text-final / audio | Independent rendering; attach audio to existing ID, autoplay dedup remains. |
| Silence | Minimum duration/file bounds and conservative amplitude gate, no upload/bubble. |
| Report evaluating | Single 3-second read-only timer; pause on leave/background; stop on terminal. |
| Poll failure | Retain report, stop automatic retries; pull/foreground reads resume. |
| Back from report | Return directly to Speaking selection, stop polling, retain report recovery; no three-action conversation confirmation. |
| 404 report | Remove matching recovery metadata, refresh active, do not discard other reports. |
| Process death | Recover pending Start/input/End metadata; backend overrides cached status. |

## Implementation Sequence

1. Extend minimal journal metadata for deferred End and independent reports.
2. Centralize Start checks/recovery and End/deferred-switch reconciliation.
3. Fix SSE completion/disconnect/audio handling and report polling ownership.
4. Add local recording gate, localized pending-End/no-speech feedback.
5. Update focused regression sources as needed; formatter and diff inspection
   only. User explicitly prohibits analyzer/tests/build/run/device commands.

## Known Limits

Active returns only 20 entries. Client cannot discover older hidden ongoing
sessions without backend support; it blocks on all returned ongoing sessions.
Amplitude filtering is conservative, not speech recognition or calibrated VAD.
Backend still owns accepted input identity, report scores and End conflicts.

## Implementation / Logical Review

- All Start posts pass the active guard, including original-key retries.
  Pending Start is recovered before active on initialization; network ambiguity
  triggers recover without allocating a replacement key. Recovery 404 retains
  the same logical attempt for explicit retry.
- Independent account-scoped report references retain ID/scenario/status only.
  A locally known session missing from the capped active list gets a report GET
  before its journal is cleared. Report 404 clears only matching metadata.
- Deferred End persists separately from an already-sent/uncertain End. Missing
  accepted turn IDs count as unfinished even when older turns are completed.
  Server End conflict retains ongoing identity and permits further speaking.
  A deferred switch starts the new scenario only after confirmed End and active.
  After process death, deferred End can resume but the user selects the next
  scenario again; no fresh Start is silently created from a stale UI selection.
- SSE cleanup captures the subscription before clearing its field. Transient
  disconnects reconcile/reconnect within existing budgets; backend errors retain
  actionable failure. Audio events attach to existing turn IDs independently
  of text. Existing snapshot-ID upsert and persistent autoplay claims remain.
- Silent input gate uses 500ms minimum, two audible amplitude samples above
  -60dBFS when measurements exist, and minimum 16kHz mono PCM16 WAV file length.
  No amplitude samples means duration/file validation only. This is not VAD and
  needs device QA for quiet voices/background noise. No new dependency.
- Evaluating reports use one three-second timer scoped to the visible session.
  Terminal response, read failure, suspension and disposal stop it. Manual or
  foreground reads resume evaluation polling; no score is synthesized from null.
- Opening an older report cannot discard another session's unresolved upload or
  deferred End; that conversation must first be reconciled.
- Continue refreshes active candidates before adopting the selected identity.
  Deferred switching holds the mutation lock across persistence, the active
  check and the next Start. Retry 404s clear missing sessions; a missing turn
  is checked against its session report before discarding session metadata.

Acceptance cases 1-20 were traced through the existing/new guards, journal,
stream handlers and report paths. Added/updated regression source for pending
End, input acknowledgement, silence duration, snapshot/audio identity, recovery
references, polling/lifecycle, server-rejected empty End and journal persistence.
Regression fixtures distinguish per-session report responses, completed
responses before End, and confirmed report 404 from simple active-list absence.

## Verification Boundary

Commands run: Git status/branch/diff checks; rg and PowerShell source/OpenAPI
reads; `fvm flutter gen-l10n`; `fvm dart format` on changed Dart files.
`git diff --check` passed (existing line-ending warnings only).

Per user instruction, no analyzer, tests, build, flutter run, Gradle, Pods or
device commands were run. Regression source has NOT been executed; compile,
integration and rendered/native behavior still require the user's verification.
No backend changes, commits, branch switch, merge or push.
