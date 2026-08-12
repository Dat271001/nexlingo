# Independent Phoneme Analysis Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Decouple per-attempt phoneme analysis from dialogue progression and make sentence-practice detailed feedback update reliably.

**Architecture:** A reusable coordinator watches one assessment attempt by bounded polling through the existing `PronunciationAttemptRepository.getAttempt(String)` contract. Dialogue owns concurrent subscriptions keyed by attempt ID and applies detail updates only to chat bubbles; sentence practice owns the subscription for its displayed result. The coordinator interface stays transport-neutral so a future event-driven transport can replace polling without changing presentation/domain consumers.

**Tech Stack:** Flutter, Dart, flutter_bloc, get_it/injectable, flutter_test.

## Global Constraints

- The fast sentence/content result alone controls dialogue progression.
- Detailed phoneme completion never advances or rewinds dialogue state.
- No fabricated phonemes, timestamps, confidence, or `likelyPronouncedAs`.
- Content mismatch and silence remain terminal fail-safe results.
- Do not introduce SSE, attempt-event entities, event API surfaces, or new Backend contracts.
- Active follow-up uses only `PronunciationAttemptRepository.getAttempt(String)`.
- Preserve all unrelated dirty-worktree changes.

---

### Task 1: Shared attempt-detail conversion and analysis coordinator

**Files:**
- Create: `lib/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart`
- Create: `lib/features/pronunciation/domain/mappers/pronunciation_attempt_detail_mapper.dart`
- Modify: `lib/app/di/injection.config.dart`
- Test: `test/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator_test.dart`

**Interfaces:**
- Consumes: `PronunciationAttemptRepository.getAttempt(String)`.
- Produces: `Stream<Result<AssessmentResult>> watch(AssessmentResult initial)`.

- [ ] **Step 1: Write failing coordinator tests**

Cover polling completion, bounded timeout, terminal content mismatch, mismatched attempt IDs, cancellation, non-overlapping requests, and prevention of evidence downgrade.

- [ ] **Step 2: Run the coordinator test and verify RED**

Run: `fvm flutter test test/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator_test.dart`

Expected: FAIL because the coordinator does not exist.

- [ ] **Step 3: Implement the minimal coordinator and shared mapper**

Implement `PronunciationAttemptAnalysisCoordinator.watch(AssessmentResult initial)` so it:

- polls only `PronunciationAttemptRepository.getAttempt(initial.attemptId)`;
- waits for each request to finish before delaying and issuing the next one;
- uses `PronunciationAttemptStatus.completed` and `PronunciationAttemptStatus.failed` as terminal states;
- treats `PronunciationAttemptStatus.processing` and `PronunciationAttemptStatus.unknown` as non-terminal while the bounded poll remains active;
- stops immediately on terminal status, stream cancellation, repository failure, or polling timeout;
- defaults to `const Duration(seconds: 1)` between completed requests and `30` total attempts, with constructor parameters for tests;
- emits timeout through existing `AppFailure` / `AppErrorCode.timeout` conventions;
- never calls `listAttempts(...)`;
- maps terminal detail through one shared conversion function;
- rejects updates for any `PronunciationAttemptDetail.attemptId` that differs from `initial.attemptId`;
- does not replace real phoneme evidence with an unavailable fallback.

- [ ] **Step 4: Run the coordinator test and verify GREEN**

Run the same focused test and expect all cases to pass.

### Task 2: Dialogue-independent subscriptions

**Files:**
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_dialogue_detail_screen.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_dialogue_detail_screen_test.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc_test.dart`

**Interfaces:**
- Consumes: `PronunciationAttemptAnalysisCoordinator.watch`.
- Produces: bubble updates keyed by `attemptId` without `PronunciationDialogueSessionAssessmentSucceeded` for detail-only updates.

- [ ] **Step 1: Add a failing widget regression test**

Submit attempt A, advance to the next turn, emit completed phonemes for A, and assert A's bubble updates while the active turn remains unchanged.

- [ ] **Step 2: Run focused dialogue tests and verify RED**

Run: `fvm flutter test test/features/pronunciation/presentation/widgets/pronunciation_dialogue_detail_screen_test.dart test/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc_test.dart`

- [ ] **Step 3: Move detail watching out of dialogue progression**

Maintain a subscription map keyed by attempt ID, update `_learnerAttemptsByTurn` on coordinator events, and cancel all subscriptions in `dispose`.

- [ ] **Step 4: Run focused dialogue tests and verify GREEN**

Run the same focused dialogue tests and expect all cases to pass.

### Task 3: Sentence-practice detailed feedback

**Files:**
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/assessment_result_card.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/assessment_result_card_test.dart`

**Interfaces:**
- Consumes: `PronunciationAttemptAnalysisCoordinator.watch`.
- Produces: updated `assessmentResult` for the same sentence attempt and accurate terminal reason UI.

- [ ] **Step 1: Add failing sentence regressions**

Assert polled phonemes replace pending feedback and `CONTENT_MISMATCH` stops without fabricating or repeatedly polling.

- [ ] **Step 2: Run focused sentence tests and verify RED**

Run: `fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/assessment_result_card_test.dart`

- [ ] **Step 3: Integrate the coordinator and explicit terminal rendering**

Keep the subscription independent from upload operation version, cancel it on a new sentence assessment or BLoC close, and preserve real phoneme evidence against late fallback updates.

- [ ] **Step 4: Run focused sentence tests and verify GREEN**

Run the same focused sentence tests and expect all cases to pass.

### Task 4: Full verification

**Files:**
- Verify all modified and generated files.

- [ ] **Step 1: Format changed Dart files**

Run: `fvm dart format <changed Dart files>`.

- [ ] **Step 2: Run pronunciation regression suite**

Run: `fvm flutter test test/features/pronunciation`.

- [ ] **Step 3: Run static analysis**

Run: `fvm flutter analyze`.

- [ ] **Step 4: Build debug APK**

Run: `fvm flutter build apk --debug`.

- [ ] **Step 5: Inspect the final diff**

Confirm no unrelated files were overwritten and report the verification evidence that content-mismatched sentence attempts correctly remain without fabricated phonemes.
