import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_failure_extensions.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

@LazySingleton(as: AudioRecordingRepository)
final class AudioRecordingRepositoryImpl implements AudioRecordingRepository {
  AudioRecordingRepositoryImpl(this._recorder);

  final AudioRecorder _recorder;
  final StreamController<Duration> _durationController =
      StreamController<Duration>.broadcast();
  final StreamController<double> _amplitudeController =
      StreamController<double>.broadcast();
  Timer? _durationTimer;
  DateTime? _recordingStartTime;
  StreamSubscription<Amplitude>? _amplitudeSubscription;
  bool _isRecording = false;
  bool _isStartReserved = false;
  int _startGeneration = 0;

  @override
  Future<Result<void>> startRecording() async {
    if (_isRecording || _isStartReserved) {
      return Result.failure(
        AppFailureExtensions.recordingFailed(
          'Recording is already in progress',
        ),
      );
    }

    _isStartReserved = true;
    final startGeneration = _startGeneration;

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!_isStartCurrent(startGeneration)) {
        return _cancelledStartFailure();
      }

      if (!hasPermission) {
        _resetRecordingState();
        return Result.failure(AppFailureExtensions.permissionDenied());
      }

      final directory = await getTemporaryDirectory();
      if (!_isStartCurrent(startGeneration)) {
        return _cancelledStartFailure();
      }

      final filePath =
          '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
          bitRate: 256000,
        ),
        path: filePath,
      );

      if (!_isStartCurrent(startGeneration)) {
        await _recorder.cancel();
        _resetRecordingState();
        return _cancelledStartFailure();
      }

      _isRecording = true;
      _recordingStartTime = DateTime.now();
      _startDurationTimer();
      _startAmplitudeMonitoring();

      return const Result.success(null);
    } catch (error) {
      _resetRecordingState();
      return Result.failure(
        AppFailureExtensions.recordingFailed(error.toString()),
      );
    } finally {
      _isStartReserved = false;
    }
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    if (!_isRecording || _recordingStartTime == null) {
      return Result.failure(
        AppFailureExtensions.recordingFailed('No active recording'),
      );
    }

    try {
      final path = await _recorder.stop();
      final duration = DateTime.now().difference(_recordingStartTime!);
      _resetRecordingState();

      if (path == null) {
        return Result.failure(
          AppFailureExtensions.recordingFailed('No recording path'),
        );
      }

      final recordedFile = File(path);
      if (!await recordedFile.exists()) {
        return Result.failure(
          AppFailureExtensions.recordingFailed('Recorded file was not created'),
        );
      }
      if (await recordedFile.length() == 0) {
        await recordedFile.delete();
        return Result.failure(
          AppFailureExtensions.recordingFailed('Recorded file is empty'),
        );
      }

      return Result.success(
        RecordedAudio(
          filePath: path,
          duration: duration,
          format: AudioFormat.standard(),
        ),
      );
    } catch (error) {
      _resetRecordingState();
      return Result.failure(
        AppFailureExtensions.recordingFailed(error.toString()),
      );
    }
  }

  @override
  Future<Result<void>> cancelRecording() async {
    _startGeneration++;

    try {
      await _recorder.cancel();
      _resetRecordingState();
      return const Result.success(null);
    } catch (error) {
      _resetRecordingState();
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Stream<Duration> get recordingDuration => _durationController.stream;

  @override
  Stream<double> get amplitude => _amplitudeController.stream;

  void _startDurationTimer() {
    _durationTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_recordingStartTime != null) {
        _durationController.add(
          DateTime.now().difference(_recordingStartTime!),
        );
      }
    });
  }

  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
    _recordingStartTime = null;
  }

  void _startAmplitudeMonitoring() {
    _amplitudeSubscription = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 200))
        .listen((amp) {
          // Normalize amplitude to 0.0-1.0 range
          // Current amplitude is typically between -160 (silence) and 0 (loudest)
          final normalized = (amp.current + 160) / 160;
          final clamped = normalized.clamp(0.0, 1.0);
          _amplitudeController.add(clamped);
        });
  }

  void _stopAmplitudeMonitoring() {
    _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;
  }

  void _resetRecordingState() {
    _stopDurationTimer();
    _stopAmplitudeMonitoring();
    _isRecording = false;
  }

  bool _isStartCurrent(int startGeneration) =>
      startGeneration == _startGeneration;

  Result<void> _cancelledStartFailure() => Result.failure(
    AppFailureExtensions.recordingFailed('Recording start was cancelled'),
  );

  void dispose() {
    _durationController.close();
    _amplitudeController.close();
    _durationTimer?.cancel();
    _amplitudeSubscription?.cancel();
    _recorder.dispose();
  }
}
