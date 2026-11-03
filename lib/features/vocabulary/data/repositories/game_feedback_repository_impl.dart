import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/game_feedback_repository.dart';

@Injectable(as: GameFeedbackRepository)
final class GameFeedbackRepositoryImpl implements GameFeedbackRepository {
  GameFeedbackRepositoryImpl();
  GameFeedbackRepositoryImpl.withPreferences(this._preferences);

  static const preferenceKey = 'minigame.sound.enabled';
  SharedPreferences? _preferences;
  Future<SharedPreferences> get _storage async =>
      _preferences ??= await SharedPreferences.getInstance();
  AudioPlayer? _player;
  Future<void> _tail = Future.value();
  int _generation = 0;
  bool _disposed = false;

  @override
  Future<bool> soundEnabled() async =>
      (await _storage).getBool(preferenceKey) ?? true;

  @override
  Future<void> setSoundEnabled(bool enabled) async {
    if (!await (await _storage).setBool(preferenceKey, enabled)) {
      throw StateError('Could not save game sound preference');
    }
  }

  @override
  Future<void> play(bool correct) {
    final generation = ++_generation;
    return _enqueue(() async {
      if (_disposed || generation != _generation) return;
      final player = _player ??= AudioPlayer();
      await player.stop();
      if (_disposed || generation != _generation) return;
      await player.setAsset(
        'assets/audio/game_${correct ? 'correct' : 'incorrect'}.wav',
      );
      if (_disposed || generation != _generation) return;
      await player.setVolume(.35);
      if (_disposed || generation != _generation) return;
      // Do not hold the operation queue until the clip ends: Next/mute wins.
      unawaited(player.play().catchError((Object _) {}));
    });
  }

  @override
  Future<void> stop() {
    _generation++;
    return _enqueue(() async => _player?.stop());
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    _tail = _tail.then((_) => operation()).catchError((Object _) {
      // Decorative audio is best-effort and must never interrupt learning.
    });
    return _tail;
  }

  @override
  Future<void> dispose() {
    _disposed = true;
    _generation++;
    return _enqueue(() async {
      await _player?.dispose();
      _player = null;
    });
  }
}
