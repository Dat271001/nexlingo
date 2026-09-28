import 'package:nexlingo/shared/mascot/nexlingo_mascot_state.dart';

/// Session-only encouragement based on server feedback, never placement scoring.
final class PlacementCoachReaction {
  const PlacementCoachReaction({
    this.correctStreak = 0,
    this.wrongStreak = 0,
    this.correct,
    this.explanation,
  });
  final int correctStreak, wrongStreak;
  final bool? correct;
  final String? explanation;

  PlacementCoachReaction afterAnswer(bool? value, {String? explanation}) =>
      PlacementCoachReaction(
        correct: value,
        correctStreak: value == null
            ? correctStreak
            : value
            ? correctStreak + 1
            : 0,
        wrongStreak: value == null
            ? wrongStreak
            : value
            ? 0
            : wrongStreak + 1,
        explanation: value == null ? null : explanation,
      );

  NexLingoMascotState get mascot => switch (correct) {
    true when correctStreak >= 3 => NexLingoMascotState.celebrating,
    true => NexLingoMascotState.success,
    false => NexLingoMascotState.encouraging,
    null => NexLingoMascotState.idle,
  };
}
