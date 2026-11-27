import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import '../../domain/entities/speaking_models.dart';
import 'speaking_audio_cubit.dart';
import 'speaking_cleanup.dart';
import 'speaking_performance.dart';

enum SpeakingRecordPhase {
  idle,
  preparing,
  recording,
  stopping,
  ready,
  failure,
}

final class SpeakingRecorderState {
  const SpeakingRecorderState({
    this.phase = SpeakingRecordPhase.idle,
    this.duration = Duration.zero,
    this.amplitudes = const [],
    this.recording,
    this.failure,
    this.permanentlyDenied = false,
  });
  final SpeakingRecordPhase phase;
  final Duration duration;
  final List<double> amplitudes;
  final RecordedAudio? recording;
  final AppFailure? failure;
  final bool permanentlyDenied;
}

final class SpeakingRecorderCubit extends Cubit<SpeakingRecorderState> {
  SpeakingRecorderCubit({
    required AudioRecordingRepository recorder,
    required PermissionRepository permissions,
    required SpeakingAudioCubit audio,
    this.operationTimeout = const Duration(seconds: 8),
    this.permissionTimeout = const Duration(minutes: 1),
  }) : _recorder = recorder,
       _permissions = permissions,
       _audio = audio,
       super(const SpeakingRecorderState()) {
    _duration = recorder.recordingDuration.listen((value) {
      if (_closing ||
          isClosed ||
          state.phase != SpeakingRecordPhase.recording) {
        return;
      }
      emit(
        SpeakingRecorderState(
          phase: state.phase,
          duration: value,
          amplitudes: state.amplitudes,
        ),
      );
      if (value >= const Duration(seconds: 60)) unawaited(stop());
    });
    _amplitude = recorder.amplitude.listen((value) {
      if (_closing ||
          isClosed ||
          state.phase != SpeakingRecordPhase.recording) {
        return;
      }
      if (!value.isFinite) return;
      final values = [...state.amplitudes, value.clamp(0.0, 1.0)];
      emit(
        SpeakingRecorderState(
          phase: state.phase,
          duration: state.duration,
          amplitudes: List.unmodifiable(
            values.skip(values.length > 24 ? values.length - 24 : 0),
          ),
        ),
      );
    });
  }
  final AudioRecordingRepository _recorder;
  final PermissionRepository _permissions;
  final SpeakingAudioCubit _audio;
  final Duration operationTimeout;
  final Duration permissionTimeout;
  late final StreamSubscription<Duration> _duration;
  late final StreamSubscription<double> _amplitude;
  int _generation = 0;
  bool _closing = false;
  Future<void>? _closeFuture;
  Future<Result<void>>? _startingRecorder;
  Future<Result<RecordedAudio>>? _stoppingRecorder;
  Future<void>? _cancellation;
  bool _current(int gen) => !_closing && !isClosed && gen == _generation;
  Future<void> start() async {
    if (_closing ||
        isClosed ||
        _cancellation != null ||
        {
          SpeakingRecordPhase.preparing,
          SpeakingRecordPhase.recording,
          SpeakingRecordPhase.stopping,
        }.contains(state.phase)) {
      return;
    }
    // A timed-out platform call still owns the microphone until it settles.
    if (_startingRecorder != null || _stoppingRecorder != null) {
      emit(
        const SpeakingRecorderState(
          phase: SpeakingRecordPhase.failure,
          failure: _recorderTimeout,
        ),
      );
      return;
    }
    final gen = ++_generation;
    final performance = SpeakingPerformance('microphone');
    emit(const SpeakingRecorderState(phase: SpeakingRecordPhase.preparing));
    try {
      final silenced = await _audio.quiet().timeout(operationTimeout);
      if (!_current(gen)) return;
      if (!silenced) {
        emit(
          const SpeakingRecorderState(
            phase: SpeakingRecordPhase.failure,
            failure: AppFailure(
              code: AppErrorCode.unknown,
              message: 'Playback could not stop before recording.',
            ),
          ),
        );
        return;
      }
      final permission = await _permissions
          .requestMicrophonePermission()
          .timeout(permissionTimeout);
      if (!_current(gen)) return;
      if (permission.isFailure ||
          permission.dataOrNull != MicrophonePermissionStatus.granted) {
        emit(
          SpeakingRecorderState(
            phase: SpeakingRecordPhase.failure,
            permanentlyDenied:
                permission.dataOrNull ==
                MicrophonePermissionStatus.permanentlyDenied,
            failure: permission.failureOrNull ?? _denied,
          ),
        );
        return;
      }
      final start = _recorder.startRecording();
      _startingRecorder = start;
      unawaited(
        start
            .then<void>((_) {}, onError: (Object _, StackTrace _) {})
            .whenComplete(() => _startingRecorder = null),
      );
      final result = await start.timeout(operationTimeout);
      if (!_current(gen)) return;
      performance.mark(result.isSuccess ? 'listening_ready' : 'start_failed');
      emit(
        SpeakingRecorderState(
          phase: result.isSuccess
              ? SpeakingRecordPhase.recording
              : SpeakingRecordPhase.failure,
          failure: result.failureOrNull,
        ),
      );
    } on Object catch (error) {
      _failOperation(gen, error);
    }
  }

