import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';

enum VocabularyAudioStatus { idle, loading, playing, failure }

final class VocabularyAudioState {
  const VocabularyAudioState({
    this.status = VocabularyAudioStatus.idle,
    this.activeKey,
    this.failure,
  });
  final VocabularyAudioStatus status;
  final String? activeKey;
  final AppFailure? failure;
}

final class VocabularyAudioCubit extends Cubit<VocabularyAudioState> {
  VocabularyAudioCubit({required AudioPlaybackRepository playbackRepository})
    : _repository = playbackRepository,
      _queue = _queues[playbackRepository] ??= _VocabularyPlaybackQueue(),
      super(const VocabularyAudioState()) {
    _subscription = _repository.playbackState.listen(_onPlayback);
  }

  static final _queues = Expando<_VocabularyPlaybackQueue>();
  final AudioPlaybackRepository _repository;
  final _VocabularyPlaybackQueue _queue;
  late final StreamSubscription<PlaybackState> _subscription;
  Completer<void>? _sourceReady;
  int _generation = 0;
  bool _closing = false;

  Future<void> play(String key, String? url) {
    if (_closing || isClosed) return Future.value();
    final uri = url == null ? null : Uri.tryParse(url.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      emit(
        VocabularyAudioState(
          status: VocabularyAudioStatus.failure,
          activeKey: key,
          failure: _unavailable,
        ),
      );
      return Future.value();
    }
    if (state.activeKey == key &&
        (state.status == VocabularyAudioStatus.playing ||
            state.status == VocabularyAudioStatus.loading)) {
      return stop();
    }
    final generation = ++_generation;
    final owner = _queue.owner;
    if (owner != null && !identical(owner, this)) owner._generation++;
    owner?._releaseSource();
    emit(
      VocabularyAudioState(
        status: VocabularyAudioStatus.loading,
        activeKey: key,
      ),
    );
    return _queue.run(() async {
      if (!_active(generation)) return;
      final previousOwner = _queue.owner;
      if (previousOwner != null && !identical(previousOwner, this)) {
        previousOwner._generation++;
      }
      previousOwner?._relinquish(
        preserveLoading: identical(previousOwner, this),
      );
      _queue.owner = this;
      final stopped = await _repository.stop();
      if (!_active(generation)) return;
      if (stopped.isFailure) {
        _fail(stopped.failureOrNull!, generation, key);
        return;
      }
      final ready = Completer<void>();
      _sourceReady = ready;
      // playFromUrl completes when just_audio finishes the clip. The stream
      // releases source setup serialization as soon as that clip is playing.
      final playback = _repository.playFromUrl(uri.toString());
      unawaited(
        playback.then((result) {
          if (!ready.isCompleted) ready.complete();
          if (!_active(generation)) return;
          if (result.isFailure) {
            _fail(result.failureOrNull!, generation, key);
          }
        }),
      );
      await ready.future;
      if (identical(_sourceReady, ready)) _sourceReady = null;
    });
  }

  Future<void> stop() {
    if (_closing || isClosed) return Future.value();
    final generation = ++_generation;
    _releaseSource();
    emit(const VocabularyAudioState());
    return _queue.run(() async {
      if (!identical(_queue.owner, this)) return;
      final result = await _repository.stop();
      if (identical(_queue.owner, this)) _queue.owner = null;
      if (result.isFailure) _fail(result.failureOrNull!, generation, null);
    });
  }

  void _relinquish({bool preserveLoading = false}) {
    // A queued new request on the same controller must retain its generation.
    if (!_closing &&
        !isClosed &&
        (!preserveLoading || state.status != VocabularyAudioStatus.loading)) {
      emit(const VocabularyAudioState());
    }
  }

  void _releaseSource() {
    final ready = _sourceReady;
    if (ready != null && !ready.isCompleted) ready.complete();
  }

  void _onPlayback(PlaybackState value) {
    if (isClosed || !identical(_queue.owner, this)) return;
    if (value == PlaybackState.playing ||
        value == PlaybackState.completed ||
        value == PlaybackState.error) {
      final ready = _sourceReady;
      if (ready != null && !ready.isCompleted) ready.complete();
    }
    if (_closing) return;
    if (state.activeKey == null) return;
    switch (value) {
      case PlaybackState.playing:
        emit(
          VocabularyAudioState(
            status: VocabularyAudioStatus.playing,
            activeKey: state.activeKey,
          ),
        );
      case PlaybackState.completed:
        emit(const VocabularyAudioState());
      case PlaybackState.error:
        emit(
          VocabularyAudioState(
            status: VocabularyAudioStatus.failure,
            activeKey: state.activeKey,
            failure: _unavailable,
          ),
        );
      case PlaybackState.idle:
      case PlaybackState.loading:
      case PlaybackState.paused:
        break;
    }
  }

  bool _active(int generation) =>
      !_closing && !isClosed && generation == _generation;

  void _fail(AppFailure failure, int generation, String? key) {
    if (_active(generation)) {
      emit(
        VocabularyAudioState(
          status: VocabularyAudioStatus.failure,
          activeKey: key,
          failure: failure,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    _generation++;
    _releaseSource();
    await _queue.run(() async {
      if (identical(_queue.owner, this)) {
        await _repository.stop();
        _queue.owner = null;
      }
    });
    await _subscription.cancel();
    return super.close();
  }

  static const _unavailable = AppFailure(
    code: AppErrorCode.validation,
    message: 'Vocabulary audio unavailable.',
  );
}

final class _VocabularyPlaybackQueue {
  Future<void> _tail = Future.value();
  VocabularyAudioCubit? owner;
  Future<void> run(Future<void> Function() operation) {
    final next = _tail.then((_) => operation());
    _tail = next.catchError((Object _) {});
    return next;
  }
}
