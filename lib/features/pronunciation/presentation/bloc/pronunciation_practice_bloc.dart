import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';

@injectable
final class PronunciationPracticeBloc
    extends Bloc<PronunciationPracticeEvent, PronunciationPracticeState> {
  PronunciationPracticeBloc({
    required PronunciationExerciseRepository exerciseRepository,
    required AudioRecordingRepository recordingRepository,
    required AudioPlaybackRepository playbackRepository,
    required PronunciationAssessmentRepository assessmentRepository,
    required PermissionRepository permissionRepository,
  })  : _exerciseRepository = exerciseRepository,
        _recordingRepository = recordingRepository,
        _playbackRepository = playbackRepository,
        _assessmentRepository = assessmentRepository,
        _permissionRepository = permissionRepository,
        super(
          const PronunciationPracticeState(
            status: PronunciationPracticeStatus.initial,
          ),
        ) {
    on<LoadExercise>(_onLoadExercise);
    on<RequestMicrophonePermission>(_onRequestMicrophonePermission);
    on<PlayReferenceAudio>(_onPlayReferenceAudio, transformer: droppable());
    on<StopAudio>(_onStopAudio);
    on<StartRecording>(_onStartRecording, transformer: droppable());
    on<StopRecording>(_onStopRecording);
    on<PlayRecording>(_onPlayRecording, transformer: droppable());
    on<DiscardRecording>(_onDiscardRecording);
    on<SubmitAssessment>(_onSubmitAssessment, transformer: droppable());
    on<RetryUpload>(_onRetryUpload, transformer: droppable());
    on<RetryExercise>(_onRetryExercise);
    on<OpenAppSettings>(_onOpenAppSettings);
    on<_UpdateRecordingDuration>(_onUpdateRecordingDuration);
    on<_UpdateAmplitude>(_onUpdateAmplitude);
    on<_UpdateUploadProgress>(_onUpdateUploadProgress);
  }

  final PronunciationExerciseRepository _exerciseRepository;
  final AudioRecordingRepository _recordingRepository;
  final AudioPlaybackRepository _playbackRepository;
  final PronunciationAssessmentRepository _assessmentRepository;
  final PermissionRepository _permissionRepository;

  StreamSubscription<Duration>? _recordingDurationSubscription;
  StreamSubscription<double>? _amplitudeSubscription;
  StreamSubscription? _playbackStateSubscription;

  Future<void> _onLoadExercise(
    LoadExercise event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PronunciationPracticeStatus.loadingExercise,
        clearRecordedAudio: true,
        clearAssessmentResult: true,
        clearFailure: true,
      ),
    );

    final result = await _exerciseRepository.getExerciseById(event.exerciseId);

    result.fold(
      onSuccess: (exercise) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.exerciseLoaded,
          exercise: exercise,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.error,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onRequestMicrophonePermission(
    RequestMicrophonePermission event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final checkResult = await _permissionRepository.checkMicrophonePermission();

    final currentStatus =
        checkResult.dataOrNull ?? MicrophonePermissionStatus.notRequested;

    if (currentStatus == MicrophonePermissionStatus.granted) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.exerciseLoaded,
          permissionStatus: currentStatus,
        ),
      );
      return;
    }

    if (currentStatus == MicrophonePermissionStatus.permanentlyDenied) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.permissionPermanentlyDenied,
          permissionStatus: currentStatus,
        ),
      );
      return;
    }

    final requestResult =
        await _permissionRepository.requestMicrophonePermission();

    requestResult.fold(
      onSuccess: (permissionStatus) {
        switch (permissionStatus) {
          case MicrophonePermissionStatus.granted:
            emit(
              state.copyWith(
                status: PronunciationPracticeStatus.exerciseLoaded,
                permissionStatus: permissionStatus,
              ),
            );
          case MicrophonePermissionStatus.denied:
            emit(
              state.copyWith(
                status: PronunciationPracticeStatus.permissionDenied,
                permissionStatus: permissionStatus,
              ),
            );
          case MicrophonePermissionStatus.permanentlyDenied:
            emit(
              state.copyWith(
                status: PronunciationPracticeStatus.permissionPermanentlyDenied,
                permissionStatus: permissionStatus,
              ),
            );
          case MicrophonePermissionStatus.notRequested:
            break;
        }
      },
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.error,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onStartRecording(
    StartRecording event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    // Check permission first
    final checkResult = await _permissionRepository.checkMicrophonePermission();
    final permissionStatus = checkResult.dataOrNull;

    if (permissionStatus != MicrophonePermissionStatus.granted) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.permissionRequired,
        ),
      );
      return;
    }

    // Stop any active playback
    await _playbackRepository.stop();

    final result = await _recordingRepository.startRecording();

    result.fold(
      onSuccess: (_) {
        emit(state.copyWith(status: PronunciationPracticeStatus.recording));

        // Subscribe to duration and amplitude streams
        _recordingDurationSubscription =
            _recordingRepository.recordingDuration.listen(
          (duration) => add(_UpdateRecordingDuration(duration)),
        );

        _amplitudeSubscription = _recordingRepository.amplitude.listen(
          (amplitude) => add(_UpdateAmplitude(amplitude)),
        );
      },
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.error,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onStopRecording(
    StopRecording event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    // Cancel subscriptions
    await _recordingDurationSubscription?.cancel();
    await _amplitudeSubscription?.cancel();
    _recordingDurationSubscription = null;
    _amplitudeSubscription = null;

    final result = await _recordingRepository.stopRecording();

    result.fold(
      onSuccess: (recordedAudio) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recorded,
          recordedAudio: recordedAudio,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.error,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onPlayReferenceAudio(
    PlayReferenceAudio event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final referenceUrl = state.exercise?.referenceAudioUrl;
    if (referenceUrl == null) return;

    emit(state.copyWith(status: PronunciationPracticeStatus.playingReference));

    final result = await _playbackRepository.playFromUrl(referenceUrl);

    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.exerciseLoaded,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onPlayRecording(
    PlayRecording event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final recordedAudio = state.recordedAudio;
    if (recordedAudio == null) return;

    emit(state.copyWith(status: PronunciationPracticeStatus.playingRecording));

    final result =
        await _playbackRepository.playFromFile(recordedAudio.filePath);

    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recorded,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onStopAudio(
    StopAudio event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    await _playbackRepository.stop();

    // Return to appropriate state
    if (state.recordedAudio != null) {
      emit(state.copyWith(status: PronunciationPracticeStatus.recorded));
    } else {
      emit(state.copyWith(status: PronunciationPracticeStatus.exerciseLoaded));
    }
  }

  Future<void> _onDiscardRecording(
    DiscardRecording event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _recordingRepository.deleteRecording(recordedAudio.filePath);
    }

    emit(
      state.copyWith(
        status: PronunciationPracticeStatus.exerciseLoaded,
        clearRecordedAudio: true,
      ),
    );
  }

  Future<void> _onSubmitAssessment(
    SubmitAssessment event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final recordedAudio = state.recordedAudio;
    final exercise = state.exercise;

    if (recordedAudio == null || exercise == null) return;

    emit(
      state.copyWith(
        status: PronunciationPracticeStatus.uploading,
        uploadProgress: 0.0,
      ),
    );

    final correlationTimestamp = DateTime.now().microsecondsSinceEpoch;
    final result = await _assessmentRepository.assessPronunciation(
      AssessmentSubmissionCommand(
        targetText: exercise.targetText,
        exerciseId: exercise.id,
        audio: recordedAudio,
        idempotencyKey: 'practice-idempotency-$correlationTimestamp',
        clientId: 'practice-client-$correlationTimestamp',
        requestId: 'practice-request-$correlationTimestamp',
        onProgress: (progress) => add(_UpdateUploadProgress(progress)),
      ),
    );

    result.fold(
      onSuccess: (assessmentResult) async {
        // Delete recording file after successful assessment
        await _recordingRepository.deleteRecording(recordedAudio.filePath);

        emit(
          state.copyWith(
            status: PronunciationPracticeStatus.assessmentSuccess,
            assessmentResult: assessmentResult,
            clearRecordedAudio: true,
          ),
        );
      },
      onFailure: (failure) {
        // Check if MODEL_NOT_READY
        if (failure.message.contains('not ready')) {
          emit(
            state.copyWith(
              status: PronunciationPracticeStatus.modelNotReady,
              failure: failure,
            ),
          );
        } else {
          // Preserve recording for retry
          emit(
            state.copyWith(
              status: PronunciationPracticeStatus.error,
              failure: failure,
            ),
          );
        }
      },
    );
  }

  Future<void> _onRetryUpload(
    RetryUpload event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (state.recordedAudio != null) {
      add(const SubmitAssessment());
    }
  }

  Future<void> _onRetryExercise(
    RetryExercise event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _recordingRepository.deleteRecording(recordedAudio.filePath);
    }

    emit(
      state.copyWith(
        status: PronunciationPracticeStatus.exerciseLoaded,
        clearRecordedAudio: true,
        clearAssessmentResult: true,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onOpenAppSettings(
    OpenAppSettings event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    await _permissionRepository.openAppSettings();
  }

  void _onUpdateRecordingDuration(
    _UpdateRecordingDuration event,
    Emitter<PronunciationPracticeState> emit,
  ) {
    emit(state.copyWith(recordingDuration: event.duration));
  }

  void _onUpdateAmplitude(
    _UpdateAmplitude event,
    Emitter<PronunciationPracticeState> emit,
  ) {
    emit(state.copyWith(amplitude: event.amplitude));
  }

  void _onUpdateUploadProgress(
    _UpdateUploadProgress event,
    Emitter<PronunciationPracticeState> emit,
  ) {
    emit(state.copyWith(uploadProgress: event.progress));
  }

  @override
  Future<void> close() {
    _recordingDurationSubscription?.cancel();
    _amplitudeSubscription?.cancel();
    _playbackStateSubscription?.cancel();
    return super.close();
  }
}
