import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_state.dart';

final class IpaPracticeBloc extends Bloc<IpaPracticeEvent, IpaPracticeState> {
  IpaPracticeBloc({
    required PronunciationLearningRepository repository,
    required AudioRecordingRepository recordingRepository,
    required AudioPlaybackRepository playbackRepository,
    required PermissionRepository permissionRepository,
  }) : _repository = repository,
       _recordingRepository = recordingRepository,
       _playbackRepository = playbackRepository,
       _permissionRepository = permissionRepository,
       super(const IpaPracticeState.initial()) {
    on<IpaPracticeSequencedEvent>(_onSequencedEvent, transformer: sequential());
    on<IpaPracticeSubmitPressed>(_onSubmitPressed, transformer: droppable());
    _playbackStateSubscription = _playbackRepository.playbackState.listen((
      playbackState,
    ) {
      if (_isClosingOrClosed) {
        return;
      }
      if (playbackState == PlaybackState.playing) {
        _started?.complete(const Result.success(null));
        _started = null;
      }
      if ((playbackState == PlaybackState.completed ||
              playbackState == PlaybackState.error ||
              playbackState == PlaybackState.paused) &&
          (state.status == IpaPracticeStatus.playingRecording ||
              (state.status == IpaPracticeStatus.result &&
                  state.isPlayingResultRecording))) {
        add(const IpaPracticeRecordingPlaybackCompleted());
      }
    });
  }

  final PronunciationLearningRepository _repository;
  final AudioRecordingRepository _recordingRepository;
  final AudioPlaybackRepository _playbackRepository;
  final PermissionRepository _permissionRepository;

  StreamSubscription<Duration>? _recordingDurationSubscription;
  StreamSubscription<double>? _amplitudeSubscription;
  StreamSubscription<PlaybackState>? _playbackStateSubscription;
  Future<void> _audioActionQueue = Future<void>.value();
  bool _isClosing = false;
  Completer<Result<void>>? _started;

  Future<Result<void>> _playRecording(String path) async {
    final started = _started = Completer<Result<void>>();
    try {
      return await Future.any([
        started.future,
        _playbackRepository.playFromFile(path),
      ]);
    } finally {
      if (identical(_started, started)) _started = null;
    }
  }

  Future<void> _onSequencedEvent(
    IpaPracticeSequencedEvent event,
    Emitter<IpaPracticeState> emit,
  ) async {
    switch (event) {
      case IpaPracticeStarted():
        await _runSerializedAudioAction(() => _onStarted(event, emit));
      case IpaPracticeRecordPressed():
        await _runSerializedAudioAction(() => _onRecordPressed(emit));
      case IpaPracticeStopRecordingPressed():
        await _runSerializedAudioAction(() => _onStopRecordingPressed(emit));
      case IpaPracticeCancelRecordingPressed():
        await _runSerializedAudioAction(() => _onCancelRecordingPressed(emit));
      case IpaPracticePlayRecordingPressed():
        await _runSerializedAudioAction(() => _onPlayRecordingPressed(emit));
      case IpaPracticeRecordAgainPressed():
        await _runSerializedAudioAction(() => _onRecordAgainPressed(emit));
      case IpaPracticeTryAgainPressed():
        await _runSerializedAudioAction(() => _onTryAgainPressed(emit));
      case IpaPracticeDonePressed():
        _onDonePressed();
      case IpaPracticeRecordingDurationChanged():
        _onRecordingDurationChanged(event, emit);
      case IpaPracticeAmplitudeChanged():
        _onAmplitudeChanged(event, emit);
      case IpaPracticeRecordingPlaybackCompleted():
        await _runSerializedAudioAction(() async {
          _onRecordingPlaybackCompleted(emit);
        });
    }
  }

