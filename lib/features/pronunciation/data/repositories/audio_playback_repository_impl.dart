import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart' as just_audio;
import 'package:nexlingo/core/error/app_failure_extensions.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';

@LazySingleton(as: AudioPlaybackRepository)
final class AudioPlaybackRepositoryImpl implements AudioPlaybackRepository {
  AudioPlaybackRepositoryImpl(this._player) {
    _player.playerStateStream.listen(_handlePlayerState);
  }

  final just_audio.AudioPlayer _player;
  final StreamController<PlaybackState> _stateController =
      StreamController<PlaybackState>.broadcast();

  @override
  Future<Result<void>> playFromUrl(String url) async {
    try {
      _stateController.add(PlaybackState.loading);
      await _player.setUrl(url);
      await _player.play();
      return const Result.success(null);
    } catch (error) {
      _stateController.add(PlaybackState.error);
      return Result.failure(
        AppFailureExtensions.playbackFailed(error.toString()),
      );
    }
  }

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    try {
      _stateController.add(PlaybackState.loading);
      await _player.setFilePath(filePath);
      await _player.play();
      return const Result.success(null);
    } catch (error) {
      _stateController.add(PlaybackState.error);
      return Result.failure(
        AppFailureExtensions.playbackFailed(error.toString()),
      );
    }
  }

  @override
  Future<Result<void>> stop() async {
    try {
      await _player.stop();
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> pause() async {
    try {
      await _player.pause();
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Stream<PlaybackState> get playbackState => _stateController.stream;

  @override
  Stream<Duration> get position => _player.positionStream;

  void _handlePlayerState(just_audio.PlayerState state) {
    switch (state.processingState) {
      case just_audio.ProcessingState.idle:
        _stateController.add(PlaybackState.idle);
      case just_audio.ProcessingState.loading:
      case just_audio.ProcessingState.buffering:
        _stateController.add(PlaybackState.loading);
      case just_audio.ProcessingState.ready:
        if (state.playing) {
          _stateController.add(PlaybackState.playing);
        } else {
          _stateController.add(PlaybackState.paused);
        }
      case just_audio.ProcessingState.completed:
        _stateController.add(PlaybackState.completed);
    }
  }

  void dispose() {
    _player.dispose();
    _stateController.close();
  }
}
