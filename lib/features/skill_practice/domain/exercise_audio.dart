enum ExerciseAudioStatus { idle, loading, playing, paused, completed, error }

abstract interface class ExerciseAudio {
  Stream<ExerciseAudioStatus> get states;
  Stream<Duration> get positions;
  Future<void> load(String url);
  void play();
  Future<void> pause();
  Future<void> rewind();
  Future<void> dispose();
}