  Future<void> stop() async {
    if (_closing || isClosed || state.phase != SpeakingRecordPhase.recording) {
      return;
    }
    final gen = _generation;
    final performance = SpeakingPerformance('recording_stop');
    emit(
      SpeakingRecorderState(
        phase: SpeakingRecordPhase.stopping,
        duration: state.duration,
      ),
    );
    try {
      final stopping = _recorder.stopRecording();
      _stoppingRecorder = stopping;
      unawaited(
        stopping
            .then<void>((result) {
              if (!_current(gen)) {
                final recording = result.dataOrNull;
                if (recording != null) _delete(recording.filePath);
              }
            }, onError: (Object _, StackTrace _) {})
            .whenComplete(() => _stoppingRecorder = null),
      );
      final result = await stopping.timeout(operationTimeout);
      performance.mark('native_finalized');
      if (!_current(gen)) {
        return;
      }
      final recording = result.dataOrNull;
      // Platform level meters are not reliable speech detectors. Validate the
      // finalized duration here; retained-file checks and backend STT follow.
      if (recording != null && recording.duration <= Duration.zero) {
        _delete(recording.filePath);
        if (_current(gen)) {
          emit(
            const SpeakingRecorderState(
              phase: SpeakingRecordPhase.failure,
              failure: AppFailure(
                code: AppErrorCode.validation,
                message: 'No speech detected.',
                cause: SpeakingError(symbolicCode: 'SPEAKING_AUDIO_NO_SPEECH'),
              ),
            ),
          );
        }
        return;
      }
      emit(
        SpeakingRecorderState(
          phase: result.isSuccess
              ? SpeakingRecordPhase.ready
              : SpeakingRecordPhase.failure,
          recording: recording,
          duration: recording?.duration ?? Duration.zero,
          failure: result.failureOrNull,
        ),
      );
    } on Object catch (error) {
      _failOperation(gen, error);
    }
  }

  void _delete(String path) => unawaited(
    speakingCleanup(
      () => _recorder.deleteRecording(path).timeout(operationTimeout),
    ),
  );

  void _failOperation(int gen, Object error) {
    if (!_current(gen)) return;
    unawaited(cancel());
    emit(
      SpeakingRecorderState(
        phase: SpeakingRecordPhase.failure,
        failure: error is TimeoutException
            ? _recorderTimeout
            : ExceptionMapper.toFailure(error),
      ),
    );
  }

  Future<void> discardReady() async {
    final recording = state.recording;
    if (recording != null) _delete(recording.filePath);
    if (!_closing && !isClosed) emit(const SpeakingRecorderState());
  }

  RecordedAudio? takeReady() {
    if (state.phase != SpeakingRecordPhase.ready) return null;
    final recording = state.recording;
    emit(const SpeakingRecorderState());
    return recording;
  }

  Future<void> cancel() =>
      (_cancellation ??= speakingCleanup(_cancel).whenComplete(() {
        _cancellation = null;
      })).timeout(operationTimeout, onTimeout: () {});

  Future<void> _cancel() async {
    ++_generation;
    final old = state;
    if (!_closing && !isClosed) emit(const SpeakingRecorderState());
    if (old.phase == SpeakingRecordPhase.preparing ||
        old.phase == SpeakingRecordPhase.recording ||
        old.phase == SpeakingRecordPhase.stopping) {
      // Cancel after a platform start completes, so a late start cannot reopen mic.
      try {
        await _startingRecorder;
      } finally {
        await _recorder.cancelRecording();
      }
    }
    if (old.recording != null) {
      _delete(old.recording!.filePath);
    }
  }

  Future<void> openSettings() => _permissions.openAppSettings();
  @override
  Future<void> close() {
    if (_closeFuture != null) return _closeFuture!;
    _closing = true;
    unawaited(speakingCleanup(() => _duration.cancel()));
    unawaited(speakingCleanup(() => _amplitude.cancel()));
    unawaited(speakingCleanup(cancel));
    return _closeFuture = super.close();
  }

  static const _denied = AppFailure(
    code: AppErrorCode.validation,
    message: 'Microphone permission required.',
    cause: SpeakingError(symbolicCode: 'SPEAKING_MIC_PERMISSION'),
  );
  static const _recorderTimeout = AppFailure(
    code: AppErrorCode.timeout,
    message: 'Microphone operation timed out.',
  );
}
