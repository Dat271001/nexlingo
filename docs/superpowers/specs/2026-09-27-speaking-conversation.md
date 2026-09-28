# Speaking Conversation And Lifecycle

Approval: explicit user prompt d2acb8fb, September 27. Current branch and dirty
work are preserved. No applicable installed Superpowers/UI specialist skill;
use repository UX principles, implemented components and this scoped analysis.

## Evidence And Journey

Practice/Home -> Speaking scenario or journal/active-session recovery -> Start
with persisted identity -> accepted text/recording -> one SSE response -> explicit
Finish -> report. Back leaves locally, never calls End. Current session/journal
support recovery, but acceptance is uncertain during a request, so exit copy is
neutral and does not promise that every pending recording is saved.

Observed bugs: page awaits SSE/recorder/player before pop; cancellation cleanup
can reject or stall. Repository scopes only SSE cancellation, other requests
remain active. Disconnect retains subscription until async cancellation finishes.
Recorder subscriptions can emit during close; pending recorder start can outlive
cancel. Full page listener scrolls on non-message changes. Messages use 94% width,
form-like composer and separate modal text/hints.

## Screen Contract / State Matrix

- Conversation: retained virtualized timeline, 82% neutral/blue message bubbles,
  stable identity, compact inline text/voice composer, inline hints, one input at
  a time per existing canSubmit. Prior playback/scroll/Back remain available.
- Start/empty: retain scenarios, explicit Start and recover. Mascot only in
  greeting/loading/evaluation, not repeated per message or permanently in header.
- Input: local pending text/voice row immediately, honest sending/accepted/failure
  label; merge only by accepted turn ID, never guess identity by matching text.
  Keep journal and idempotency unchanged; no new offline guarantee.
- AI: snapshots replace existing IDs; final text independent of audio. One light
  thinking row; terminal target closes SSE without reconnect. Bounded existing
  recovery/report reconciliation remains authoritative. Local retry preserves
  visible text; audio/evaluation failure does not blank the conversation.
- Leave: shared bottom-sheet confirmation, guarded against repeats; mark detached
  and pop after rebuilding PopScope. Cleanup starts independently, never gates
  navigation. One idempotent route cleanup path closes all owners concurrently.
- Lifecycle: each owner has independent request scope and generation guards.
  Background stops local media/SSE, not backend session. Resume reconciles rather
  than Start. Intentional cancellation is typed/silent, real errors remain errors.
- Responsive: SafeArea, keyboard resizing, bounded scrollable composer for large
  text, natural message height, small screens, EN/VI, dark mode, reduced motion.

No new backend endpoint, schema, multi-turn concurrency, learning rule or durable
message state is introduced. Existing retry APIs only. No blocking unknowns.

## Implementation Plan

1. Completed: scoped transport cancellation and silent classification; nonblocking,
   idempotent owner cleanup; immediate route exit with regression tests.
2. Completed: pending presentation row, authoritative merge, terminal SSE release and
   independent text/audio readiness; keep existing journal/recovery semantics.
3. Completed: chat bubbles, inline composer/hints, selective list rebuilds and conditional
   scrolling; preserve safe actions, local errors and explicit Finish.
4. Completed: format, focused Speaking tests, analyzer, diff check; inspect widget captures.
   Report physical microphone/network/background QA gaps. No full suite/build/
   profiling/device tests, backend changes, commit/push/merge.

## Verification

- Focused Speaking folder: 91 passing tests. Covers delayed resource cleanup and
  immediate Back navigation while idle, recording, uploading and streaming;
  independent transport scopes, cancellation before/after SSE headers, late
  events, repeated close, recorder late start, hint cancellation/resume, snapshot
  replacement, idempotency, final text before audio and audio-only failure.
- Widget matrix: 320/360/390/430/1024, including 320 at text scale 1.6. Existing
  interaction/layout assertions retained; scrolling now verifies unchanged
  history does not produce a new-message alert and genuinely new history does.
- Rendered light screenshots reviewed at 390 and 320/1.6; dark at 390. Found and
  corrected keyboard-constrained input clipping and filled icon contrast. Final
  small/large-text capture rerun passed. No physical performance/FPS claim.
- `fvm flutter analyze`: no issues. Formatter applied. `git diff --check`: no
  whitespace errors (repository-wide LF/CRLF advisory warnings only).
- No full test suite, app build, physical interaction, backend mutation, branch
  switch, commit, push or merge. Existing unrelated work preserved.

Manual device QA remains: Android/AppBar Back, stream/upload/recording exit,
background/lock/resume, slow/offline/reconnecting server, text-before-audio,
audio failure, long history/text, keyboard and permission denial. Automated
fakes verify ownership/navigation contracts, not platform driver behavior.

## Follow-Up: Conversation Exit And Resume Feedback

Approved by explicit follow-up: Leave conversation returns to the Speaking
picker, not the shell tab. Back from the picker returns to its actual caller.
This supersedes the route-pop outcome above; Leave still never calls End or
clears the recovery journal. No backend/session business contract changes.

Contract: picker -> Start/Resume -> conversation -> confirm Leave -> same picker
with Resume available. Pending Start/Resume can also leave to the picker. Plain
picker Back needs no conversation confirmation. Restore title and clear local
composer/hints; retain catalog. Resume loading belongs inside the existing shared
primary button, with stable geometry and duplicate taps disabled, not a new row.

Plan:
1. Replace only the detached session owner on local exit. Keep recorder/player
   owners so their serialized cleanup cannot race newly created media owners.
   Keep teardown nonblocking, suppress late results and background auto-resume
   while the user is in the picker.
2. Reuse NexLingoPrimaryButton for Resume/Start with loading inside the action.
3. Update Back tests for AppBar/system Back, idle/recording/upload/stream states,
   preserved journal, second Back to caller, failed Resume and double taps.
4. Format, focused Speaking tests, analyzer, diff check and fixture render review.
   No full suite, APK/device test, backend changes or commit/push/merge.

State coverage: loading, success, failure/retry, cancellation, slow cleanup,
small screen/large text and English/Vietnamese; existing empty/error scenario
list and microphone permission behavior are unchanged. No blocking unknowns.

Follow-up completed:
- Session owner is replaced locally on confirmed Leave; recorder/player ownership
  stays stable and teardown remains nonblocking. Picker Back pops only its route.
- Resume/Start use the shared loading button; the separate loading text is removed.
- 118 focused tests passed (`test/features/speaking` plus the network logging
  interceptor tests). Cancellation coverage still rejects warning/error logs and
  leaked idempotency keys; its old request-body suppression assertion was updated
  to match the user's preceding debug-log visibility change.
- Two capture tests passed; inspected loading at 390/1.0 and 320/1.6, and the
  returned picker at 320/1.6. Button geometry remains stable; final foreground
  colors were reviewed after the standard Material state transition.
- Formatter, `fvm flutter analyze` (no issues), and `git diff --check` passed.
- No full suite, APK/profile/device tests, backend changes or commit/push/merge.
  Physical microphone and device Back QA remains unverified in this follow-up.
