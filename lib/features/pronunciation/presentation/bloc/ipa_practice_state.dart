import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

enum IpaPracticeStatus {
  initial,
  loadingTarget,
  permissionNeeded,
  permissionDenied,
  permissionPermanentlyDenied,
  ready,
  recording,
  recorded,
  playingRecording,
  submitting,
  result,
  failure,
}

enum IpaPracticeFailureReason {
  invalidRoute,
  targetMismatch,
  targetUnavailable,
}

final class IpaPracticeState {
  const IpaPracticeState({
    required this.status,
    required this.phonemeId,
    required this.exampleWordId,
    this.phoneme,
    this.target,
    this.recordedAudio,
    this.recordingDuration,
    this.amplitude,
    this.result,
    this.failure,
    this.failureReason,
    this.isPlayingResultRecording = false,
  });

  const IpaPracticeState.initial()
    : status = IpaPracticeStatus.initial,
      phonemeId = 0,
      exampleWordId = 0,
      phoneme = null,
      target = null,
      recordedAudio = null,
      recordingDuration = null,
      amplitude = null,
      result = null,
      failure = null,
      failureReason = null,
      isPlayingResultRecording = false;

  final IpaPracticeStatus status;
  final int phonemeId;
  final int exampleWordId;
  final IpaPhoneme? phoneme;
  final IpaPracticeTarget? target;
  final RecordedAudio? recordedAudio;
  final Duration? recordingDuration;
  final double? amplitude;
  final IpaPracticeResult? result;
  final AppFailure? failure;
  final IpaPracticeFailureReason? failureReason;
  final bool isPlayingResultRecording;

  bool get isRecording => status == IpaPracticeStatus.recording;

  bool get canRecord =>
      status == IpaPracticeStatus.ready || status == IpaPracticeStatus.recorded;

  bool get canPlayRecording =>
      recordedAudio != null &&
      (status == IpaPracticeStatus.recorded ||
          status == IpaPracticeStatus.playingRecording);

  bool get canPlayResultRecording =>
      recordedAudio != null && status == IpaPracticeStatus.result;

  bool get canSubmit =>
      recordedAudio != null && status == IpaPracticeStatus.recorded;

  IpaPracticeState copyWith({
    IpaPracticeStatus? status,
    int? phonemeId,
    int? exampleWordId,
    IpaPhoneme? phoneme,
    IpaPracticeTarget? target,
    RecordedAudio? recordedAudio,
    Duration? recordingDuration,
    double? amplitude,
    IpaPracticeResult? result,
    AppFailure? failure,
    IpaPracticeFailureReason? failureReason,
    bool? isPlayingResultRecording,
    bool clearPhoneme = false,
    bool clearTarget = false,
    bool clearRecordedAudio = false,
    bool clearRecordingDuration = false,
    bool clearAmplitude = false,
    bool clearResult = false,
    bool clearFailure = false,
    bool clearFailureReason = false,
  }) {
    return IpaPracticeState(
      status: status ?? this.status,
      phonemeId: phonemeId ?? this.phonemeId,
      exampleWordId: exampleWordId ?? this.exampleWordId,
      phoneme: clearPhoneme ? null : phoneme ?? this.phoneme,
      target: clearTarget ? null : target ?? this.target,
      recordedAudio: clearRecordedAudio
          ? null
          : recordedAudio ?? this.recordedAudio,
      recordingDuration: clearRecordingDuration
          ? null
          : recordingDuration ?? this.recordingDuration,
      amplitude: clearAmplitude ? null : amplitude ?? this.amplitude,
      result: clearResult ? null : result ?? this.result,
      failure: clearFailure ? null : failure ?? this.failure,
      failureReason: clearFailureReason
          ? null
          : failureReason ?? this.failureReason,
      isPlayingResultRecording:
          isPlayingResultRecording ?? this.isPlayingResultRecording,
    );
  }
}
