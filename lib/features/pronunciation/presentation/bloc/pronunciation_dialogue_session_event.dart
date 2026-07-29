import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';

part 'pronunciation_dialogue_session_event.freezed.dart';

@freezed
sealed class PronunciationDialogueSessionEvent
    with _$PronunciationDialogueSessionEvent {
  const factory PronunciationDialogueSessionEvent.started(String dialogueId) =
      PronunciationDialogueSessionStarted;

  const factory PronunciationDialogueSessionEvent.resumed(String dialogueId) =
      PronunciationDialogueSessionResumed;

  const factory PronunciationDialogueSessionEvent.partnerTurnPresented(
    String turnId,
  ) = PartnerTurnPresented;

  const factory PronunciationDialogueSessionEvent.partnerSpeechRequested(
    String turnId,
  ) = PartnerSpeechRequested;

  const factory PronunciationDialogueSessionEvent.partnerSpeechCompleted(
    String turnId,
  ) = PartnerSpeechCompleted;

  const factory PronunciationDialogueSessionEvent.partnerSpeechFailed(
    String turnId,
  ) = PartnerSpeechFailed;

  const factory PronunciationDialogueSessionEvent.learnerTurnActivated(
    String turnId,
  ) = LearnerTurnActivated;

  const factory PronunciationDialogueSessionEvent.recordingStarted() =
      DialogueRecordingStarted;

  const factory PronunciationDialogueSessionEvent.recordingStopped() =
      DialogueRecordingStopped;

  const factory PronunciationDialogueSessionEvent.recordingCancelled() =
      DialogueRecordingCancelled;

  const factory PronunciationDialogueSessionEvent.assessmentSubmitted() =
      DialogueAssessmentSubmitted;

  const factory PronunciationDialogueSessionEvent.assessmentSucceeded(
    AssessmentResult assessment,
  ) = PronunciationDialogueSessionAssessmentSucceeded;

  const factory PronunciationDialogueSessionEvent.assessmentFailed(
    AppFailure error,
  ) = DialogueAssessmentFailed;

  const factory PronunciationDialogueSessionEvent.quickFeedbackDetailsRequested() =
      QuickFeedbackDetailsRequested;

  const factory PronunciationDialogueSessionEvent.retryCurrentTurnRequested() =
      RetryCurrentTurnRequested;

  const factory PronunciationDialogueSessionEvent.continueRequested() =
      ContinueRequested;

  const factory PronunciationDialogueSessionEvent.restartDialogueRequested() =
      RestartDialogueRequested;

  const factory PronunciationDialogueSessionEvent.weakTurnSelected(
    String turnId,
  ) = WeakTurnSelected;
}
