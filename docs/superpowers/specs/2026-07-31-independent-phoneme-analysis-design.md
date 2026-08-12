# Independent Phoneme Analysis Design

## Goal

Keep dialogue progression responsive to the fast sentence/content result while phoneme analysis continues independently per assessment attempt. Make sentence practice reliably receive and render the terminal phoneme result or its accurate fail-safe reason.

## Evidence and root cause

- The clean Flutter branch exposes `PronunciationAttemptRepository.getAttempt(String)` and `listAttempts(...)`; it does not expose an attempt-event stream or SSE endpoint.
- `PronunciationPracticeBloc` currently refreshes a `REQUEST_IN_PROGRESS` attempt only when the user retries. Loading or recording the next dialogue turn can leave the previous attempt without an active detail refresh.
- Dialogue progression and detailed-phoneme delivery therefore share too much lifecycle even though they are separate user concerns.
- Latest sentence recordings can end with terminal fail-safe reasons such as `CONTENT_MISMATCH`; the mobile UI must preserve this terminal reason instead of presenting it as a transport failure.

## Selected design

Introduce one focused attempt-analysis coordinator backed only by the existing `PronunciationAttemptRepository.getAttempt(String)` contract. A coordinator subscription is keyed only by `attemptId`, performs bounded non-overlapping polling, converts terminal detail to `AssessmentResult`, and rejects downgrade updates.

Keep the coordinator interface transport-neutral so a future event-driven transport can replace polling without changing presentation/domain consumers. Do not implement that transport, event entities, SSE, or new backend contracts in this slice.

Dialogue keeps one coordinator subscription per submitted attempt. The initial fast result is sent once to `PronunciationDialogueSessionBloc` and controls whether the conversation advances. Later phoneme updates only replace the matching chat attempt by `attemptId`; they never emit a dialogue-progression event.

Sentence practice owns one coordinator subscription for its current result. It updates the result card when terminal detail arrives and cancels only when the user starts a genuinely new sentence assessment or leaves the screen.

## Data flow

1. Upload returns fast sentence/content assessment.
2. UI immediately renders the overview.
3. Dialogue uses only that overview to advance or request a retry.
4. If the active assessment needs detailed follow-up, coordinator polls `getAttempt(attemptId)` while the attempt is active.
5. `PronunciationAttemptStatus.completed` detail replaces only the same attempt result.
6. `PronunciationAttemptStatus.failed` stops polling and surfaces the existing failure details.
7. `PronunciationAttemptStatus.processing` and `unknown` remain non-terminal and continue bounded polling until terminal, timeout, or cancellation.
8. `CONTENT_MISMATCH`, silence, disabled scoring, and other terminal fail-safe reasons remain terminal and do not fabricate phonemes.

## Polling rules

- Poll only through `PronunciationAttemptRepository.getAttempt(attemptId)`.
- Do not call `listAttempts(...)` for active assessment follow-up.
- Use the existing `PronunciationAttemptStatus` enum as the status source of truth: `completed` and `failed` are terminal; `processing` and `unknown` are non-terminal.
- Avoid overlapping requests: wait for each `getAttempt(...)` call to complete before delaying and issuing the next one.
- Use a default one-second interval and a bounded default of 30 attempts; expose constructor parameters so tests can use short intervals and small limits.
- Stop immediately on terminal status, cancellation/disposal, repository failure, or polling timeout.
- Represent timeout with existing `AppFailure` / `AppErrorCode.timeout` conventions.
- Do not start background polling outside the active sentence or dialogue assessment flow.

## Safety rules

- Never associate an update with a different `attemptId`.
- Never replace real phoneme evidence with an unavailable fallback.
- Never let a late phoneme update advance or rewind the dialogue.
- Never display character-level content alignment as phoneme evidence.
- Cancel subscriptions on widget/BLoC disposal or when a new assessment supersedes the old one.

## Verification

- Regression test: next dialogue turn starts while the previous attempt is still pending; a later polled completion updates the previous bubble only.
- Regression test: sentence practice pending result becomes a renderable phoneme result through polling.
- Regression test: content mismatch remains a terminal no-phoneme reason and does not poll indefinitely.
- Run pronunciation tests, Flutter analyze, and debug APK build.
