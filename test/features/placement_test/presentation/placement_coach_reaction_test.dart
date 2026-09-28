import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_coach_reaction.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot_state.dart';

void main() {
  test('server-confirmed correct streak celebrates from three answers', () {
    var coach = const PlacementCoachReaction();
    expect(coach.mascot, NexLingoMascotState.idle);
    coach = coach.afterAnswer(true);
    expect(coach.correctStreak, 1);
    expect(coach.mascot, NexLingoMascotState.success);
    coach = coach.afterAnswer(true).afterAnswer(true);
    expect(coach.correctStreak, 3);
    expect(coach.mascot, NexLingoMascotState.celebrating);
    expect(coach.wrongStreak, 0);
  });

  test('wrong answers encourage and reset the correct streak', () {
    final coach = const PlacementCoachReaction()
        .afterAnswer(true)
        .afterAnswer(false)
        .afterAnswer(false, explanation: 'Use the past tense.');
    expect(coach.correctStreak, 0);
    expect(coach.wrongStreak, 2);
    expect(coach.mascot, NexLingoMascotState.encouraging);
    expect(coach.explanation, 'Use the past tense.');
    expect(coach.afterAnswer(true).wrongStreak, 0);
  });

  test('missing correctness is neutral and does not invent a score', () {
    final coach = const PlacementCoachReaction()
        .afterAnswer(true)
        .afterAnswer(null, explanation: 'Unverified');
    expect(coach.correctStreak, 1);
    expect(coach.wrongStreak, 0);
    expect(coach.correct, isNull);
    expect(coach.explanation, isNull);
    expect(coach.mascot, NexLingoMascotState.idle);
  });
}
