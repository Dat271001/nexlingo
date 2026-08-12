import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

abstract interface class AudioRecordingRepository {
  Future<Result<void>> startRecording();
  Future<Result<RecordedAudio>> stopRecording();
  Future<Result<void>> cancelRecording();
  Future<Result<void>> deleteRecording(String filePath);

  Stream<Duration> get recordingDuration;
  Stream<double> get amplitude;
}
