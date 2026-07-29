import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_target.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_submission_session.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

part 'pronunciation_practice_state.freezed.dart';

enum PronunciationPracticeStatus {
  initial,
  loadingExercise,
  ready,
  requestingPermission,
  permissionDenied,
  permissionPermanentlyDenied,
  recording,
  recorded,
  playingReference,
  playingRecording,
  uploading,
  uploadCancelling,
  assessmentSuccess,
  recoverableError,
  modelNotReady,
  requestInProgress,
  terminalError,
}

@freezed
abstract class PronunciationPracticeState with _$PronunciationPracticeState {
  const factory PronunciationPracticeState({
    @Default(PronunciationPracticeStatus.initial)
    PronunciationPracticeStatus status,
    PronunciationExercise? exercise,
    PronunciationPracticeTarget? practiceTarget,
    RecordedAudio? recordedAudio,
    AssessmentResult? assessmentResult,
    Duration? recordingDuration,
    double? amplitude,
    double? uploadProgress,
    AppFailure? failure,
    MicrophonePermissionStatus? permissionStatus,
    PronunciationSubmissionSession? submissionSession,
    PronunciationFailureDetails? failureDetails,
    @Default(false) bool uploadCanBeCancelled,
    @Default(0) int operationVersion,
  }) = _PronunciationPracticeState;

  const PronunciationPracticeState._();

  bool get canRecord =>
      status == PronunciationPracticeStatus.ready ||
      status == PronunciationPracticeStatus.recorded;

  bool get canPlayReference =>
      exercise?.referenceAudioUrl != null &&
      practiceTarget?.referenceAudioUrl != null &&
      status != PronunciationPracticeStatus.recording &&
      status != PronunciationPracticeStatus.playingReference &&
      status != PronunciationPracticeStatus.uploading;

  bool get canSubmit =>
      recordedAudio != null && status == PronunciationPracticeStatus.recorded;
}

extension PronunciationPracticeStateClearCopy on PronunciationPracticeState {
  PronunciationPracticeState copyWithCleared({
    PronunciationPracticeStatus? status,
    PronunciationExercise? exercise,
    PronunciationPracticeTarget? practiceTarget,
    RecordedAudio? recordedAudio,
    AssessmentResult? assessmentResult,
    Duration? recordingDuration,
    double? amplitude,
    double? uploadProgress,
    AppFailure? failure,
    MicrophonePermissionStatus? permissionStatus,
    PronunciationSubmissionSession? submissionSession,
    PronunciationFailureDetails? failureDetails,
    bool? uploadCanBeCancelled,
    int? operationVersion,
    bool clearRecordedAudio = false,
    bool clearPracticeTarget = false,
    bool clearAssessmentResult = false,
    bool clearFailure = false,
    bool clearSubmissionSession = false,
    bool clearFailureDetails = false,
  }) {
    return copyWith(
      status: status ?? this.status,
      exercise: exercise ?? this.exercise,
      practiceTarget: clearPracticeTarget
          ? null
          : (practiceTarget ?? this.practiceTarget),
      recordedAudio: clearRecordedAudio
          ? null
          : (recordedAudio ?? this.recordedAudio),
      assessmentResult: clearAssessmentResult
          ? null
          : (assessmentResult ?? this.assessmentResult),
      recordingDuration: recordingDuration ?? this.recordingDuration,
      amplitude: amplitude ?? this.amplitude,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      failure: clearFailure ? null : (failure ?? this.failure),
      permissionStatus: permissionStatus ?? this.permissionStatus,
      submissionSession: clearSubmissionSession
          ? null
          : (submissionSession ?? this.submissionSession),
      failureDetails: clearFailureDetails
          ? null
          : (failureDetails ?? this.failureDetails),
      uploadCanBeCancelled: uploadCanBeCancelled ?? this.uploadCanBeCancelled,
      operationVersion: operationVersion ?? this.operationVersion,
    );
  }
}
