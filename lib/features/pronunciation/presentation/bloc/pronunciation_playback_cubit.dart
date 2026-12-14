import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum PronunciationPlaybackStatus { idle, loading, playing, failure }

final class PronunciationPlaybackState {
  const PronunciationPlaybackState({
    required this.status,
    this.activeKey,
    this.failure,
  });

  final PronunciationPlaybackStatus status;
  final String? activeKey;
  final AppFailure? failure;
}

final class PronunciationPlaybackCubit
    extends Cubit<PronunciationPlaybackState> {
  PronunciationPlaybackCubit({
    required PronunciationLearningRepository pronunciationRepository,
    required AudioPlaybackRepository playbackRepository,
  }) : _pronunciationRepository = pronunciationRepository,
       _playbackRepository = playbackRepository,
       super(
         const PronunciationPlaybackState(
           status: PronunciationPlaybackStatus.idle,
         ),
       ) {
    _events = _playbackRepository.playbackState.listen(_onPlayback);
  }

  late final StreamSubscription<PlaybackState> _events;
  final PronunciationLearningRepository _pronunciationRepository;
  final AudioPlaybackRepository _playbackRepository;
  PlayableAudioSource? _currentSource;
  int _operationGeneration = 0;
  bool _isClosing = false;

  int? _playingGeneration;
  Future<Result<void>>? _stopping;
  String? _sourceKey;

  Future<void> play(String key, PronunciationAudioRequest request) =>
      _start(key, request: request);

  Future<void> playRecording(String key, String path) =>
      _start(key, recording: path);

  Future<void> _start(
    String key, {
    PronunciationAudioRequest? request,
    String? recording,
  }) async {
    if (_isClosing || isClosed || state.activeKey == key) return;
    final generation = ++_operationGeneration;
    final replay =
        _sourceKey == key && state.status == PronunciationPlaybackStatus.idle;
    final sourceToReplay = replay ? _currentSource : null;
    final stopping = replay ? _stopping : _stopSource();
    emit(
      PronunciationPlaybackState(
        status: PronunciationPlaybackStatus.loading,
        activeKey: key,
      ),
    );
    final prepared = sourceToReplay != null
        ? Result.success(sourceToReplay)
        : recording != null
        ? Result.success(
            PlayableAudioSource.file(recording, isTemporaryFile: false),
          )
        : await _pronunciationRepository.prepareAudioSource(request!);
    final source = prepared.dataOrNull;
    final stopped = await stopping;
    if (!_isActive(generation) || stopped?.isFailure == true) {
      if (source != null && !replay) await _releaseTemporarySource(source);
      if (stopped?.failureOrNull case final failure?) {
        _emitFailure(failure, generation);
      }
      return;
    }
    if (source == null || source.isUnavailable) {
      _emitFailure(prepared.failureOrNull ?? _unavailableFailure, generation);
      return;
    }

    _currentSource = source;
    _sourceKey = key;
    // just_audio's play future finishes at the end of playback, not at start.
    final result = recording != null || source.isTemporaryFile
        ? await _playbackRepository.playFromFile(source.location)
        : await _playbackRepository.playFromUrl(source.location);
    if (!_isActive(generation)) return;
    if (result.isFailure) {
      _emitFailure(result.failureOrNull!, generation);
      await _stopSource();
    }
  }

  void _onPlayback(PlaybackState event) {
    if (_isClosing ||
        isClosed ||
        _currentSource == null ||
        _sourceKey != state.activeKey ||
        _stopping != null) {
      return;
    }
    if (event == PlaybackState.playing) {
      _playingGeneration = _operationGeneration;
      if (state.status != PronunciationPlaybackStatus.playing) {
        emit(
          PronunciationPlaybackState(
            status: PronunciationPlaybackStatus.playing,
            activeKey: _sourceKey,
          ),
        );
      }
      return;
    }
    if (event == PlaybackState.error) {
      _emitFailure(_unavailableFailure, ++_operationGeneration);
      unawaited(_stopSource());
      return;
    }
    if (_playingGeneration != _operationGeneration) return;
    if (event == PlaybackState.completed) {
      final generation = ++_operationGeneration;
      _playingGeneration = null;
      _stopping = _playbackRepository.pause().whenComplete(() {
        if (_currentSource != null &&
            _sourceKey != null &&
            _playingGeneration == null) {
          _stopping = null;
        }
      });
      _idle(generation);
    } else if (event == PlaybackState.paused || event == PlaybackState.idle) {
      unawaited(stop());
    }
  }

  Future<Result<void>>? _stopSource() {
    final previous = _currentSource;
    if (previous == null) return _stopping;
    _currentSource = null;
    _sourceKey = null;
    _playingGeneration = null;
    final pending = _stopping;
    return _stopping = () async {
      await pending;
      final result = await _playbackRepository.stop();
      await _releaseTemporarySource(previous);
      _stopping = null;
      return result;
    }();
  }

  Future<void> stop() async {
    if (_isClosing || isClosed) return;
    final generation = ++_operationGeneration;
    final stopping = _stopSource();
    _idle(generation);
    final result = await stopping;
    if (result?.failureOrNull case final failure?) {
      _emitFailure(failure, generation);
    }
  }

  void _idle(int generation) {
    if (_isActive(generation)) {
      emit(
        const PronunciationPlaybackState(
          status: PronunciationPlaybackStatus.idle,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    _operationGeneration++;
    await _events.cancel();
    await _stopSource();
    return super.close();
  }

  Future<void> _releaseTemporarySource(PlayableAudioSource source) async {
    if (source.isTemporaryFile) {
      await _pronunciationRepository.releaseTemporaryAudio(source);
    }
  }

  bool _isActive(int generation) =>
      !_isClosing && !isClosed && generation == _operationGeneration;

  void _emitFailure(AppFailure failure, int generation) {
    if (!_isActive(generation)) return;
    emit(
      PronunciationPlaybackState(
        status: PronunciationPlaybackStatus.failure,
        failure: failure,
      ),
    );
  }

  static const AppFailure _unavailableFailure = AppFailure(
    code: AppErrorCode.validation,
    message: 'No playable audio source is available.',
  );
}
