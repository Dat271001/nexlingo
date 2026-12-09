# Speaking Transcript and Completion Recovery

User-approved follow-up: preserve real transcript, unblock completed replies,
open the report destination on End, and replace inline correction expansion
with a compact Improve action and a scrollable bottom sheet. No app build.

## Verified Contract and Cause

The supplied real backend snapshot contains a STUDENT turn with empty transcript,
PENDING status, COMPLETED evaluation and a following COMPLETED AI reply. Waiting
for every historical turn status blocks recording and deferred End indefinitely.
The feedback's original string may be a fragment, not the complete transcript.
Never synthesize a transcript from corrections. Report HTTP 200 alone does not
mean the session ended; retain the explicit End API and server status authority.

## Journey and States

- Upload: retain one pending bubble, stable input key and duplicate-send guard.
- Transcript: preserve acknowledged nonempty text for the same session/turn;
  accept later real text without losing it to empty asynchronous snapshots.
- Completed AI reply: a pending student with completed evaluation and its next
  completed AI reply does not block speaking. Unknown/failed/unacknowledged
  input remains protected. Missing text uses a non-animated audio placeholder.
- End: report loading destination, no queued text above chat. A truly pending
  AI response still reconciles before End; a completed reply is not held by
  independently stale student processing. Server errors retain safe recovery.
- Corrections: only completed, actionable backend suggestions show Improve.
  Tap opens original/suggestion/explanation sheet; no extra fetch or fake audio.
  Sheet scrolls, respects SafeArea, small screens, large text and dismissal.

## Boundaries

No new STT provider, concurrent microphone consumer, speculative API, changed
scoring or guessed transcript. On-device provisional STT is a separate native
audio architecture change requiring shared audio ownership and device testing.
Backend must persist/return transcript and fix stale student status. Public
The Coach material does not establish its actual STT implementation.

## Verification Plan

Regression tests for the supplied snapshot, accepted/SSE transcript retention,
late transcript, End/report navigation, correction visibility and sheet layout.
Run formatter, analyzer and Speaking tests; no APK/AAB build per user request.
