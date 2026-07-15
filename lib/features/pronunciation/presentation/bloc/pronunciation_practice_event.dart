abstract base class PronunciationPracticeEvent {
  const PronunciationPracticeEvent();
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
