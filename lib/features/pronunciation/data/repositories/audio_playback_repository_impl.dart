import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart' as just_audio;
import 'package:nexlingo/core/error/app_failure_extensions.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';

@LazySingleton(as: AudioPlaybackRepository)
final class AudioPlaybackRepositoryImpl
    implements AudioPlaybackRepository, PreparedAudioPlaybackRepository {
  AudioPlaybackRepositoryImpl(this._player) {
    _subscription = _player.playerStateStream.listen(_handlePlayerState);
  }

  final just_audio.AudioPlayer _player;
  int _generation = 0;
  Future<void>? _preparing;
  Directory? _warmDirectory;
  late final StreamSubscription<just_audio.PlayerState> _subscription;
  bool _completed = false;
  String? _loadedUrl;
  String? _loadedFile;
  final StreamController<PlaybackState> _stateController =
      StreamController<PlaybackState>.broadcast();

  @override
  Future<void> prepare() => _preparing ??= _prepare();

  Future<void> _prepare() async {
    final generation = _generation;
    try {
      if (_player.audioSource != null) return;
      final directory = await Directory.systemTemp.createTemp('nexlingo-warm-');
      _warmDirectory = directory;
      // Prime the native player without playing sound or taking audio focus.
      final bytes = Uint8List(364);
      final header = ByteData.sublistView(bytes);
      bytes.setRange(0, 4, 'RIFF'.codeUnits);
      header.setUint32(4, bytes.length - 8, Endian.little);
      bytes.setRange(8, 16, 'WAVEfmt '.codeUnits);
      header.setUint32(16, 16, Endian.little);
      header.setUint16(20, 1, Endian.little);
      header.setUint16(22, 1, Endian.little);
      header.setUint32(24, 16000, Endian.little);
      header.setUint32(28, 32000, Endian.little);
      header.setUint16(32, 2, Endian.little);
      header.setUint16(34, 16, Endian.little);
      bytes.setRange(36, 40, 'data'.codeUnits);
      header.setUint32(40, bytes.length - 44, Endian.little);
      final file = await File(
        '${directory.path}/silence.wav',
      ).writeAsBytes(bytes);
      if (generation == _generation) await _player.setFilePath(file.path);
    } on Object {
      // Preparation is opportunistic; real playback still reports its errors.
    } finally {
      await _releaseWarmFile();
    }
  }

  Future<void> _releaseWarmFile() async {
    final directory = _warmDirectory;
    _warmDirectory = null;
    if (directory == null) return;
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      // The OS can still hold an open decoder handle until the player stops.
      _warmDirectory = directory;
    }
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    final generation = ++_generation;
    await _preparing;
    if (generation != _generation) return const Result.success(null);
    _loadedFile = null;
    try {
      _stateController.add(PlaybackState.loading);
      if (_loadedUrl == url) {
        await _player.seek(Duration.zero);
      } else {
        _loadedUrl = null;
        await _player.setUrl(url);
        if (generation == _generation) _loadedUrl = url;
      }
      if (generation != _generation) return const Result.success(null);
      await _player.play();
      return const Result.success(null);
    } catch (error) {
      if (generation != _generation) return const Result.success(null);
      _loadedUrl = null;
      _stateController.add(PlaybackState.error);
      return Result.failure(
        AppFailureExtensions.playbackFailed(error.toString()),
      );
    }
  }

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    final generation = ++_generation;
    await _preparing;
    if (generation != _generation) return const Result.success(null);
    try {
      _stateController.add(PlaybackState.loading);
      _loadedUrl = null;
      if (_loadedFile == filePath) {
        await _player.seek(Duration.zero);
      } else {
        await _player.setFilePath(filePath);
        if (generation != _generation) return const Result.success(null);
        _loadedFile = filePath;
      }
      if (generation != _generation) return const Result.success(null);
      await _player.play();
      return const Result.success(null);
    } catch (error) {
      if (generation != _generation) return const Result.success(null);
      _loadedFile = null;
      _stateController.add(PlaybackState.error);
      return Result.failure(
        AppFailureExtensions.playbackFailed(error.toString()),
      );
    }
  }

  @override
  Future<Result<void>> stop() async {
    _generation++;
    try {
      _loadedUrl = null;
      await _player.stop();
      await _preparing;
      _preparing = null;
      _loadedFile = null;
      await _releaseWarmFile();
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> pause() async {
    final generation = ++_generation;
    final rewind = _completed;
    try {
      await _player.pause();
      if (rewind && generation == _generation) {
        await _player.seek(Duration.zero);
      }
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
    _completed = state.processingState == just_audio.ProcessingState.completed;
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
    _generation++;
    unawaited(_subscription.cancel());
    unawaited(_player.dispose());
    unawaited(_releaseWarmFile());
    _stateController.close();
  }
}
