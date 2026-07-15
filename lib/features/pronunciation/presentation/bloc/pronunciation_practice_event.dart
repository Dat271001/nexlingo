import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';

sealed class PronunciationPracticeEvent {
  const PronunciationPracticeEvent();

  factory PronunciationPracticeEvent.updateRecordingDuration(
    Duration duration,
  ) = _UpdateRecordingDuration;

  factory PronunciationPracticeEvent.updateAmplitude(
    double amplitude,
  ) = _UpdateAmplitude;

  factory PronunciationPracticeEvent.updateUploadProgress(
    double progress,
  ) = _UpdateUploadProgress;

  factory PronunciationPracticeEvent.completeUpload(
    int operationVersion,
    Result<AssessmentResult> result,
  ) = _CompleteUpload;

  Duration? get recordingDurationUpdate => null;
  double? get amplitudeUpdate => null;
  double? get uploadProgressUpdate => null;
  int? get completedOperationVersion => null;
  Result<AssessmentResult>? get completedUploadResult => null;
}

final class LoadExercise extends PronunciationPracticeEvent {
  const LoadExercise(this.exerciseId);

  final String exerciseId;
}

final class RequestMicrophonePermission extends PronunciationPracticeEvent {
  const RequestMicrophonePermission();
}

final class OpenAppSettings extends PronunciationPracticeEvent {
  const OpenAppSettings();
}

final class StartRecording extends PronunciationPracticeEvent {
  const StartRecording();
}

final class StopRecording extends PronunciationPracticeEvent {
  const StopRecording();
}

final class CancelRecording extends PronunciationPracticeEvent {
  const CancelRecording();
}

final class PlayReferenceAudio extends PronunciationPracticeEvent {
  const PlayReferenceAudio();
}

final class PlayRecording extends PronunciationPracticeEvent {
  const PlayRecording();
}

final class PausePlayback extends PronunciationPracticeEvent {
  const PausePlayback();
}

final class StopAudio extends PronunciationPracticeEvent {
  const StopAudio();
}

final class PlaybackCompleted extends PronunciationPracticeEvent {
  const PlaybackCompleted();
}

final class DiscardRecording extends PronunciationPracticeEvent {
  const DiscardRecording();
}

final class RetakeRecording extends PronunciationPracticeEvent {
  const RetakeRecording();
}

final class SubmitAssessment extends PronunciationPracticeEvent {
  const SubmitAssessment();
}

final class CancelUpload extends PronunciationPracticeEvent {
  const CancelUpload();
}

final class RetryUpload extends PronunciationPracticeEvent {
  const RetryUpload();
}

final class StartNewAssessmentAfterFailure extends PronunciationPracticeEvent {
  const StartNewAssessmentAfterFailure();
}

final class _UpdateRecordingDuration extends PronunciationPracticeEvent {
  const _UpdateRecordingDuration(this.duration);

  final Duration duration;

  @override
  Duration get recordingDurationUpdate => duration;
}

final class _UpdateAmplitude extends PronunciationPracticeEvent {
  const _UpdateAmplitude(this.amplitude);

  final double amplitude;

  @override
  double get amplitudeUpdate => amplitude;
}

final class _UpdateUploadProgress extends PronunciationPracticeEvent {
  const _UpdateUploadProgress(this.progress);

  final double progress;

  @override
  double get uploadProgressUpdate => progress;
}

final class _CompleteUpload extends PronunciationPracticeEvent {
  const _CompleteUpload(this.operationVersion, this.result);

  final int operationVersion;
  final Result<AssessmentResult> result;

  @override
  int get completedOperationVersion => operationVersion;

  @override
  Result<AssessmentResult> get completedUploadResult => result;
}
