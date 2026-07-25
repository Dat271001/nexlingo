import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_submission_session.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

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
    this.submissionSession,
    this.failureDetails,
    this.uploadCanBeCancelled = false,
    this.operationVersion = 0,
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
  final PronunciationSubmissionSession? submissionSession;
  final PronunciationFailureDetails? failureDetails;
  final bool uploadCanBeCancelled;
  final int operationVersion;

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
    PronunciationSubmissionSession? submissionSession,
    PronunciationFailureDetails? failureDetails,
    bool? uploadCanBeCancelled,
    int? operationVersion,
    bool clearRecordedAudio = false,
    bool clearAssessmentResult = false,
    bool clearFailure = false,
    bool clearSubmissionSession = false,
    bool clearFailureDetails = false,
  }) {
    return PronunciationPracticeState(
      status: status ?? this.status,
      exercise: exercise ?? this.exercise,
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

  bool get canRecord =>
      status == PronunciationPracticeStatus.ready ||
      status == PronunciationPracticeStatus.recorded;

  bool get canPlayReference =>
      exercise?.referenceAudioUrl != null &&
      status != PronunciationPracticeStatus.recording &&
      status != PronunciationPracticeStatus.playingReference &&
      status != PronunciationPracticeStatus.uploading;

  bool get canSubmit =>
      recordedAudio != null && status == PronunciationPracticeStatus.recorded;
}
