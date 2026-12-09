import 'package:nexlingo/features/vocabulary/domain/repositories/game_feedback_repository.dart';

final class GameFeedbackFake implements GameFeedbackRepository {
  bool enabled = true;
  bool failRead = false, failWrite = false, failPlay = false;
  bool disposed = false;
  int stops = 0;
  final played = <bool>[];
  @override
  Future<bool> soundEnabled() async {
    if (failRead) throw StateError('read');
    return enabled;
  }

  @override
  Future<void> setSoundEnabled(bool value) async {
    if (failWrite) throw StateError('write');
    enabled = value;
  }

  @override
  Future<void> play(bool correct) async {
    if (failPlay) throw StateError('play');
    played.add(correct);
  }

  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}
