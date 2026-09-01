import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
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
       );

  final PronunciationLearningRepository _pronunciationRepository;
  final AudioPlaybackRepository _playbackRepository;
  PlayableAudioSource? _currentSource;

  Future<void> play(String key, PronunciationAudioRequest request) async {
    emit(
      PronunciationPlaybackState(
        status: PronunciationPlaybackStatus.loading,
        activeKey: key,
      ),
    );
    final sourceResult = await _pronunciationRepository.prepareAudioSource(
      request,
    );
    final source = sourceResult.dataOrNull;
    if (source == null || source.isUnavailable) {
      _emitFailure(sourceResult.failureOrNull ?? _unavailableFailure);
      return;
    }

    if (_currentSource != null) {
      final stopResult = await _playbackRepository.stop();
      if (stopResult.isFailure) {
        _emitFailure(stopResult.failureOrNull!);
        return;
      }
      await _releaseCurrentTemporarySource();
    }

    final playbackResult = source.isTemporaryFile
        ? await _playbackRepository.playFromFile(source.location)
        : await _playbackRepository.playFromUrl(source.location);
    if (playbackResult.isFailure) {
      if (source.isTemporaryFile) {
        await _pronunciationRepository.releaseTemporaryAudio(source);
      }
      _emitFailure(playbackResult.failureOrNull!);
      return;
    }

    _currentSource = source;
    emit(
      PronunciationPlaybackState(
        status: PronunciationPlaybackStatus.playing,
        activeKey: key,
      ),
    );
  }

  Future<void> stop() async {
    if (_currentSource == null) {
      emit(
        const PronunciationPlaybackState(
          status: PronunciationPlaybackStatus.idle,
        ),
      );
      return;
    }
    final result = await _playbackRepository.stop();
    if (result.isFailure) {
      _emitFailure(result.failureOrNull!);
      return;
    }
    await _releaseCurrentTemporarySource();
    emit(
      const PronunciationPlaybackState(
        status: PronunciationPlaybackStatus.idle,
      ),
    );
  }

  @override
  Future<void> close() async {
    if (_currentSource != null) {
      await _playbackRepository.stop();
      await _releaseCurrentTemporarySource();
    }
    return super.close();
  }

  Future<void> _releaseCurrentTemporarySource() async {
    final source = _currentSource;
    _currentSource = null;
    if (source?.isTemporaryFile == true) {
      await _pronunciationRepository.releaseTemporaryAudio(source!);
    }
  }

  void _emitFailure(AppFailure failure) {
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
