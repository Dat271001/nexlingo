/// Optional presentation effects, never a source of answer correctness.
abstract interface class GameFeedbackRepository {
  Future<bool> soundEnabled();
  Future<void> setSoundEnabled(bool enabled);
  Future<void> play(bool correct);
  Future<void> stop();
  Future<void> dispose();
}
