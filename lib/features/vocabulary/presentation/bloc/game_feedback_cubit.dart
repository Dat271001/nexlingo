import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/game_feedback_repository.dart';

final class GameFeedbackState {
  const GameFeedbackState({
    this.enabled = true,
    this.ready = false,
    this.saving = false,
    this.streak = 0,
    this.encouragement = false,
    this.greeting = false,
    this.saveError = 0,
  });
  final bool enabled, ready, saving, encouragement, greeting;
  final int streak, saveError;
}

final class GameFeedbackCubit extends Cubit<GameFeedbackState> {
  GameFeedbackCubit(this._repository) : super(const GameFeedbackState());
  final GameFeedbackRepository _repository;
  final _seen = <(int, int)>{};
  Timer? _timer;
  bool _active = false;
  bool _closing = false;
  int _generation = 0;

  Future<void> load() async {
    var enabled = true;
    try {
      enabled = await _repository.soundEnabled();
    } on Object {
      // No delayed sound when a device preference cannot be read.
      enabled = false;
    }
    if (!_closing) _emit(enabled: enabled, ready: true);
  }

  void setActive(bool value) {
    _active = value;
    if (!value) clear();
  }

  void greet() {
    if (!_active || _closing) return;
    _emit(greeting: true);
    _expire();
  }

  Future<void> answer({
    required int roundId,
    required int questionId,
    required bool? correct,
    required int correctStreak,
    required int wrongStreak,
    required Future<void> Function() stopLessonAudio,
  }) async {
    if (_closing || correct == null || !_seen.add((roundId, questionId))) {
      return;
    }
    if (!_active) return;
    final generation = ++_generation;
    final streak = correct && correctStreak >= 3 && correctStreak % 3 == 0
        ? correctStreak
        : 0;
    _emit(
      streak: streak,
      encouragement: !correct && wrongStreak >= 2 && wrongStreak.isEven,
    );
    _expire();
    try {
      await stopLessonAudio();
      if (_closing ||
          !_active ||
          !state.ready ||
          !state.enabled ||
          generation != _generation) {
        return;
      }
      await _repository.play(correct);
    } on Object {
      // An optional cue cannot turn an accepted answer into an error.
    }
  }

  Future<void> toggle() async {
    if (_closing || !state.ready || state.saving) return;
    final previous = state.enabled;
    _generation++;
    _emit(enabled: !previous, saving: true);
    unawaited(_stop());
    try {
      await _repository.setSoundEnabled(!previous);
      if (!_closing) _emit(saving: false);
    } on Object {
      if (!_closing) {
        _emit(enabled: previous, saving: false, saveError: state.saveError + 1);
      }
    }
  }

  void clear() {
    _generation++;
    _timer?.cancel();
    if (!_closing) _emit();
    unawaited(_stop());
  }

  Future<void> _stop() async {
    try {
      await _repository.stop();
    } on Object {
      // Optional playback can already have been released by the platform.
    }
  }

  void _expire() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1100), () {
      if (!_closing) _emit();
    });
  }

  void _emit({
    bool? enabled,
    bool? ready,
    bool? saving,
    int streak = 0,
    bool encouragement = false,
    bool greeting = false,
    int? saveError,
  }) => emit(
    GameFeedbackState(
      enabled: enabled ?? state.enabled,
      ready: ready ?? state.ready,
      saving: saving ?? state.saving,
      streak: streak,
      encouragement: encouragement,
      greeting: greeting,
      saveError: saveError ?? state.saveError,
    ),
  );

  @override
  Future<void> close() async {
    _closing = true;
    _generation++;
    _timer?.cancel();
    try {
      await _repository.dispose();
    } on Object {
      // Teardown must still close the presentation stream.
    }
    return super.close();
  }
}
