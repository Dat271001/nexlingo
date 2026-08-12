import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_target.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_submission_session.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart';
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
    required PronunciationAttemptRepository attemptRepository,
    required PronunciationDialogueRepository dialogueRepository,
    required PermissionRepository permissionRepository,
    required ClientIdStore clientIdStore,
    @ignoreParam PronunciationAttemptAnalysisCoordinator? analysisCoordinator,
    @ignoreParam String Function()? idempotencyKeyFactory,
    @ignoreParam String Function()? requestIdFactory,
  }) : _exerciseRepository = exerciseRepository,
       _recordingRepository = recordingRepository,
       _playbackRepository = playbackRepository,
       _assessmentRepository = assessmentRepository,
       _attemptAnalysisCoordinator =
           analysisCoordinator ??
           PronunciationAttemptAnalysisCoordinator(
             repository: attemptRepository,
           ),
       _attemptRepository = attemptRepository,
       _dialogueRepository = dialogueRepository,
       _permissionRepository = permissionRepository,
       _clientIdStore = clientIdStore,
       _idempotencyKeyFactory = idempotencyKeyFactory ?? _defaultIdempotencyKey,
       _requestIdFactory = requestIdFactory ?? _defaultRequestId,
       super(
         const PronunciationPracticeState(
           status: PronunciationPracticeStatus.initial,
         ),
       ) {
    on<PronunciationPracticeEvent>(_onEvent, transformer: sequential());
    _playbackStateSubscription = _playbackRepository.playbackState.listen((
      playbackState,
    ) {
      if (playbackState == PlaybackState.completed && !isClosed) {
        add(const PlaybackCompleted());
      }
    });
  }

  final PronunciationExerciseRepository _exerciseRepository;
  final AudioRecordingRepository _recordingRepository;
  final AudioPlaybackRepository _playbackRepository;
  final PronunciationAssessmentRepository _assessmentRepository;
  final PronunciationAttemptAnalysisCoordinator _attemptAnalysisCoordinator;
  final PronunciationAttemptRepository _attemptRepository;
  final PronunciationDialogueRepository _dialogueRepository;
  final PermissionRepository _permissionRepository;
  final ClientIdStore _clientIdStore;
  final String Function() _idempotencyKeyFactory;
  final String Function() _requestIdFactory;

  StreamSubscription<Duration>? _recordingDurationSubscription;
  StreamSubscription<double>? _amplitudeSubscription;
  StreamSubscription<PlaybackState>? _playbackStateSubscription;
  StreamSubscription<Result<AssessmentResult>>? _attemptAnalysisSubscription;
  CancelToken? _activeUploadCancelToken;
  Completer<void>? _recordingStartCompletion;
  int _operationVersion = 0;
  bool _isClosing = false;
  bool _recordingStartCancelRequested = false;

  Future<void> _onEvent(
    PronunciationPracticeEvent event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (event case AnalysisUpdated(:final assessmentResult)) {
      _onAnalysisUpdated(assessmentResult, emit);
      return;
    }

    if (event case AnalysisFailed(:final attemptId, :final failure)) {
      _onAnalysisFailed(attemptId, failure, emit);
      return;
    }

    if (event case CompleteUpload(:final operationVersion, :final result)) {
      await _onCompleteUpload(operationVersion, result, emit);
      return;
    }

    if (event case UpdateRecordingDuration(:final duration)) {
      if (state.status == PronunciationPracticeStatus.recording) {
        emit(state.copyWith(recordingDuration: duration));
      }
      return;
    }

    if (event case UpdateAmplitude(:final amplitude)) {
      if (state.status == PronunciationPracticeStatus.recording) {
        emit(state.copyWith(amplitude: amplitude));
      }
      return;
    }

    if (event case UpdateUploadProgress(
      :final operationVersion,
      :final progress,
    )) {
      if (operationVersion == _operationVersion &&
          state.status == PronunciationPracticeStatus.uploading) {
        emit(
          state.copyWith(uploadProgress: progress.clamp(0.0, 1.0).toDouble()),
        );
      }
      return;
    }

    switch (event) {
      case LoadExercise():
        await _onLoadExercise(event, emit);
      case LoadDialogueTurn():
        await _onLoadDialogueTurn(event, emit);
      case RequestMicrophonePermission():
        await _onRequestMicrophonePermission(emit);
      case OpenAppSettings():
        await _permissionRepository.openAppSettings();
      case StartRecording():
        await _onStartRecording(emit);
      case StopRecording():
        await _onStopRecording(emit);
      case CancelRecording():
        await _onCancelRecording(emit);
      case PlayReferenceAudio():
        await _onPlayReferenceAudio(emit);
      case PlayRecording():
        await _onPlayRecording(emit);
      case PausePlayback():
        await _onPausePlayback(emit);
      case StopAudio() || PlaybackCompleted():
        await _onStopAudio(emit);
      case DiscardRecording():
        await _onDiscardRecording(emit);
      case RetakeRecording():
        await _onRetakeRecording(emit);
      case SubmitAssessment():
        _onSubmitAssessment(emit);
      case CancelUpload():
        _onCancelUpload(emit);
      case RetryUpload():
        await _onRetryUpload(emit);
      case StartNewAssessmentAfterFailure():
        _onStartNewAssessmentAfterFailure(emit);
      default:
        return;
    }
  }

  Future<void> _onLoadExercise(
    LoadExercise event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    _cancelActiveUpload();
    await _cancelAttemptAnalysis();
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _recordingRepository.deleteRecording(recordedAudio.filePath);
    }

    emit(
      state.copyWithCleared(
        status: PronunciationPracticeStatus.loadingExercise,
        uploadProgress: 0,
        uploadCanBeCancelled: false,
        operationVersion: _operationVersion,
        clearRecordedAudio: true,
        clearAssessmentResult: true,
        clearFailure: true,
        clearSubmissionSession: true,
        clearFailureDetails: true,
      ),
    );

    final result = await _exerciseRepository.getExerciseById(event.exerciseId);
    result.fold(
      onSuccess: (exercise) => emit(
        state.copyWithCleared(
          status: PronunciationPracticeStatus.ready,
          exercise: exercise,
          practiceTarget: PronunciationPracticeTarget.sentence(exercise),
          clearFailure: true,
          clearFailureDetails: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onLoadDialogueTurn(
    LoadDialogueTurn event,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    _cancelActiveUpload();
    await _cancelAttemptAnalysis();
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _recordingRepository.deleteRecording(recordedAudio.filePath);
    }
    emit(
      state.copyWithCleared(
        status: PronunciationPracticeStatus.loadingExercise,
        uploadProgress: 0,
        uploadCanBeCancelled: false,
        operationVersion: _operationVersion,
        clearRecordedAudio: true,
        clearAssessmentResult: true,
        clearFailure: true,
        clearSubmissionSession: true,
        clearFailureDetails: true,
      ),
    );

    final result = await _dialogueRepository.getDialogueDetail(
      event.dialogueId,
    );
    result.fold(
      onSuccess: (dialogue) {
        final turn = dialogue.turnById(event.turnId);
        if (turn == null) {
          emit(
            state.copyWith(
              status: PronunciationPracticeStatus.recoverableError,
              failure: const AppFailure(
                code: AppErrorCode.validation,
                message: 'Không tìm thấy lượt thoại cần luyện.',
              ),
            ),
          );
          return;
        }
        if (!turn.isAssessable) {
          emit(
            state.copyWith(
              status: PronunciationPracticeStatus.recoverableError,
              failure: const AppFailure(
                code: AppErrorCode.validation,
                message:
                    'LÆ°á»£t nÃ y lÃ  lá»i thoáº¡i máº«u. HÃ£y chá»n lÆ°á»£t cá»§a báº¡n Ä‘á»ƒ luyá»‡n.',
              ),
            ),
          );
          return;
        }
        emit(
          state.copyWithCleared(
            status: PronunciationPracticeStatus.ready,
            practiceTarget: PronunciationPracticeTarget.dialogueTurn(
              dialogue: dialogue,
              turn: turn,
            ),
            clearFailure: true,
            clearFailureDetails: true,
          ),
        );
      },
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onRequestMicrophonePermission(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    emit(
      state.copyWithCleared(
        status: PronunciationPracticeStatus.requestingPermission,
        clearFailure: true,
        clearFailureDetails: true,
      ),
    );

    final checkResult = await _permissionRepository.checkMicrophonePermission();
    final checkFailure = checkResult.failureOrNull;
    if (checkFailure != null) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          failure: checkFailure,
        ),
      );
      return;
    }

    final currentStatus =
        checkResult.dataOrNull ?? MicrophonePermissionStatus.notRequested;
    if (currentStatus == MicrophonePermissionStatus.granted) {
      emit(
        state.copyWith(status: _restingStatus, permissionStatus: currentStatus),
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

    final requestResult = await _permissionRepository
        .requestMicrophonePermission();
    final requestFailure = requestResult.failureOrNull;
    if (requestFailure != null) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          failure: requestFailure,
        ),
      );
      return;
    }
    _emitPermissionStatus(
      requestResult.dataOrNull ?? MicrophonePermissionStatus.denied,
      emit,
    );
  }

  void _emitPermissionStatus(
    MicrophonePermissionStatus permissionStatus,
    Emitter<PronunciationPracticeState> emit,
  ) {
    final status = switch (permissionStatus) {
      MicrophonePermissionStatus.granted => _restingStatus,
      MicrophonePermissionStatus.denied =>
        PronunciationPracticeStatus.permissionDenied,
      MicrophonePermissionStatus.permanentlyDenied =>
        PronunciationPracticeStatus.permissionPermanentlyDenied,
      MicrophonePermissionStatus.notRequested =>
        PronunciationPracticeStatus.permissionDenied,
    };
    emit(state.copyWith(status: status, permissionStatus: permissionStatus));
  }

  Future<void> _onStartRecording(
    Emitter<PronunciationPracticeState> emit, {
    bool isRetake = false,
  }) async {
    final canStart =
        state.status == PronunciationPracticeStatus.ready ||
        state.status == PronunciationPracticeStatus.recorded ||
        (isRetake &&
            switch (state.status) {
              PronunciationPracticeStatus.recoverableError ||
              PronunciationPracticeStatus.modelNotReady ||
              PronunciationPracticeStatus.requestInProgress ||
              PronunciationPracticeStatus.terminalError => true,
              _ => false,
            });
    if (!canStart) {
      return;
    }

    final startCompletion = Completer<void>();
    _recordingStartCompletion = startCompletion;
    _recordingStartCancelRequested = false;
    try {
      await _startRecording(emit);
    } finally {
      if (identical(_recordingStartCompletion, startCompletion)) {
        _recordingStartCompletion = null;
      }
      if (!startCompletion.isCompleted) {
        startCompletion.complete();
      }
    }
  }

  Future<void> _startRecording(Emitter<PronunciationPracticeState> emit) async {
    final permissionResult = await _permissionRepository
        .checkMicrophonePermission();
    if (_isClosingOrClosed) {
      return;
    }
    final permissionFailure = permissionResult.failureOrNull;
    if (permissionFailure != null) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          failure: permissionFailure,
        ),
      );
      return;
    }

    final permissionStatus = permissionResult.dataOrNull;
    if (permissionStatus != MicrophonePermissionStatus.granted) {
      await _onRequestMicrophonePermission(emit);
      return;
    }

    await _playbackRepository.stop();
    if (_isClosingOrClosed) {
      return;
    }
    final previousRecording = state.recordedAudio;
    if (previousRecording != null) {
      await _recordingRepository.deleteRecording(previousRecording.filePath);
    }
    if (_isClosingOrClosed) {
      return;
    }

    final result = await _recordingRepository.startRecording();
    if (_isClosingOrClosed) {
      if (result.isSuccess && !_recordingStartCancelRequested) {
        await _runCleanup(_recordingRepository.cancelRecording);
      }
      return;
    }
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWithCleared(
          status: PronunciationPracticeStatus.recoverableError,
          failure: failure,
          clearRecordedAudio: previousRecording != null,
          clearSubmissionSession: previousRecording != null,
        ),
      );
      return;
    }

    await _cancelRecordingSubscriptions();
    if (_isClosingOrClosed) {
      if (!_recordingStartCancelRequested) {
        await _runCleanup(_recordingRepository.cancelRecording);
      }
      return;
    }
    _recordingDurationSubscription = _recordingRepository.recordingDuration
        .listen((duration) {
          if (!isClosed) {
            add(UpdateRecordingDuration(duration));
          }
        });
    _amplitudeSubscription = _recordingRepository.amplitude.listen((amplitude) {
      if (!isClosed) {
        add(UpdateAmplitude(amplitude));
      }
    });
    if (_isClosingOrClosed) {
      await _cancelRecordingSubscriptions();
      if (!_recordingStartCancelRequested) {
        await _runCleanup(_recordingRepository.cancelRecording);
      }
      return;
    }
    emit(
      state.copyWithCleared(
        status: PronunciationPracticeStatus.recording,
        recordingDuration: Duration.zero,
        amplitude: 0,
        clearRecordedAudio: true,
        clearAssessmentResult: true,
        clearFailure: true,
        clearSubmissionSession: true,
        clearFailureDetails: true,
      ),
    );
  }

  Future<void> _onStopRecording(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (state.status != PronunciationPracticeStatus.recording) {
      return;
    }
    await _cancelRecordingSubscriptions();
    final result = await _recordingRepository.stopRecording();
    result.fold(
      onSuccess: (recordedAudio) => emit(
        state.copyWithCleared(
          status: PronunciationPracticeStatus.recorded,
          recordedAudio: recordedAudio,
          clearFailure: true,
          clearSubmissionSession: true,
          clearFailureDetails: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> _onCancelRecording(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (state.status != PronunciationPracticeStatus.recording) {
      return;
    }
    await _cancelRecordingSubscriptions();
    final result = await _recordingRepository.cancelRecording();
    final failure = result.failureOrNull;
    emit(
      state.copyWithCleared(
        status: failure == null
            ? PronunciationPracticeStatus.ready
            : PronunciationPracticeStatus.recoverableError,
        failure: failure,
        clearRecordedAudio: true,
        clearSubmissionSession: true,
        clearFailure: failure == null,
        clearFailureDetails: true,
      ),
    );
  }

  Future<void> _onPlayReferenceAudio(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (state.status == PronunciationPracticeStatus.recording ||
        state.status == PronunciationPracticeStatus.uploading) {
      return;
    }
    final referenceUrl = state.practiceTarget?.referenceAudioUrl;
    if (referenceUrl == null) {
      return;
    }
    await _playbackRepository.stop();
    emit(state.copyWith(status: PronunciationPracticeStatus.playingReference));
    final result = await _playbackRepository.playFromUrl(referenceUrl);
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: _restingStatus, failure: failure));
    }
  }

  Future<void> _onPlayRecording(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final recordedAudio = state.recordedAudio;
    if (recordedAudio == null ||
        state.status == PronunciationPracticeStatus.recording ||
        state.status == PronunciationPracticeStatus.uploading) {
      return;
    }
    await _playbackRepository.stop();
    emit(state.copyWith(status: PronunciationPracticeStatus.playingRecording));
    final result = await _playbackRepository.playFromFile(
      recordedAudio.filePath,
    );
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recorded,
          failure: failure,
        ),
      );
    }
  }

  Future<void> _onPausePlayback(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (state.status != PronunciationPracticeStatus.playingReference &&
        state.status != PronunciationPracticeStatus.playingRecording) {
      return;
    }
    final result = await _playbackRepository.pause();
    emit(
      state.copyWithCleared(
        status: _restingStatus,
        failure: result.failureOrNull,
        clearFailure: result.isSuccess,
      ),
    );
  }

  Future<void> _onStopAudio(Emitter<PronunciationPracticeState> emit) async {
    if (state.status != PronunciationPracticeStatus.playingReference &&
        state.status != PronunciationPracticeStatus.playingRecording) {
      return;
    }
    final result = await _playbackRepository.stop();
    emit(
      state.copyWithCleared(
        status: _restingStatus,
        failure: result.failureOrNull,
        clearFailure: result.isSuccess,
      ),
    );
  }

  Future<void> _onDiscardRecording(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final recordedAudio = state.recordedAudio;
    if (recordedAudio == null ||
        state.status == PronunciationPracticeStatus.uploading) {
      return;
    }
    await _playbackRepository.stop();
    final result = await _recordingRepository.deleteRecording(
      recordedAudio.filePath,
    );
    final failure = result.failureOrNull;
    emit(
      state.copyWithCleared(
        status: failure == null
            ? PronunciationPracticeStatus.ready
            : PronunciationPracticeStatus.recoverableError,
        failure: failure,
        clearRecordedAudio: failure == null,
        clearAssessmentResult: failure == null,
        clearSubmissionSession: failure == null,
        clearFailure: failure == null,
        clearFailureDetails: failure == null,
      ),
    );
  }

  Future<void> _onRetakeRecording(
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (state.recordedAudio == null ||
        state.status == PronunciationPracticeStatus.uploading) {
      return;
    }
    await _onStartRecording(emit, isRetake: true);
  }

  void _onSubmitAssessment(Emitter<PronunciationPracticeState> emit) {
    if (state.status != PronunciationPracticeStatus.recorded) {
      return;
    }
    final recordedAudio = state.recordedAudio;
    if (recordedAudio == null || state.practiceTarget == null) {
      return;
    }
    final session =
        state.submissionSession ??
        PronunciationSubmissionSession(
          recordedAudio: recordedAudio,
          idempotencyKey: _idempotencyKeyFactory(),
        );
    _beginUpload(session, emit);
  }

  void _onCancelUpload(Emitter<PronunciationPracticeState> emit) {
    if (state.status != PronunciationPracticeStatus.uploading) {
      return;
    }
    _activeUploadCancelToken?.cancel('Upload cancelled by user');
    _activeUploadCancelToken = null;
    _operationVersion++;
    emit(
      state.copyWith(
        status: PronunciationPracticeStatus.recorded,
        recordedAudio: state.submissionSession?.recordedAudio,
        uploadProgress: 0,
        uploadCanBeCancelled: false,
        operationVersion: _operationVersion,
      ),
    );
  }

  Future<void> _onRetryUpload(Emitter<PronunciationPracticeState> emit) async {
    final session = state.submissionSession;
    if (session == null || state.practiceTarget == null) {
      return;
    }
    final canRetry =
        state.status == PronunciationPracticeStatus.recorded ||
        state.status == PronunciationPracticeStatus.recoverableError ||
        state.status == PronunciationPracticeStatus.modelNotReady ||
        state.status == PronunciationPracticeStatus.requestInProgress;
    if (!canRetry ||
        session.failureDisposition ==
            SubmissionFailureDisposition.terminalRetryNewKey) {
      return;
    }
    if (session.failureDisposition ==
            SubmissionFailureDisposition.requestInProgress &&
        session.attemptId != null) {
      await _refreshAttempt(session, emit);
      return;
    }
    _beginUpload(session, emit);
  }

  Future<void> _refreshAttempt(
    PronunciationSubmissionSession session,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    final attemptId = session.attemptId;
    if (attemptId == null) {
      return;
    }
    final result = await _attemptRepository.getAttempt(attemptId);
    final detail = result.dataOrNull;
    if (detail != null) {
      await _applyAttemptDetail(detail, session, emit);
      return;
    }

    final failure = result.failureOrNull!;
    final details = _failureDetails(failure);
    if (_isRecoverableFailure(failure, details)) {
      emit(
        state.copyWith(
          status: PronunciationPracticeStatus.recoverableError,
          recordedAudio: session.recordedAudio,
          submissionSession: session.withFailureDisposition(
            SubmissionFailureDisposition.requestInProgress,
          ),
          failure: failure,
          failureDetails: details,
          uploadCanBeCancelled: false,
        ),
      );
      return;
    }
    _emitSubmissionFailure(failure, emit);
  }

  Future<void> _applyAttemptDetail(
    PronunciationAttemptDetail detail,
    PronunciationSubmissionSession session,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    switch (detail.status) {
      case PronunciationAttemptStatus.completed:
        final result = _assessmentResultFromDetail(detail);
        if (result == null) {
          _emitSubmissionFailure(
            const AppFailure(
              code: AppErrorCode.parsing,
              message: 'Completed assessment data is incomplete.',
            ),
            emit,
          );
          return;
        }
        await _completeAssessment(result, emit);
      case PronunciationAttemptStatus.processing:
        emit(
          state.copyWithCleared(
            status: PronunciationPracticeStatus.requestInProgress,
            recordedAudio: session.recordedAudio,
            submissionSession: session.withFailureDisposition(
              SubmissionFailureDisposition.requestInProgress,
            ),
            uploadCanBeCancelled: false,
            clearFailure: true,
            clearFailureDetails: true,
          ),
        );
      case PronunciationAttemptStatus.failed:
        final details = PronunciationFailureDetails(
          code: detail.failureCode ?? 'ASSESSMENT_FAILED',
          message: detail.failureMessage ?? 'Pronunciation assessment failed.',
          retryable: detail.failureRetryable,
          attemptId: detail.attemptId,
        );
        _emitSubmissionFailure(
          AppFailure(
            code: AppErrorCode.server,
            message: details.message,
            cause: details,
          ),
          emit,
        );
      case PronunciationAttemptStatus.unknown:
        emit(
          state.copyWithCleared(
            status: PronunciationPracticeStatus.requestInProgress,
            recordedAudio: session.recordedAudio,
            submissionSession: session.withFailureDisposition(
              SubmissionFailureDisposition.requestInProgress,
            ),
            failure: const AppFailure(
              code: AppErrorCode.unknown,
              message: 'Assessment status is not available yet.',
            ),
            uploadCanBeCancelled: false,
          ),
        );
    }
  }

  AssessmentResult? _assessmentResultFromDetail(
    PronunciationAttemptDetail detail,
  ) {
    final score = detail.score;
    final classification = detail.classification;
    final confidence = detail.confidence;
    final probabilities = detail.probabilities;
    final model = detail.model;
    if (model == null) {
      return null;
    }
    return AssessmentResult(
      attemptId: detail.attemptId,
      targetText: detail.targetText,
      score: score,
      classification: classification,
      confidence: confidence,
      probabilities: probabilities,
      model: model,
      createdAt: detail.createdAt,
      detailedFeedback: detail.detailedFeedback,
      contentMatch: detail.contentMatch,
      audioQuality: detail.audioQuality,
      rawPronunciationScore: detail.rawPronunciationScore,
      rawPronunciationClassification: detail.rawPronunciationClassification,
      rawPronunciationConfidence: detail.rawPronunciationConfidence,
      rawPronunciationProbabilities: detail.rawPronunciationProbabilities,
      finalScore: detail.finalScore,
      finalClassification: detail.finalClassification,
      scoreValid: detail.scoreValid,
      scoreStatus: detail.scoreStatus,
    );
  }

  void _onStartNewAssessmentAfterFailure(
    Emitter<PronunciationPracticeState> emit,
  ) {
    final session = state.submissionSession;
    if (state.status != PronunciationPracticeStatus.terminalError ||
        session == null ||
        state.practiceTarget == null) {
      return;
    }
    final newSession = PronunciationSubmissionSession(
      recordedAudio: session.recordedAudio,
      idempotencyKey: _idempotencyKeyFactory(),
    );
    _beginUpload(newSession, emit);
  }

  void _beginUpload(
    PronunciationSubmissionSession session,
    Emitter<PronunciationPracticeState> emit,
  ) {
    final target = state.practiceTarget;
    if (target == null) {
      return;
    }
    unawaited(_cancelAttemptAnalysis());
    final cancelToken = CancelToken();
    final operationVersion = ++_operationVersion;
    _activeUploadCancelToken = cancelToken;
    emit(
      state.copyWithCleared(
        status: PronunciationPracticeStatus.uploading,
        recordedAudio: session.recordedAudio,
        submissionSession: session,
        uploadProgress: 0,
        uploadCanBeCancelled: true,
        operationVersion: operationVersion,
        clearAssessmentResult: true,
        clearFailure: true,
        clearFailureDetails: true,
      ),
    );
    unawaited(
      _performUpload(
        session: session,
        cancelToken: cancelToken,
        operationVersion: operationVersion,
      ),
    );
  }

  void _watchAttemptAnalysis(AssessmentResult assessmentResult) {
    unawaited(_cancelAttemptAnalysis());
    late final StreamSubscription<Result<AssessmentResult>> subscription;
    subscription = _attemptAnalysisCoordinator
        .watch(assessmentResult)
        .listen(
          (result) {
            final update = result.dataOrNull;
            if (update != null && !isClosed) {
              add(AnalysisUpdated(update));
              return;
            }
            final failure = result.failureOrNull;
            if (failure != null && !isClosed) {
              add(
                AnalysisFailed(
                  attemptId: assessmentResult.attemptId,
                  failure: failure,
                ),
              );
            }
          },
          onDone: () {
            if (identical(_attemptAnalysisSubscription, subscription)) {
              _attemptAnalysisSubscription = null;
            }
          },
        );
    _attemptAnalysisSubscription = subscription;
  }

  void _onAnalysisUpdated(
    AssessmentResult update,
    Emitter<PronunciationPracticeState> emit,
  ) {
    final current = state.assessmentResult;
    if (current == null || current.attemptId != update.attemptId) {
      return;
    }
    if (_hasRealPhonemeEvidence(current) && !_hasRealPhonemeEvidence(update)) {
      return;
    }
    emit(state.copyWith(assessmentResult: update));
  }

  void _onAnalysisFailed(
    String attemptId,
    AppFailure failure,
    Emitter<PronunciationPracticeState> emit,
  ) {
    if (state.assessmentResult?.attemptId != attemptId) {
      return;
    }
    emit(
      state.copyWith(
        failure: failure,
        failureDetails: _failureDetails(failure),
      ),
    );
  }

  bool _needsAttemptAnalysis(AssessmentResult assessmentResult) {
    if (assessmentResult.audioQuality?.status == AudioQualityStatus.silence ||
        assessmentResult.scoreStatus ==
            PronunciationScoreStatus.rejectedContentMismatch ||
        assessmentResult.contentMatch?.status ==
            ContentMatchStatus.mismatched ||
        assessmentResult.detailedFeedback?.phonemeAssessment?.reason
                ?.trim()
                .toUpperCase() ==
            'CONTENT_MISMATCH') {
      return false;
    }
    return !_hasRealPhonemeEvidence(assessmentResult);
  }

  bool _hasRealPhonemeEvidence(AssessmentResult assessmentResult) {
    final detailedFeedback = assessmentResult.detailedFeedback;
    return detailedFeedback?.phonemeAssessment?.available == true &&
        detailedFeedback!.words.any((word) => word.phonemes.isNotEmpty);
  }

  Future<void> _performUpload({
    required PronunciationSubmissionSession session,
    required CancelToken cancelToken,
    required int operationVersion,
  }) async {
    Result<AssessmentResult> result;
    try {
      final target = state.practiceTarget;
      if (target == null) {
        return;
      }
      final clientId = await _clientIdStore.readOrCreateClientId();
      if (operationVersion != _operationVersion || isClosed) {
        return;
      }
      void onProgress(double progress) {
        if (operationVersion == _operationVersion && !isClosed) {
          add(UpdateUploadProgress(operationVersion, progress));
        }
      }

      if (target.isDialogueTurn) {
        result = await _assessmentRepository.assessDialogueTurn(
          DialogueTurnAssessmentSubmissionCommand(
            dialogueId: target.dialogueId!,
            turnId: target.turnId!,
            audio: session.recordedAudio,
            idempotencyKey: session.idempotencyKey,
            clientId: clientId,
            requestId: _requestIdFactory(),
            cancelToken: cancelToken,
            onProgress: onProgress,
          ),
        );
      } else {
        result = await _assessmentRepository.assessPronunciation(
          AssessmentSubmissionCommand(
            targetText: target.targetText,
            exerciseId: target.id,
            audio: session.recordedAudio,
            idempotencyKey: session.idempotencyKey,
            clientId: clientId,
            requestId: _requestIdFactory(),
            cancelToken: cancelToken,
            onProgress: onProgress,
          ),
        );
      }
    } catch (error) {
      result = Result<AssessmentResult>.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Unable to submit pronunciation assessment.',
          cause: error,
        ),
      );
    }
    if (operationVersion != _operationVersion || isClosed) {
      return;
    }
    add(CompleteUpload(operationVersion, result));
  }

  Future<void> _onCompleteUpload(
    int operationVersion,
    Result<AssessmentResult> result,
    Emitter<PronunciationPracticeState> emit,
  ) async {
    if (operationVersion != _operationVersion || isClosed) {
      return;
    }
    _activeUploadCancelToken = null;
    final assessmentResult = result.dataOrNull;
    if (assessmentResult != null) {
      await _completeAssessment(
        assessmentResult,
        emit,
        operationVersion: operationVersion,
      );
      return;
    }

    final failure = result.failureOrNull!;
    _emitSubmissionFailure(failure, emit);
  }

  Future<void> _completeAssessment(
    AssessmentResult assessmentResult,
    Emitter<PronunciationPracticeState> emit, {
    int? operationVersion,
  }) async {
    final recordedAudio = state.submissionSession?.recordedAudio;
    if (recordedAudio != null) {
      await _recordingRepository.deleteRecording(recordedAudio.filePath);
    }
    if (isClosed ||
        (operationVersion != null && operationVersion != _operationVersion)) {
      return;
    }
    emit(
      state.copyWithCleared(
        status: PronunciationPracticeStatus.assessmentSuccess,
        assessmentResult: assessmentResult,
        uploadProgress: 1,
        uploadCanBeCancelled: false,
        clearRecordedAudio: true,
        clearFailure: true,
        clearSubmissionSession: true,
        clearFailureDetails: true,
      ),
    );
    if (operationVersion != null &&
        state.practiceTarget?.isDialogueTurn != true &&
        _needsAttemptAnalysis(assessmentResult)) {
      _watchAttemptAnalysis(assessmentResult);
    }
  }

  void _emitSubmissionFailure(
    AppFailure failure,
    Emitter<PronunciationPracticeState> emit,
  ) {
    final details = _failureDetails(failure);
    final currentSession = state.submissionSession;
    if (currentSession == null) {
      return;
    }
    final isRecoverable = _isRecoverableFailure(failure, details);
    final disposition = details?.isRequestInProgress ?? false
        ? SubmissionFailureDisposition.requestInProgress
        : isRecoverable
        ? SubmissionFailureDisposition.ambiguousRetrySameKey
        : SubmissionFailureDisposition.terminalRetryNewKey;
    var session = currentSession.withFailureDisposition(disposition);
    final attemptId = details?.attemptId;
    if (attemptId != null) {
      session = session.withAttemptId(attemptId);
    }
    final status = details?.isModelNotReady ?? false
        ? PronunciationPracticeStatus.modelNotReady
        : details?.isRequestInProgress ?? false
        ? PronunciationPracticeStatus.requestInProgress
        : isRecoverable
        ? PronunciationPracticeStatus.recoverableError
        : PronunciationPracticeStatus.terminalError;
    emit(
      state.copyWith(
        status: status,
        recordedAudio: session.recordedAudio,
        submissionSession: session,
        failure: failure,
        failureDetails: details,
        uploadCanBeCancelled: false,
      ),
    );
  }

  PronunciationFailureDetails? _failureDetails(AppFailure failure) {
    return failure.cause is PronunciationFailureDetails
        ? failure.cause! as PronunciationFailureDetails
        : null;
  }

  bool _isRecoverableFailure(
    AppFailure failure,
    PronunciationFailureDetails? details,
  ) {
    if (details != null) {
      return details.preservesRecording || details.retryable == true;
    }
    return switch (failure.code) {
      AppErrorCode.networkUnavailable ||
      AppErrorCode.server ||
      AppErrorCode.timeout ||
      AppErrorCode.unknown => true,
      _ => false,
    };
  }

  PronunciationPracticeStatus get _restingStatus => state.recordedAudio == null
      ? PronunciationPracticeStatus.ready
      : PronunciationPracticeStatus.recorded;

  Future<void> _cancelRecordingSubscriptions() async {
    await _recordingDurationSubscription?.cancel();
    await _amplitudeSubscription?.cancel();
    _recordingDurationSubscription = null;
    _amplitudeSubscription = null;
  }

  void _cancelActiveUpload() {
    if (_activeUploadCancelToken == null) {
      return;
    }
    _activeUploadCancelToken?.cancel('Upload superseded');
    _activeUploadCancelToken = null;
    _operationVersion++;
  }

  Future<void> _cancelAttemptAnalysis() async {
    final subscription = _attemptAnalysisSubscription;
    _attemptAnalysisSubscription = null;
    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    if (_recordingStartCompletion != null) {
      _recordingStartCancelRequested = true;
      await _runCleanup(_recordingRepository.cancelRecording);
    }
    _cancelActiveUpload();
    await _cancelAttemptAnalysis();
    await _cancelRecordingSubscriptions();
    await _playbackStateSubscription?.cancel();
    _playbackStateSubscription = null;
    await _runCleanup(_playbackRepository.stop);
    await _recordingStartCompletion?.future;
    if (state.status == PronunciationPracticeStatus.recording) {
      await _runCleanup(_recordingRepository.cancelRecording);
    }
    final recordedAudio =
        state.recordedAudio ?? state.submissionSession?.recordedAudio;
    if (recordedAudio != null) {
      await _runCleanup(
        () => _recordingRepository.deleteRecording(recordedAudio.filePath),
      );
    }
    await super.close();
  }

  Future<void> _runCleanup(Future<Result<void>> Function() cleanup) async {
    try {
      await cleanup();
    } catch (_) {
      // Shutdown cleanup is best effort; remaining resources must still close.
    }
  }

  bool get _isClosingOrClosed => _isClosing || isClosed;
}

String _defaultIdempotencyKey() {
  return 'idem-${DateTime.now().microsecondsSinceEpoch}';
}

String _defaultRequestId() {
  return 'req-${DateTime.now().microsecondsSinceEpoch}';
}