  Future<void> _onStarted(
    IpaPracticeStarted event,
    Emitter<IpaPracticeState> emit,
  ) async {
    await _resetLocalAudio();

    if (event.phonemeId <= 0 || event.exampleWordId <= 0) {
      emit(
        IpaPracticeState(
          status: IpaPracticeStatus.failure,
          phonemeId: event.phonemeId,
          exampleWordId: event.exampleWordId,
          failure: const AppFailure(
            code: AppErrorCode.validation,
            message: 'ipa_practice_invalid_route',
          ),
          failureReason: IpaPracticeFailureReason.invalidRoute,
        ),
      );
      return;
    }

    emit(
      IpaPracticeState(
        status: IpaPracticeStatus.loadingTarget,
        phonemeId: event.phonemeId,
        exampleWordId: event.exampleWordId,
      ),
    );

    final detailResult = await _repository.getPhonemeDetail(event.phonemeId);
    if (_isClosingOrClosed) {
      return;
    }
    final detail = detailResult.dataOrNull;
    if (detail == null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          failure: detailResult.failureOrNull,
          failureReason: IpaPracticeFailureReason.targetUnavailable,
        ),
      );
      return;
    }

    final target = _targetFromDetail(
      detail: detail,
      phonemeId: event.phonemeId,
      exampleWordId: event.exampleWordId,
    );
    if (target == null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          failure: const AppFailure(
            code: AppErrorCode.validation,
            message: 'ipa_practice_target_mismatch',
          ),
          failureReason: IpaPracticeFailureReason.targetMismatch,
        ),
      );
      return;
    }

    final permissionResult = await _permissionRepository
        .checkMicrophonePermission();
    if (_isClosingOrClosed) {
      return;
    }
    final permissionFailure = permissionResult.failureOrNull;
    if (permissionFailure != null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          phoneme: detail.phoneme,
          target: target,
          failure: permissionFailure,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: _statusForPermission(
          permissionResult.dataOrNull ??
              MicrophonePermissionStatus.notRequested,
        ),
        phoneme: detail.phoneme,
        target: target,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  Future<void> _onRecordPressed(Emitter<IpaPracticeState> emit) async {
    if (state.status != IpaPracticeStatus.ready &&
        state.status != IpaPracticeStatus.recorded &&
        state.status != IpaPracticeStatus.permissionNeeded &&
        state.status != IpaPracticeStatus.permissionDenied) {
      return;
    }
    await _startRecording(emit, deletePreviousRecording: false);
  }

  Future<void> _onStopRecordingPressed(Emitter<IpaPracticeState> emit) async {
    if (state.status != IpaPracticeStatus.recording) {
      return;
    }

    await _cancelRecordingSubscriptions();
    final result = await _recordingRepository.stopRecording();
    if (_isClosingOrClosed) {
      return;
    }
    final recordedAudio = result.dataOrNull;
    if (recordedAudio == null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          failure: result.failureOrNull,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: IpaPracticeStatus.recorded,
        recordedAudio: recordedAudio,
        recordingDuration: recordedAudio.duration,
        clearAmplitude: true,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  Future<void> _onCancelRecordingPressed(Emitter<IpaPracticeState> emit) async {
    if (state.status != IpaPracticeStatus.recording) {
      return;
    }

    await _cancelRecordingSubscriptions();
    final result = await _recordingRepository.cancelRecording();
    if (_isClosingOrClosed) {
      return;
    }
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: IpaPracticeStatus.failure, failure: failure));
      return;
    }
    emit(
      state.copyWith(
        status: IpaPracticeStatus.ready,
        clearRecordedAudio: true,
        clearRecordingDuration: true,
        clearAmplitude: true,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  Future<void> _onPlayRecordingPressed(Emitter<IpaPracticeState> emit) async {
    final recordedAudio = state.recordedAudio;
    if (recordedAudio == null) {
      return;
    }
    if (state.status == IpaPracticeStatus.result) {
      if (state.isPlayingResultRecording) {
        await _playbackRepository.stop();
        if (!_isClosingOrClosed) {
          emit(state.copyWith(isPlayingResultRecording: false));
        }
        return;
      }
      await _playbackRepository.stop();
      final result = await _playRecording(recordedAudio.filePath);
      if (_isClosingOrClosed) {
        return;
      }
      final failure = result.failureOrNull;
      if (failure != null) {
        emit(state.copyWith(isPlayingResultRecording: false, failure: failure));
        return;
      }
      emit(
        state.copyWith(
          isPlayingResultRecording: true,
          clearFailure: true,
          clearFailureReason: true,
        ),
      );
      return;
    }
    if (state.status != IpaPracticeStatus.recorded &&
        state.status != IpaPracticeStatus.playingRecording) {
      return;
    }
    if (state.status == IpaPracticeStatus.playingRecording) {
      await _playbackRepository.stop();
      if (!_isClosingOrClosed) {
        emit(state.copyWith(status: IpaPracticeStatus.recorded));
      }
      return;
    }

    await _playbackRepository.stop();
    final result = await _playRecording(recordedAudio.filePath);
    if (_isClosingOrClosed) {
      return;
    }
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: IpaPracticeStatus.failure, failure: failure));
      return;
    }
    emit(
      state.copyWith(
        status: IpaPracticeStatus.playingRecording,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  Future<void> _onRecordAgainPressed(Emitter<IpaPracticeState> emit) async {
    if (state.status != IpaPracticeStatus.recorded &&
        state.status != IpaPracticeStatus.playingRecording) {
      return;
    }
    await _startRecording(emit, deletePreviousRecording: true);
  }

  Future<void> _onSubmitPressed(
    IpaPracticeSubmitPressed event,
    Emitter<IpaPracticeState> emit,
  ) async {
    await _runSerializedAudioAction(() => _submitRecordedPractice(emit));
  }

  Future<void> _runSerializedAudioAction(Future<void> Function() action) async {
    final queuedAction = _audioActionQueue.then((_) => action());
    _audioActionQueue = queuedAction.catchError((Object _) {});
    await queuedAction;
  }

  Future<void> _submitRecordedPractice(Emitter<IpaPracticeState> emit) async {
    final recordedAudio = state.recordedAudio;
    if (state.status != IpaPracticeStatus.recorded || recordedAudio == null) {
      return;
    }
    final phonemeId = state.phonemeId;
    final exampleWordId = state.exampleWordId;

    emit(
      state.copyWith(
        status: IpaPracticeStatus.submitting,
        clearResult: true,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );

    final result = await _repository.submitPractice(
      exampleWordId: exampleWordId,
      audio: recordedAudio,
    );
    if (_isClosingOrClosed) {
      return;
    }

    final failure = result.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.recorded,
          recordedAudio: recordedAudio,
          failure: failure,
        ),
      );
      return;
    }

    final practiceResult = result.dataOrNull;
    if (practiceResult == null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.recorded,
          recordedAudio: recordedAudio,
          failure: const AppFailure(
            code: AppErrorCode.unknown,
            message: 'ipa_practice_upload_failed',
          ),
        ),
      );
      return;
    }

    _repository.invalidateAfterPracticeSuccess(phonemeId: phonemeId);
    emit(
      state.copyWith(
        status: IpaPracticeStatus.result,
        recordedAudio: recordedAudio,
        result: practiceResult,
        isPlayingResultRecording: false,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  Future<void> _onTryAgainPressed(Emitter<IpaPracticeState> emit) async {
    if (state.status != IpaPracticeStatus.result) {
      return;
    }
    if (state.isPlayingResultRecording) {
      await _playbackRepository.stop();
      if (_isClosingOrClosed) {
        return;
      }
    }
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _recordingRepository.deleteRecording(recordedAudio.filePath);
      if (_isClosingOrClosed) {
        return;
      }
    }
    emit(
      state.copyWith(
        status: IpaPracticeStatus.ready,
        isPlayingResultRecording: false,
        clearRecordedAudio: true,
        clearRecordingDuration: true,
        clearAmplitude: true,
        clearResult: true,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  void _onDonePressed() {}

  Future<void> _startRecording(
    Emitter<IpaPracticeState> emit, {
    required bool deletePreviousRecording,
  }) async {
    final target = state.target;
    if (target == null) {
      return;
    }

    final permissionStatus = await _resolvePermissionForRecording(emit);
    if (_isClosingOrClosed ||
        permissionStatus != MicrophonePermissionStatus.granted) {
      return;
    }

    await _playbackRepository.stop();
    if (_isClosingOrClosed) {
      return;
    }

    final previousRecording = state.recordedAudio;
    if ((deletePreviousRecording || previousRecording != null) &&
        previousRecording != null) {
      await _recordingRepository.deleteRecording(previousRecording.filePath);
      if (_isClosingOrClosed) {
        return;
      }
    }

    await _cancelRecordingSubscriptions();
    final startResult = await _recordingRepository.startRecording();
    if (_isClosingOrClosed) {
      if (startResult.isSuccess) {
        await _runCleanup(_recordingRepository.cancelRecording);
      }
      return;
    }
    final failure = startResult.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          failure: failure,
          clearRecordedAudio: previousRecording != null,
          clearRecordingDuration: true,
          clearAmplitude: true,
        ),
      );
      return;
    }

    _recordingDurationSubscription = _recordingRepository.recordingDuration
        .listen((duration) {
          if (!_isClosingOrClosed &&
              state.status == IpaPracticeStatus.recording) {
            add(IpaPracticeRecordingDurationChanged(duration));
          }
        });
    _amplitudeSubscription = _recordingRepository.amplitude.listen((amplitude) {
      if (!_isClosingOrClosed && state.status == IpaPracticeStatus.recording) {
        add(IpaPracticeAmplitudeChanged(amplitude));
      }
    });

    emit(
      state.copyWith(
        status: IpaPracticeStatus.recording,
        recordingDuration: Duration.zero,
        amplitude: 0,
        clearRecordedAudio: true,
        clearResult: true,
        clearFailure: true,
        clearFailureReason: true,
      ),
    );
  }

  void _onRecordingDurationChanged(
    IpaPracticeRecordingDurationChanged event,
    Emitter<IpaPracticeState> emit,
  ) {
    if (state.status != IpaPracticeStatus.recording) {
      return;
    }
    emit(state.copyWith(recordingDuration: event.duration));
  }

  void _onAmplitudeChanged(
    IpaPracticeAmplitudeChanged event,
    Emitter<IpaPracticeState> emit,
  ) {
    if (state.status != IpaPracticeStatus.recording) {
      return;
    }
    emit(state.copyWith(amplitude: event.amplitude));
  }

  void _onRecordingPlaybackCompleted(Emitter<IpaPracticeState> emit) {
    if (state.status == IpaPracticeStatus.playingRecording) {
      emit(state.copyWith(status: IpaPracticeStatus.recorded));
      return;
    }
    if (state.status == IpaPracticeStatus.result &&
        state.isPlayingResultRecording) {
      emit(state.copyWith(isPlayingResultRecording: false));
    }
  }

  Future<MicrophonePermissionStatus?> _resolvePermissionForRecording(
    Emitter<IpaPracticeState> emit,
  ) async {
    final checkResult = await _permissionRepository.checkMicrophonePermission();
    if (_isClosingOrClosed) {
      return null;
    }
    final checkFailure = checkResult.failureOrNull;
    if (checkFailure != null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          failure: checkFailure,
        ),
      );
      return null;
    }

    final checkedStatus =
        checkResult.dataOrNull ?? MicrophonePermissionStatus.notRequested;
    if (checkedStatus == MicrophonePermissionStatus.granted ||
        checkedStatus == MicrophonePermissionStatus.permanentlyDenied) {
      if (checkedStatus != MicrophonePermissionStatus.granted) {
        emit(state.copyWith(status: _statusForPermission(checkedStatus)));
      }
      return checkedStatus;
    }

    final requestResult = await _permissionRepository
        .requestMicrophonePermission();
    if (_isClosingOrClosed) {
      return null;
    }
    final requestFailure = requestResult.failureOrNull;
    if (requestFailure != null) {
      emit(
        state.copyWith(
          status: IpaPracticeStatus.failure,
          failure: requestFailure,
        ),
      );
      return null;
    }

    final requestedStatus =
        requestResult.dataOrNull ?? MicrophonePermissionStatus.denied;
    if (requestedStatus != MicrophonePermissionStatus.granted) {
      emit(state.copyWith(status: _statusForPermission(requestedStatus)));
    }
    return requestedStatus;
  }

  Future<Result<void>> openAppSettings() {
    return _permissionRepository.openAppSettings();
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    await _cancelRecordingSubscriptions();
    await _playbackStateSubscription?.cancel();
    _playbackStateSubscription = null;
    await _runCleanup(_playbackRepository.stop);
    if (state.status == IpaPracticeStatus.recording) {
      await _runCleanup(_recordingRepository.cancelRecording);
    }
    if (state.status == IpaPracticeStatus.submitting) {
      await _waitForAudioActionQueue();
    }
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _runCleanup(
        () => _recordingRepository.deleteRecording(recordedAudio.filePath),
      );
    }
    return super.close();
  }

  Future<void> _resetLocalAudio() async {
    await _cancelRecordingSubscriptions();
    await _runCleanup(_playbackRepository.stop);
    if (state.status == IpaPracticeStatus.recording) {
      await _runCleanup(_recordingRepository.cancelRecording);
    }
    final recordedAudio = state.recordedAudio;
    if (recordedAudio != null) {
      await _runCleanup(
        () => _recordingRepository.deleteRecording(recordedAudio.filePath),
      );
    }
  }

  Future<void> _cancelRecordingSubscriptions() async {
    await _recordingDurationSubscription?.cancel();
    await _amplitudeSubscription?.cancel();
    _recordingDurationSubscription = null;
    _amplitudeSubscription = null;
  }

  Future<void> _runCleanup(Future<Result<void>> Function() cleanup) async {
    try {
      await cleanup();
    } catch (_) {
      // Best-effort lifecycle cleanup should not block Bloc disposal.
    }
  }

  Future<void> _waitForAudioActionQueue() async {
    try {
      await _audioActionQueue;
    } catch (_) {
      // Serialized audio actions already report through state where possible.
    }
  }

  IpaPracticeTarget? _targetFromDetail({
    required IpaPhonemeDetail detail,
    required int phonemeId,
    required int exampleWordId,
  }) {
    if (detail.phoneme.id != phonemeId) {
      return null;
    }
    for (final example in detail.examples) {
      if (example.id == exampleWordId) {
        return IpaPracticeTarget(
          phonemeId: detail.phoneme.id,
          exampleWord: example,
        );
      }
    }
    return null;
  }

  IpaPracticeStatus _statusForPermission(
    MicrophonePermissionStatus permissionStatus,
  ) {
    return switch (permissionStatus) {
      MicrophonePermissionStatus.granted => IpaPracticeStatus.ready,
      MicrophonePermissionStatus.notRequested =>
        IpaPracticeStatus.permissionNeeded,
      MicrophonePermissionStatus.denied => IpaPracticeStatus.permissionDenied,
      MicrophonePermissionStatus.permanentlyDenied =>
        IpaPracticeStatus.permissionPermanentlyDenied,
    };
  }

  bool get _isClosingOrClosed => _isClosing || isClosed;
}
