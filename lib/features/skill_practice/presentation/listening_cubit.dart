import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/exercise_audio.dart';

final class ListeningCubit extends Cubit<ExerciseAudioStatus> {
  ListeningCubit(this.player, this.url, this.onStart)
    : super(ExerciseAudioStatus.idle) {
    _subscription = player.states.listen((s) {
      if (s == ExerciseAudioStatus.completed) _started = false;
      if (s == ExerciseAudioStatus.error) _loaded = false;
      if (!isClosed) emit(s);
    });
  }
  final ExerciseAudio player;
  final String url;
  final Future<bool> Function() onStart;
  late final StreamSubscription<ExerciseAudioStatus> _subscription;
  bool _loaded = false, _started = false, _busy = false;
  int _operation = 0;
  Future<void> toggle({bool restart = false}) async {
    if (_busy || isClosed) return;
    if (!restart && state == ExerciseAudioStatus.playing) {
      await pause();
      return;
    }
    _busy = true;
    final operation = ++_operation;
    try {
      if (!_loaded) {
        emit(ExerciseAudioStatus.loading);
        await player.load(url);
        _loaded = true;
        _started = false;
      }
      if (isClosed || operation != _operation) return;
      if (restart || !_started) {
        await player.pause();
        await player.rewind();
        if (isClosed || operation != _operation) return;
        if (!await onStart()) return;
        if (isClosed || operation != _operation) return;
        _started = true;
      }
      player.play();
    } on Object {
      _loaded = false;
      if (!isClosed) emit(ExerciseAudioStatus.error);
    } finally {
      _busy = false;
    }
  }

  Future<void> pause() async {
    _operation++;
    try {
      await player.pause();
    } on Object {
      if (!isClosed) emit(ExerciseAudioStatus.error);
    }
  }

  @override
  Future<void> close() async {
    _operation++;
    await _subscription.cancel();
    await player.dispose();
    await super.close();
  }
}
