# Canonical Speaking Continuation

Approved by the user's FAST PRODUCTION attachment f9fa7577. Supersedes the
local-journal conflict and zero-turn switching rules in the conversation spec.
No backend changes, device tests, commits or pushes.

## Journey And State Contract

Picker -> backend active candidate -> shared resume by displayed ID -> report
GET -> ongoing conversation or terminal report. Different scenario -> immediate
conflict sheet -> same resume, explicit termination/switch, or dismiss only.

| State | Behavior |
| --- | --- |
| ONGOING, zero STUDENT turns | Resume allowed; "No replies yet". AI greeting does not count. |
| ONGOING with STUDENT turns | Resume or explicitly evaluate/end. |
| EVALUATING / EVALUATION_FAILED | Report/pending/retry, never normal Continue. |
| COMPLETED / unknown terminal | Results/history or unsupported, never Continue. |
| Local Start acceptance unknown | Recover original key, refresh active, return to picker; no independent local resume. |
| Local and displayed IDs disagree | Refresh active, keep requested ID or stop; never substitute another ID. |
| Matching uncertain input | Retain original payload/key, read-only restoration; explicit retry only. |
| Stale journal for another ID | Backend selection replaces journal after successful persistence; release superseded retained payload, never replay into the selected session. |
| End requested but report still ongoing | Explicit Continue may resolve the local End intent after GET confirms ongoing; read-only refresh alone does not replay End. |
| Failed active/report read | Retain useful content, show retry, no new Start. |
| Switching | Shared termination checks fresh report; start only after active confirms no ongoing session. |
| Back/leave | Cancel local work, return to picker; no End mutation. |

Page/Cubit owns resolution. Both card and sheet use one immutable candidate;
the sheet keeps the ID it displayed. Debug diagnostics contain only IDs/status,
never keys, transcripts, tokens or audio paths. Async guards prevent duplicate
resume, End, Start and navigation. Existing reduced-motion/layout/components
remain; new explanatory copy wraps and the sheet scrolls for large text.

## Backend Requirement

Required to discard a zero-turn session: POST
`/api/v1/speaking-session/{id}/abandon`, owner-only, ONGOING -> ABANDONED,
idempotent, no final AI evaluation, removed from active, retained for audit as
needed. It is NOT implemented/called by mobile until the contract is available.
Meanwhile both End surfaces use the same student-count capability and explain
the restriction. User explicitly approved this fallback in the task.

## Plan

1. Model candidate/startedAt and shared termination capability.
2. Unify resume, reconcile uncertain Start, reject mismatched IDs and share End.
3. Wire picker/sheet and localized count/limitation feedback.
4. Focused regression tests, generated DTO/localization, formatter, analyzer,
   Speaking tests, widget captures and diff check.

## Implementation And Verification (October 2)

- Card and conflict sheet use the same backend candidate and
  `resumeSpeakingSession(sessionId)`. The sheet keeps its displayed ID. Retry
  preserves that selection even if local persistence fails; foreground cannot
  substitute the old journal ID after an interrupted selection.
- Successful Start recovery resolves the original key, then refreshes active;
  it does not open a conversation independently. Backend-known terminal sessions
  do not show a redundant local recovery action. Superseded retained input is
  released after successful journal replacement, never replayed into a new ID.
- Shared student-count capability and fresh-report termination helper govern
  both End surfaces. Zero-turn sessions remain resumable and show a localized
  limitation, without evaluation or an invented Abandon call.
- Fixed a queued-state audio-listener null failure exposed by stale recovery
  tests. Stale snapshots cannot trigger playback for a newer conversation.
- Regenerated DTO/localizations; formatter completed. A narrow generation filter
  initially removed dependent generated files; the standard build_runner command
  restored them before final verification. No generated file remains missing.
- `fvm flutter test test/features/speaking`: 151 passed. Coverage includes stale
  local IDs, recovery/active disagreement, write failure/retry, paused selection,
  zero/student counts, status routing, shared End, duplicate taps and Back.
- `fvm flutter analyze`: no issues. `git diff --check`: passed (Git emitted only
  existing line-ending normalization notices).
- Widget captures under
  `artifacts/ui-review/speaking-2026-09-13/canonical-resume-2026-10-02/`.
  Inspected conflict sheets at 390 and 320/1.6 plus narrow recovery controls.
  Existing widget journeys also covered 360, 430 and 1024 widths. Large-text
  content scrolls; retry controls are reachable after layout settles.
- No live backend mutations, device tests, app build, commit or push. Backend
  Abandon is still required to discard an empty session without evaluation.
