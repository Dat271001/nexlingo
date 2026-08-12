import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';

part 'pronunciation_practice_event.freezed.dart';

@freezed
sealed class PronunciationPracticeEvent with _$PronunciationPracticeEvent {
  const factory PronunciationPracticeEvent.loadExercise(String exerciseId) =
      LoadExercise;

  const factory PronunciationPracticeEvent.loadDialogueTurn({
    required String dialogueId,
    required String turnId,
  }) = LoadDialogueTurn;

  const factory PronunciationPracticeEvent.requestMicrophonePermission() =
      RequestMicrophonePermission;

  const factory PronunciationPracticeEvent.openAppSettings() = OpenAppSettings;

  const factory PronunciationPracticeEvent.startRecording() = StartRecording;

  const factory PronunciationPracticeEvent.stopRecording() = StopRecording;

  const factory PronunciationPracticeEvent.cancelRecording() = CancelRecording;

  const factory PronunciationPracticeEvent.playReferenceAudio() =
      PlayReferenceAudio;

  const factory PronunciationPracticeEvent.playRecording() = PlayRecording;

  const factory PronunciationPracticeEvent.pausePlayback() = PausePlayback;

  const factory PronunciationPracticeEvent.stopAudio() = StopAudio;

  const factory PronunciationPracticeEvent.playbackCompleted() =
      PlaybackCompleted;

  const factory PronunciationPracticeEvent.discardRecording() =
      DiscardRecording;

  const factory PronunciationPracticeEvent.retakeRecording() = RetakeRecording;

  const factory PronunciationPracticeEvent.submitAssessment() =
      SubmitAssessment;

  const factory PronunciationPracticeEvent.cancelUpload() = CancelUpload;

  const factory PronunciationPracticeEvent.retryUpload() = RetryUpload;

  const factory PronunciationPracticeEvent.startNewAssessmentAfterFailure() =
      StartNewAssessmentAfterFailure;

  const factory PronunciationPracticeEvent.updateRecordingDuration(
    Duration duration,
  ) = UpdateRecordingDuration;

  const factory PronunciationPracticeEvent.updateAmplitude(double amplitude) =
      UpdateAmplitude;

  const factory PronunciationPracticeEvent.updateUploadProgress(
    int operationVersion,
    double progress,
  ) = UpdateUploadProgress;

  const factory PronunciationPracticeEvent.completeUpload(
    int operationVersion,
    Result<AssessmentResult> result,
  ) = CompleteUpload;

  const factory PronunciationPracticeEvent.analysisUpdated(
    AssessmentResult assessmentResult,
  ) = AnalysisUpdated;

  const factory PronunciationPracticeEvent.analysisFailed({
    required String attemptId,
    required AppFailure failure,
  }) = AnalysisFailed;
}
