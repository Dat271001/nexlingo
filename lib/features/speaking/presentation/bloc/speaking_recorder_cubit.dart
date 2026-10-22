import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import '../../domain/entities/speaking_models.dart';
import 'speaking_audio_cubit.dart';
import 'speaking_cleanup.dart';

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
      final values = [...state.amplitudes, value.clamp(0.0, 1.0)];
      if (value.isFinite) {
        _amplitudeSamples++;
        // Recorder normalizes dBFS as (dB + 160) / 160. -60dB is a
        // conservative silence floor, not a claim of recognized speech.
        if (value >= .625) _audibleSamples++;
      }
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
  late final StreamSubscription<Duration> _duration;
  late final StreamSubscription<double> _amplitude;
  int _generation = 0;
  bool _closing = false;
  Future<void>? _closeFuture;
  Future<Result<void>>? _startingRecorder;
  Future<void>? _cancellation;
  int _amplitudeSamples = 0, _audibleSamples = 0;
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
    final gen = ++_generation;
    _amplitudeSamples = 0;
    _audibleSamples = 0;
    emit(const SpeakingRecorderState(phase: SpeakingRecordPhase.preparing));
    await _audio.quiet();
    if (!_current(gen)) return;
    final permission = await _permissions.requestMicrophonePermission();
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
    final result = await start;
    _startingRecorder = null;
    if (!_current(gen)) return;
    emit(
      SpeakingRecorderState(
        phase: result.isSuccess
            ? SpeakingRecordPhase.recording
            : SpeakingRecordPhase.failure,
        failure: result.failureOrNull,
      ),
    );
  }

  Future<void> stop() async {
    if (_closing || isClosed || state.phase != SpeakingRecordPhase.recording) {
      return;
    }
    final gen = _generation;
    emit(
      SpeakingRecorderState(
        phase: SpeakingRecordPhase.stopping,
        duration: state.duration,
      ),
    );
    final result = await _recorder.stopRecording();
    if (!_current(gen)) {
      if (result.isSuccess) {
        await _recorder.deleteRecording(result.dataOrNull!.filePath);
      }
      return;
    }
    final recording = result.dataOrNull;
    if (recording != null &&
        (recording.duration < const Duration(milliseconds: 500) ||
            (_amplitudeSamples >= 2 && _audibleSamples < 2))) {
      await _recorder.deleteRecording(recording.filePath);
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
  }

  Future<void> discardReady() async {
    final recording = state.recording;
    if (recording != null) await _recorder.deleteRecording(recording.filePath);
    if (!_closing && !isClosed) emit(const SpeakingRecorderState());
  }

  RecordedAudio? takeReady() {
    if (state.phase != SpeakingRecordPhase.ready) return null;
    final recording = state.recording;
    emit(const SpeakingRecorderState());
    return recording;
  }

  Future<void> cancel() => _cancellation ??= _cancel().whenComplete(() {
    _cancellation = null;
  });

  Future<void> _cancel() async {
    ++_generation;
    final old = state;
    if (!_closing && !isClosed) emit(const SpeakingRecorderState());
    if (old.phase == SpeakingRecordPhase.preparing ||
        old.phase == SpeakingRecordPhase.recording ||
        old.phase == SpeakingRecordPhase.stopping) {
      // Cancel after a platform start completes, so a late start cannot reopen mic.
      await _startingRecorder;
      await _recorder.cancelRecording();
    }
    if (old.recording != null) {
      await _recorder.deleteRecording(old.recording!.filePath);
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
  );
}
