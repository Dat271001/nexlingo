import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'speaking_audio_cubit.dart';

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
      if (isClosed || state.phase != SpeakingRecordPhase.recording) return;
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
      if (isClosed || state.phase != SpeakingRecordPhase.recording) return;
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
  late final StreamSubscription<Duration> _duration;
  late final StreamSubscription<double> _amplitude;
  int _generation = 0;
  bool _closing = false;
  bool _current(int gen) => !_closing && !isClosed && gen == _generation;
  Future<void> start() async {
    if (_closing ||
        isClosed ||
        {
          SpeakingRecordPhase.preparing,
          SpeakingRecordPhase.recording,
          SpeakingRecordPhase.stopping,
        }.contains(state.phase)) {
      return;
    }
    final gen = ++_generation;
    emit(const SpeakingRecorderState(phase: SpeakingRecordPhase.preparing));
    await _audio.stop();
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
    final result = await _recorder.startRecording();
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

  Future<void> cancel() async {
    ++_generation;
    final old = state;
    if (!_closing && !isClosed) emit(const SpeakingRecorderState());
    if (old.phase == SpeakingRecordPhase.preparing ||
        old.phase == SpeakingRecordPhase.recording ||
        old.phase == SpeakingRecordPhase.stopping) {
      await _recorder.cancelRecording();
    }
    if (old.recording != null) {
      await _recorder.deleteRecording(old.recording!.filePath);
    }
  }

  Future<void> openSettings() => _permissions.openAppSettings();
  @override
  Future<void> close() async {
    _closing = true;
    await cancel();
    await _duration.cancel();
    await _amplitude.cancel();
    return super.close();
  }

  static const _denied = AppFailure(
    code: AppErrorCode.validation,
    message: 'Microphone permission required.',
  );
}
