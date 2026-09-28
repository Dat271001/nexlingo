import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import 'speaking_cleanup.dart';

enum SpeakingPlaybackPhase { idle, loading, playing, failure }

final class SpeakingAudioState {
  const SpeakingAudioState({
    this.phase = SpeakingPlaybackPhase.idle,
    this.turnId,
    this.failure,
  });
  final SpeakingPlaybackPhase phase;
  final int? turnId;
  final AppFailure? failure;
}

final class SpeakingAudioCubit extends Cubit<SpeakingAudioState> {
  SpeakingAudioCubit({
    required SpeakingRepository repository,
    required SpeakingJournal journal,
    required AudioPlaybackRepository player,
  }) : _repository = repository.scoped(),
       _journal = journal,
       _player = player,
       super(const SpeakingAudioState()) {
    _subscription = player.playbackState.listen((value) {
      if (_closing || isClosed || state.turnId == null) return;
      if (value == PlaybackState.playing) {
        emit(
          SpeakingAudioState(
            phase: SpeakingPlaybackPhase.playing,
            turnId: state.turnId,
          ),
        );
      }
      if (value == PlaybackState.completed) emit(const SpeakingAudioState());
    });
  }
  final SpeakingRepository _repository;
  final SpeakingJournal _journal;
  final AudioPlaybackRepository _player;
  late final StreamSubscription<PlaybackState> _subscription;
  SpeakingMedia? _media;
  int _generation = 0;
  bool _closing = false;
  Future<void>? _closeFuture;
  Future<void> _operations = Future.value();
  final Set<String> _requestedAuto = {};
  bool _current(int gen) => !_closing && !isClosed && gen == _generation;
  Future<void> _serialize(Future<void> Function() action) {
    final next = _operations.then((_) => action());
    _operations = next.catchError((Object _) {});
    return next;
  }

  Future<void> autoplay(int sessionId, int turnId) async {
    if (!_requestedAuto.add('$sessionId:$turnId')) return;
    final gen = _generation;
    final claim = await _journal.claimAutoplay(sessionId, turnId);
    if (!_current(gen)) return;
    if (claim.isFailure) {
      emit(
        SpeakingAudioState(
          phase: SpeakingPlaybackPhase.failure,
          turnId: turnId,
          failure: claim.failureOrNull,
        ),
      );
      return;
    }
    if (claim.dataOrNull == true) await play(sessionId, turnId);
  }

  Future<void> play(int sessionId, int turnId) async {
    if (_closing || isClosed) return;
    final gen = ++_generation;
    _repository.cancelPendingRequests();
    emit(
      SpeakingAudioState(phase: SpeakingPlaybackPhase.loading, turnId: turnId),
    );
    await _serialize(() async {
      if (!_current(gen)) return;
      final stopped = await _player.stop();
      if (!_current(gen)) return;
      if (stopped.isFailure) {
        emit(
          SpeakingAudioState(
            phase: SpeakingPlaybackPhase.failure,
            turnId: turnId,
            failure: stopped.failureOrNull,
          ),
        );
        return;
      }
      await _release();
    });
    if (!_current(gen) || state.phase == SpeakingPlaybackPhase.failure) return;
    final prepared = await _repository.prepareAudio(sessionId, turnId);
    if (!_current(gen)) {
      if (prepared.isSuccess) {
        await _repository.releaseAudio(prepared.dataOrNull!);
      }
      return;
    }
    if (prepared.isFailure) {
      if (isSpeakingCancellation(prepared.failureOrNull)) return;
      emit(
        SpeakingAudioState(
          phase: SpeakingPlaybackPhase.failure,
          turnId: turnId,
          failure: prepared.failureOrNull,
        ),
      );
      return;
    }
    await _serialize(() async {
      if (!_current(gen)) {
        await _repository.releaseAudio(prepared.dataOrNull!);
        return;
      }
      _media = prepared.dataOrNull;
      unawaited(
        _player.playFromFile(_media!.path).then((result) {
          if (_current(gen) && result.isFailure) {
            emit(
              SpeakingAudioState(
                phase: SpeakingPlaybackPhase.failure,
                turnId: turnId,
                failure: result.failureOrNull,
              ),
            );
          }
        }),
      );
    });
  }

  Future<void> _release() async {
    final media = _media;
    _media = null;
    if (media != null) await _repository.releaseAudio(media);
  }

  Future<void> stop() async {
    ++_generation;
    _repository.cancelPendingRequests();
    if (!_closing && !isClosed) emit(const SpeakingAudioState());
    await _serialize(() async {
      await _player.stop();
      await _release();
    });
  }

  @override
  Future<void> close() {
    if (_closeFuture != null) return _closeFuture!;
    _closing = true;
    // Detach events immediately, independently of a slow platform player.
    unawaited(speakingCleanup(() => _subscription.cancel()));
    unawaited(speakingCleanup(stop));
    return _closeFuture = super.close();
  }
}
