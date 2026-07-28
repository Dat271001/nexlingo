# Pronunciation Mobile V2 Modernization Design

## Context

Continue from `f5b37ae4cb90dd7c04c041bb22a2ea078f4c0783` in the linked worktree `D:\Flutter_Projects\nexlingo_worktrees\phoneme-assessment-v1`.

The previous migration already converted pronunciation Bloc/Event/State classes to Freezed. This v2 pass must not repeat that work and must not introduce `BaseBloc`, `BaseEvent`, `BaseState`, or `BasePage`.

## Model audit

- API DTOs: `AssessmentResponseDto`, `AttemptDetailResponseDto`, `AttemptListItemDto`, `AttemptListResponseDto`, `AssessmentModelDto`, `ProbabilitiesResponseDto`, `AudioQualityResponseDto`, `ContentMatchResponseDto`, `WordOperationResponseDto`, `MissingWordResponseDto`, `SubstitutedWordResponseDto`, `ExtraWordResponseDto`, `DetailedFeedbackErrorResponseDto`, `AlignmentResponseDto`, `PhonemeAssessmentResponseDto`, `WordFeedbackResponseDto`, `PhonemeResponseDto`, `DisplaySegmentResponseDto`, `ExerciseDto`.
- Domain entities: `AssessmentResult`, `PronunciationAttemptDetail`, `PronunciationAttemptSummary`, `PronunciationAttemptPage`, `PronunciationDetailedFeedback`, `PronunciationWordFeedback`, `PronunciationPhonemeFeedback`, `PronunciationContentMatch`, audio/session/exercise entities.
- Configuration/helper objects: repository query/session/audio helper types.
- Do not convert: API service definitions, repositories, recording/playback wrappers, constants.

## DTO decision

Convert pronunciation API DTOs to Freezed with `json_serializable` when they carry nested JSON, default lists, optional fallback fields, or benefit from equality/copyWith. Preserve existing `toEntity()` mapping functions and exact Backend JSON keys.

Keep domain entities manual for this pass. They are already the app boundary consumed by Bloc/UI; converting them would increase churn without being required to preserve JSON behavior.

## UI design

Result, history, and detail should use the existing design system: `ThemeData`, `ColorScheme`, `textTheme`, `AppSpacing`, `AppRadius`, `AppColors`, shared loading/error/empty widgets, and existing navigation.

The live result and persisted detail should share the same result components:

- target sentence panel;
- overall score/classification card with a professional unavailable state when score is null;
- content-match banner;
- word feedback card/list with icon + label, never color alone;
- phoneme chips grouped by word;
- collapsed technical details for attempt/model/content/phoneme metadata;
- result actions provided by the parent screen.

History should use modern cards showing sentence, created time, score or unavailable state, classification/content status, and a detail action. Existing pagination behavior must be preserved.

## Constraints

- Backend-only API from Flutter.
- No direct AI Service calls.
- No route changes.
- No API JSON field renames.
- `ASSESSED` with non-empty phonemes and `UNASSESSED` with empty phonemes/reason must both render safely.
- Do not display fake phonemes or null `likelyPronouncedAs`.
- All Flutter/Dart commands use FVM.

## Testing and verification

Add DTO tests for Freezed parsing/equality/copyWith/default lists and representative assessed/unassessed/mismatch payloads. Add widget tests for successful result, unavailable/no-speech, mismatch, history cards, detail reuse, and technical details expansion.

Run fresh:

```powershell
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm dart format lib test
fvm flutter analyze
fvm flutter test
fvm flutter build apk --debug
```

Physical Android review should use the real device returned by `adb devices -l` / `fvm flutter devices`, `adb reverse tcp:8000 tcp:8000`, and `API_BASE_URL=http://127.0.0.1:8000` for the physical device.
