# Speaking 2.0 and owned scenarios

Approved scope: the user's supplied master prompt, October 10 mobile changelog,
and `D:/api-docs.json`. No installed Superpowers/UI specialist was found.
Branch starts at local main-dev 61e06f4 with the previous uncommitted Speaking
work preserved. No fetch/pull over that dirty tree, commit, push, or deployment.

## Journey and state contracts

- Discovery: built-in search, ongoing-session resume, create entry and My
  scenarios. Reads never start a session. Preserve active-session conflict rules.
- Resume: same session ID, clear UI-only failure, retain persisted turns, show
  bounded recovery feedback over available content. Report is authoritative;
  pending work reconnects read-only SSE, never Start/retry generation mutations.
- Chat: wider naturally sized bubbles, stable backend keys, inline translation,
  pinned text/voice composer, near-bottom following and manual-scroll protection.
  Audio and translation stay independent. No new TTS/translation provider.
- Owned list: paged backend data, pull refresh, skeleton/empty, detail/create.
- Detail: read current scenario, edit/delete confirmation, practice via existing
  Speaking session Cubit. Deleted/missing scenarios give transient feedback.
- Editor: required title/situation/AI role/goals; optional behavior, CEFR and hints
  expanded on demand. Counters, inline validation, unsaved-exit confirmation.
  Suggest only on explicit tap (consumes quota), no automatic retry, 60s timeout.
  Preview separates Apply-and-create from editing; rejected suggestions never save.
- Quota: actual backend values, null daily allowance means unlimited, no inferred
  awards. Turn limit counts unique STUDENT IDs; accepted/unresolved input keeps
  submission locked. 8116 locks further input and retains End/review.
- Errors: transient MaterialBanner, no repeated retry/error cards. Preserve form
  data on failures and block duplicate mutations. Delete requires confirmation.

## Architecture and constraints

Keep Speaking's current repository/session/audio/journal ownership. Owned
scenario repository and Cubits are feature-local; route composition injects them.
Custom scenarios adapt into existing task metadata and reuse the same chat.
SSE stale pending snapshots cannot regress finalized text; explicit report/retry
snapshots remain authoritative. Exact duplicates should preserve turn identity.

No userRole/aiGender/voice contract: omit these fields. PremiumPage currently
uses static duration offers, not subscription API models. Do not attach BASIC/
PREMIUM limits to those unrelated offers or change payment behavior; show the
authenticated plan's verified limits in Speaking instead.

## Verification

Regressions for recovery, stale/duplicate SSE, quotas, parsing/CRUD/pagination,
suggestion validation/rejection, no replay, existing custom session start, empty
hints and responsive keyboard/large-text layouts. Reuse existing test captures.
Focused tests during implementation; one final full analyze/test pass, format
changed Dart files and diff check. No device/emulator/build or latency claims.

## Follow-up: compact discovery and editor

Approved by the latest explicit user request; supersedes the quota display and
suggestion-preview presentation above. No new backend semantics.

- Discovery: one illustrated create card, System/My tabs, All/Ongoing filters.
  Ongoing sessions appear in the matching catalog, not a separate top card.
  Keep resume/conflict/report exits; load owned pages only when needed and retain
  loaded pages across tab switches. Legacy owned-list URLs open the My tab.
- No automatic AI-usage reads or quota text on discovery/editor. Explicit
  create/suggest failures 8117/6001 open one Upgrade/Later dialog, linking to the
  existing Premium route. Do not claim trial expiration from a quota error.
- Editor: compact externally labelled inputs, no counters; enforce existing
  limits and report invalid/over-limit input with the shared warning banner.
  AI success fills the existing editable form without saving or a preview step.
  Additional options have no dividers/grey ink and remain keyboard-scrollable.
- Level menu: field-width rounded overlay above/below, never over its anchor.
  Explicit Profile selection loads the existing learner profile once and uses
  its actual CEFR; missing/error data never invents a level.
- Validation/submission/duplicate prevention, rejected suggestions, slow reads,
  empty filters, failed pagination, stale owner results, long text, keyboard,
  small/large viewports and reduced motion remain covered by targeted tests and
  rendered review. No full-suite repetition is needed for this UI follow-up.

## Follow-up: detail-first discovery and voice-only chat

Approved by the user's latest explicit request. All catalog cards share a compact
layout, single-line title and optional corner Ongoing badge. Tap opens details;
only Start/Continue enters the existing session flow. Owned details keep edit
and confirmed delete. Show only backend-provided context, role, CEFR, goals and
owned hints; do not invent difficulty/personality scores from the reference.

System details use already-loaded metadata; no new API or duplicate chat owner.
Unknown active metadata still allows read-only resume by its verified session ID.
Back from details never starts a session. Selection/conflict/idempotency guards
remain authoritative after the detail CTA. Blue creation card and rounded primary
tabs use existing tokens. Small screens and large text must remain scrollable.

Chat exposes microphone and hints, not text entry or Choose another. Terminal
recovery errors use the shared timed notification, never a system-error bubble;
hide the composer while failed/recovering with an error. Keep turns, Back and End
available so failed and zero-student sessions retain their established exits.
Test detail gating, resume failure, no text UI, end/leave, layout and notifications.
