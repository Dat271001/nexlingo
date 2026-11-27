import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import 'speaking_cleanup.dart';

enum SpeakingPlaybackPhase { idle, loading, pending, playing, failure }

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
    this.requestTimeout = const Duration(seconds: 8),
    this.pendingRetryDelays = const [
      Duration(milliseconds: 500),
      Duration(seconds: 1),
    ],
  }) : _repository = repository.scoped(),
       _journal = journal,
       _player = player,
       super(const SpeakingAudioState()) {
    _subscription = player.playbackState.listen((value) {
      if (_closing ||
          isClosed ||
          state.turnId == null ||
          _playingGeneration != _generation) {
        return;
      }
      if (value == PlaybackState.playing) {
        _loadingTimer?.cancel();
        if (state.phase == SpeakingPlaybackPhase.playing) return;
        emit(
          SpeakingAudioState(
            phase: SpeakingPlaybackPhase.playing,
            turnId: state.turnId,
          ),
        );
      }
      if ((value == PlaybackState.completed ||
              value == PlaybackState.paused ||
              value == PlaybackState.idle) &&
          state.phase == SpeakingPlaybackPhase.playing) {
        _playingGeneration = null;
        emit(const SpeakingAudioState());
      }
      if (value == PlaybackState.error) {
        _loadingTimer?.cancel();
        _playingGeneration = null;
        emit(
          SpeakingAudioState(
            phase: SpeakingPlaybackPhase.failure,
            turnId: state.turnId,
            failure: const AppFailure(
              code: AppErrorCode.unknown,
              message: 'Speaking audio playback failed.',
            ),
          ),
        );
      }
    });
  }
  final SpeakingRepository _repository;
  final SpeakingJournal _journal;
  final AudioPlaybackRepository _player;
  final Duration requestTimeout;
  final List<Duration> pendingRetryDelays;
  late final StreamSubscription<PlaybackState> _subscription;
  SpeakingMedia? _media;
  String? _mediaKey;
  String? _requestKey;
  Future<void>? _preparing;
  int _generation = 0;
  int? _playingGeneration;
  Timer? _loadingTimer, _retryTimer;
  Completer<void>? _retryWait;
  bool _closing = false;
  Future<void>? _closeFuture;
  Future<void> _operations = Future.value();
  final Set<String> _requestedAuto = {};
  bool _current(int gen) => !_closing && !isClosed && gen == _generation;

  Future<void> prepare() => _preparing ??= _serialize(() async {
    if (_closing || isClosed) return;
    final player = _player;
    if (player case final PreparedAudioPlaybackRepository prepared) {
      await speakingCleanup(prepared.prepare);
    }
  });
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
    if (state.phase == SpeakingPlaybackPhase.loading &&
        state.turnId == turnId &&
        _requestKey == '$sessionId:$turnId') {
      return;
    }
    _cancelWaiting();
    final gen = ++_generation;
    _playingGeneration = null;
    final key = '$sessionId:$turnId';
    _requestKey = key;
    _repository.cancelPendingRequests();
    emit(
      SpeakingAudioState(phase: SpeakingPlaybackPhase.loading, turnId: turnId),
    );
    // Read-only download can overlap native player preparation and teardown.
    final download = _media != null && _mediaKey == key
        ? null
        : _download(sessionId, turnId, gen);
    _loadingTimer = Timer(requestTimeout, () {
      if (!_current(gen) || state.phase != SpeakingPlaybackPhase.loading) {
        return;
      }
      ++_generation;
      _playingGeneration = null;
      _cancelWaiting();
      _repository.cancelPendingRequests();
      emit(
        SpeakingAudioState(
          phase: SpeakingPlaybackPhase.failure,
          turnId: turnId,
          failure: _timeout,
        ),
      );
      // Keep native teardown serialized even if the platform is slow.
      unawaited(
        speakingCleanup(
          () => _serialize(() async {
            await _player.stop();
          }),
        ),
      );
    });
    await _serialize(() async {
      if (!_current(gen)) return;
      final stopped = await _pausePlayer();
      if (!_current(gen)) return;
      if (stopped.isFailure) {
        _loadingTimer?.cancel();
        emit(
          SpeakingAudioState(
            phase: SpeakingPlaybackPhase.failure,
            turnId: turnId,
            failure: stopped.failureOrNull,
          ),
        );
        return;
      }
      if (_mediaKey != key) await _release();
    });
    final prepared = await download;
    if (!_current(gen) || state.phase == SpeakingPlaybackPhase.failure) {
      if (prepared?.isSuccess == true) {
        await _repository.releaseAudio(prepared!.dataOrNull!);
      }
      return;
    }
    if (_media != null && _mediaKey == key) {
      await _serialize(() async {
        if (_current(gen)) _playPrepared(gen, turnId);
      });
      return;
    }
    _mediaKey = key;
    if (prepared == null) return;
    if (prepared.isFailure) {
      _loadingTimer?.cancel();
      if (isSpeakingCancellation(prepared.failureOrNull)) {
        emit(const SpeakingAudioState());
        return;
      }
      final pending = _isPending(prepared.failureOrNull);
      emit(
        SpeakingAudioState(
          phase: pending
              ? SpeakingPlaybackPhase.pending
              : SpeakingPlaybackPhase.failure,
          turnId: turnId,
          failure: pending ? null : prepared.failureOrNull,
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
      _playPrepared(gen, turnId);
    });
  }

  static bool _isPending(AppFailure? failure) => switch (failure?.cause) {
    SpeakingError(httpStatus: 409, code: 8106) => true,
    _ => false,
  };

  Future<Result<SpeakingMedia>> _download(
    int sessionId,
    int turnId,
    int gen,
  ) async {
    for (var attempt = 0; ; attempt++) {
      var expired = false;
      final request = Future.sync(
        () => _repository.prepareAudio(sessionId, turnId),
      );
      // Some platform/fake transports complete even after cancellation.
      unawaited(
        request.then<void>((result) {
          if (expired && result.isSuccess) {
            unawaited(
              speakingCleanup(
                () => _repository.releaseAudio(result.dataOrNull!),
              ),
            );
          }
        }, onError: (Object _, StackTrace _) {}),
      );
      Result<SpeakingMedia> result;
      try {
        result = await request.timeout(requestTimeout);
      } on TimeoutException {
        expired = true;
        if (_current(gen)) _repository.cancelPendingRequests();
        return const Result.failure(_timeout);
      } on Object catch (error) {
        return Result.failure(ExceptionMapper.toFailure(error));
      }
      if (!_current(gen) ||
          !_isPending(result.failureOrNull) ||
          attempt >= pendingRetryDelays.length) {
        return result;
      }
      final wait = Completer<void>();
      _retryWait = wait;
      _retryTimer = Timer(pendingRetryDelays[attempt], wait.complete);
      await wait.future;
      if (identical(_retryWait, wait)) _retryWait = null;
      if (!_current(gen)) return result;
    }
  }

  void _cancelWaiting() {
    _loadingTimer?.cancel();
    _retryTimer?.cancel();
    final wait = _retryWait;
    _retryWait = null;
    if (wait != null && !wait.isCompleted) wait.complete();
  }

  static const _timeout = AppFailure(
    code: AppErrorCode.timeout,
    message: 'Speaking audio preparation timed out.',
  );

  void _playPrepared(int gen, int turnId) {
    _playingGeneration = gen;
    unawaited(
      Future.sync(() => _player.playFromFile(_media!.path)).then(
        (result) {
          if (_current(gen) && result.isFailure) {
            _loadingTimer?.cancel();
            _playingGeneration = null;
            emit(
              SpeakingAudioState(
                phase: SpeakingPlaybackPhase.failure,
                turnId: turnId,
                failure: result.failureOrNull,
              ),
            );
          }
        },
        onError: (Object error, StackTrace _) {
          if (!_current(gen)) return;
          _loadingTimer?.cancel();
          _playingGeneration = null;
          emit(
            SpeakingAudioState(
              phase: SpeakingPlaybackPhase.failure,
              turnId: turnId,
              failure: ExceptionMapper.toFailure(error),
            ),
          );
        },
      ),
    );
  }

  Future<void> _release() async {
    final media = _media;
    _media = null;
    _mediaKey = null;
    if (media != null) await _repository.releaseAudio(media);
  }

  Future<Result<void>> _pausePlayer() async {
    try {
      return _player is PreparedAudioPlaybackRepository
          ? await _player.pause()
          : await _player.stop();
    } on Object catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  /// Stop audible output while retaining the active playback resource.
  Future<bool> quiet() async {
    final gen = ++_generation;
    final turnId = state.turnId;
    _playingGeneration = null;
    _cancelWaiting();
    _repository.cancelPendingRequests();
    if (!_closing && !isClosed) emit(const SpeakingAudioState());
    var silenced = false;
    await _serialize(() async {
      final result = await _pausePlayer();
      silenced = result.isSuccess;
      if (_current(gen) && result.isFailure) {
        emit(
          SpeakingAudioState(
            phase: SpeakingPlaybackPhase.failure,
            turnId: turnId,
            failure: result.failureOrNull,
          ),
        );
      }
    });
    return silenced;
  }

  Future<void> stop() async {
    ++_generation;
    _playingGeneration = null;
    _cancelWaiting();
    // A new play must not reuse media queued for release by this stop.
    _mediaKey = null;
    _repository.cancelPendingRequests();
    if (!_closing && !isClosed) emit(const SpeakingAudioState());
    await _serialize(() async {
      await _player.stop();
      await _release();
      _preparing = null;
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
