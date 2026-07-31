# Independent Phoneme Analysis Design

## Goal

Keep dialogue progression responsive to the fast sentence/content result while phoneme analysis continues independently per assessment attempt. Make sentence practice reliably receive and render the terminal phoneme result or its accurate fail-safe reason.

## Evidence and root cause

- `PronunciationPracticeBloc` owns both upload state and the SSE watcher.
- The watcher is guarded by the upload `_operationVersion`; loading or recording the next dialogue turn invalidates that version and stops the previous attempt watcher.
- Dialogue progression and detailed-phoneme delivery therefore share a lifecycle even though they are separate user concerns.
- Live sentence attempts reached `/attempts/{attemptId}/events`, but the latest recordings ended with `CONTENT_MISMATCH`; the server correctly returned no phonemes. The mobile UI must preserve this terminal reason instead of presenting it as a transport failure.

## Selected design

Introduce one focused attempt-analysis coordinator backed by `PronunciationAttemptRepository`. A coordinator subscription is keyed only by `attemptId`, consumes SSE first, falls back to bounded detail polling, converts terminal detail to `AssessmentResult`, and rejects downgrade updates.

Dialogue keeps one coordinator subscription per submitted attempt. The initial fast result is sent once to `PronunciationDialogueSessionBloc` and controls whether the conversation advances. Later phoneme updates only replace the matching chat attempt by `attemptId`; they never emit a dialogue-progression event.

Sentence practice owns one coordinator subscription for its current result. It updates the result card when terminal detail arrives and cancels only when the user starts a genuinely new sentence assessment or leaves the screen.

## Data flow

1. Upload returns fast sentence/content assessment.
2. UI immediately renders the overview.
3. Dialogue uses only that overview to advance or request a retry.
4. If phoneme reason is `PHONEME_ANALYSIS_PENDING`, coordinator opens SSE for the attempt.
5. `completed` detail replaces only the same attempt result.
6. SSE transport failure falls back to bounded polling.
7. `CONTENT_MISMATCH`, silence, disabled scoring, and other terminal fail-safe reasons remain terminal and do not fabricate phonemes.

## Safety rules

- Never associate an update with a different `attemptId`.
- Never replace real phoneme evidence with an unavailable fallback.
- Never let a late phoneme update advance or rewind the dialogue.
- Never display character-level content alignment as phoneme evidence.
- Cancel subscriptions on widget/BLoC disposal.

## Verification

- Regression test: next dialogue turn starts while the previous attempt is still pending; its later SSE completion updates the previous bubble only.
- Regression test: sentence practice pending result becomes a renderable phoneme result through SSE.
- Regression test: content mismatch remains a terminal no-phoneme reason and does not poll indefinitely.
- Run pronunciation tests, Flutter analyze, and debug APK build.
