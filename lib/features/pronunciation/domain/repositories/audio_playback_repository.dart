import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';

abstract interface class AudioPlaybackRepository {
  Future<Result<void>> playFromUrl(String url);
  Future<Result<void>> playFromFile(String filePath);
  Future<Result<void>> stop();
  Future<Result<void>> pause();

  Stream<PlaybackState> get playbackState;
  Stream<Duration> get position;
}

/// Optional preparation for clients that keep a conversation player alive.
abstract interface class PreparedAudioPlaybackRepository {
  Future<void> prepare();
}
