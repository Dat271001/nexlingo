import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../domain/exercise_audio.dart';

final class JustAudioExercisePlayer implements ExerciseAudio {
  JustAudioExercisePlayer() {
    _subscription = _player.playerStateStream.listen((s) {
      if (!_events.isClosed) {
        _events.add(switch (s.processingState) {
          ProcessingState.idle => ExerciseAudioStatus.idle,
          ProcessingState.loading ||
          ProcessingState.buffering => ExerciseAudioStatus.loading,
          ProcessingState.completed => ExerciseAudioStatus.completed,
          ProcessingState.ready =>
            s.playing
                ? ExerciseAudioStatus.playing
                : ExerciseAudioStatus.paused,
        });
      }
    });
  }
  final AudioPlayer _player = AudioPlayer();
  final _events = StreamController<ExerciseAudioStatus>.broadcast();
  late final StreamSubscription<PlayerState> _subscription;
  @override
  Stream<ExerciseAudioStatus> get states => _events.stream;
  @override
  Stream<Duration> get positions => _player.positionStream;
  @override
  Future<void> load(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !{'https', 'http'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      throw const FormatException('Invalid audio URL');
    }
    await _player.setUrl(url);
  }

  @override
  void play() {
    unawaited(
      _player.play().catchError((Object _) {
        if (!_events.isClosed) _events.add(ExerciseAudioStatus.error);
      }),
    );
  }

  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> rewind() => _player.seek(Duration.zero);
  @override
  Future<void> dispose() async {
    await _subscription.cancel();
    await _player.dispose();
    await _events.close();
  }
}
