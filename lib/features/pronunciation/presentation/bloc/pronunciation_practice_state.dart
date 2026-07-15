import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

enum PronunciationPracticeStatus {
  initial,
  loadingExercise,
  exerciseLoaded,
  permissionRequired,
  permissionDenied,
  permissionPermanentlyDenied,
  recording,
  recorded,
  playingReference,
  playingRecording,
  uploading,
  assessmentSuccess,
  modelNotReady,
  error,
}

final class PronunciationPracticeState {
  const PronunciationPracticeState({
    required this.status,
    this.exercise,
    this.recordedAudio,
    this.assessmentResult,
    this.recordingDuration,
    this.amplitude,
    this.uploadProgress,
    this.failure,
    this.permissionStatus,
  });

  final PronunciationPracticeStatus status;
  final PronunciationExercise? exercise;
  final RecordedAudio? recordedAudio;
  final AssessmentResult? assessmentResult;
  final Duration? recordingDuration;
  final double? amplitude;
  final double? uploadProgress;
  final AppFailure? failure;
  final MicrophonePermissionStatus? permissionStatus;

  PronunciationPracticeState copyWith({
    PronunciationPracticeStatus? status,
    PronunciationExercise? exercise,
    RecordedAudio? recordedAudio,
    AssessmentResult? assessmentResult,
    Duration? recordingDuration,
    double? amplitude,
    double? uploadProgress,
    AppFailure? failure,
    MicrophonePermissionStatus? permissionStatus,
    bool clearRecordedAudio = false,
    bool clearAssessmentResult = false,
    bool clearFailure = false,
  }) {
    return PronunciationPracticeState(
      status: status ?? this.status,
      exercise: exercise ?? this.exercise,
      recordedAudio:
          clearRecordedAudio ? null : (recordedAudio ?? this.recordedAudio),
      assessmentResult: clearAssessmentResult
          ? null
          : (assessmentResult ?? this.assessmentResult),
      recordingDuration: recordingDuration ?? this.recordingDuration,
      amplitude: amplitude ?? this.amplitude,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      failure: clearFailure ? null : (failure ?? this.failure),
      permissionStatus: permissionStatus ?? this.permissionStatus,
    );
  }

  bool get canRecord =>
      status == PronunciationPracticeStatus.exerciseLoaded ||
      status == PronunciationPracticeStatus.recorded;

  bool get canPlayReference =>
      exercise?.referenceAudioUrl != null &&
      status != PronunciationPracticeStatus.recording &&
      status != PronunciationPracticeStatus.playingReference;

  bool get canSubmit =>
      recordedAudio != null && status == PronunciationPracticeStatus.recorded;
}
