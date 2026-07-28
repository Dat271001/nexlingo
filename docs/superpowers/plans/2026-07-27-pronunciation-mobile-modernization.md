# Pronunciation Mobile Modernization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Modernize the Nexlingo pronunciation Flutter feature UI and migrate pronunciation Bloc events/states to Freezed without changing the Backend API contract.

**Architecture:** Keep the existing feature-local BLoC architecture and shared design system. Use Freezed for strongly typed immutable events/states. Polish UI through small reusable pronunciation widgets and existing shared loading/error/empty components.

**Tech Stack:** Flutter 3.44.2, Dart 3.12.2, flutter_bloc, freezed, json_serializable, build_runner, FVM.

## Global Constraints

- Use `D:\Flutter_Projects\nexlingo_worktrees\phoneme-assessment-v1`.
- All Flutter commands use `fvm flutter` or `fvm dart`.
- Do not modify Backend or AI Service.
- Do not change API contract.
- Do not merge or push.
- Do not introduce BaseBloc unless proven needed; current decision is `NOT_NEEDED`.

---

### Task 1: Freezed pronunciation events and states

**Files:**
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_history_event.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_history_state.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_freezed_state_test.dart`

**Interfaces:**
- Produces Freezed classes preserving names such as `LoadExercise`, `PronunciationHistoryLoaded`, `PronunciationDetailRequested`.
- Produces `PronunciationPracticeState.copyWithCleared(...)` for nullable clearing semantics.

- [ ] Write failing tests for event equality, state equality, and copyWith.
- [ ] Run the focused test and verify it fails before implementation.
- [ ] Convert event/state files to Freezed.
- [ ] Update Bloc nullable-clearing calls to `copyWithCleared`.
- [ ] Run build_runner and focused Bloc tests.

### Task 2: Modernize presentation widgets

**Files:**
- Modify: `lib/features/practice/presentation/practice_page.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_history_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart`
- Modify/Create: `lib/features/pronunciation/presentation/widgets/*`
- Test: existing pronunciation widget tests.

**Interfaces:**
- Consumes existing domain entities and BLoC states.
- Produces polished UI without changing route or repository behavior.

- [ ] Add/adjust widget tests for practice entry, submitting state, fallback result, history, detail, word and phoneme chips.
- [ ] Verify relevant tests fail where current UI is outdated.
- [ ] Implement modern cards, badges, loading stage labels, and accessible phoneme chips.
- [ ] Run focused widget tests.

### Task 3: Verification and Android review

**Files:**
- Generated: `*.freezed.dart`
- Generated: existing `*.g.dart` when build_runner updates them.
- Screenshot evidence: `artifacts/ui-review/pronunciation/` (gitignored review artifact).

- [ ] Run `fvm flutter pub get`.
- [ ] Run `fvm dart run build_runner build --delete-conflicting-outputs`.
- [ ] Run `fvm dart format lib test`.
- [ ] Run `fvm flutter analyze`.
- [ ] Run `fvm flutter test`.
- [ ] Run `fvm flutter build apk --debug`.
- [ ] Run Android emulator review when available with `fvm flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000`.
- [ ] Capture screenshots and inspect for overflow/contrast/tap targets.
