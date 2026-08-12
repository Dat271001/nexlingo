# Pronunciation Mobile V2 Modernization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Convert appropriate pronunciation DTOs to Freezed and modernize result/history/detail UI without changing routes, Backend API, or recording behavior.

**Architecture:** Keep the existing repository/domain boundary. DTOs become Freezed JSON models with the same `toEntity()` methods; UI consumes existing domain entities through shared presentation components reused by live result and detail screens.

**Tech Stack:** Flutter, Dart, flutter_bloc, freezed, json_serializable, build_runner, FVM, Material 3 design system.

## Global Constraints

- Do not create `BaseBloc`, `BaseEvent`, `BaseState`, or `BasePage`.
- Do not change Backend or AI Service.
- Do not change routes or API JSON field names.
- Preserve all current recording/upload/history/detail behavior.
- Use FVM for every Flutter/Dart command.
- Commit generated `.freezed.dart` and `.g.dart` files; never edit generated files manually.

---

### Task 1: DTO Freezed migration

**Files:**
- Modify: `lib/features/pronunciation/data/dto/*.dart`
- Test: `test/features/pronunciation/data/dto/pronunciation_freezed_dto_contract_test.dart`

**Interfaces:**
- Consumes: Backend JSON keys already used by existing DTO tests.
- Produces: Freezed DTO classes with existing class names, `fromJson`, `toJson`, `copyWith`, value equality, and unchanged `toEntity()`.

- [ ] Write failing DTO contract tests for assessed, unassessed/no-speech, content mismatch, history list, detail response, model metadata, equality, copyWith, and default list parsing.
- [ ] Run focused DTO tests and confirm the new Freezed-specific assertions fail before implementation.
- [ ] Convert selected DTOs to Freezed factories while preserving class names and `@JsonKey` names/defaults.
- [ ] Run build_runner and focused DTO tests until green.

### Task 2: Shared result components

**Files:**
- Create/modify widgets under `lib/features/pronunciation/presentation/widgets/`
- Test: `test/features/pronunciation/presentation/widgets/assessment_result_card_test.dart`

**Interfaces:**
- Consumes: `AssessmentResult`, `PronunciationAttemptDetail`, `PronunciationDetailedFeedback`, `PronunciationAttemptSummary`.
- Produces: reusable score card, word/phoneme feedback, result actions, technical details widgets.

- [ ] Write failing widget tests for score unavailable, content mismatch, word status labels/icons, grouped phonemes, and collapsed/expanded technical details.
- [ ] Implement shared result components using existing design foundations.
- [ ] Update `AssessmentResultCard` to compose the shared components.
- [ ] Run focused result widget tests until green.

### Task 3: History and detail modernization

**Files:**
- Modify: `pronunciation_history_screen.dart`, `pronunciation_attempt_detail_screen.dart`, `attempt_summary_tile.dart`, `attempt_detail_card.dart`
- Test: existing history/detail widget tests plus new cases if required.

**Interfaces:**
- Consumes: `PronunciationHistoryState`, `PronunciationDetailState`.
- Produces: modern history cards and detail screen reusing live result components.

- [ ] Write failing tests for modern history card data/error/empty rendering and detail rendering through shared result components.
- [ ] Replace outdated list/detail presentation while preserving pagination and navigation.
- [ ] Run focused history/detail widget tests until green.

### Task 4: Final verification and Android review

**Files:**
- Modify: `.gitignore` only if `artifacts/ui-review/pronunciation-v2/` is not ignored.

- [ ] Run `fvm flutter pub get`.
- [ ] Run `fvm dart run build_runner build --delete-conflicting-outputs`.
- [ ] Run `fvm dart format lib test`.
- [ ] Run `fvm flutter analyze`.
- [ ] Run `fvm flutter test`.
- [ ] Run `fvm flutter build apk --debug`.
- [ ] Run Android device review with `adb reverse tcp:8000 tcp:8000` and physical-device API URL `http://127.0.0.1:8000`.
- [ ] Commit focused changes.
