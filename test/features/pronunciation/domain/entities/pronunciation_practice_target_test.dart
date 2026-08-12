import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_target.dart';

void main() {
  test('uses learner turn number instead of conversation order', () {
    final turns = List<PronunciationDialogueTurn>.generate(8, (index) {
      final order = index + 1;
      final isLearner = order.isEven;
      return PronunciationDialogueTurn(
        id: 'turn-$order',
        orderIndex: order,
        turnRole: isLearner ? 'LEARNER' : 'PARTNER',
        speakerKey: isLearner ? 'learner' : 'partner',
        speakerDisplayName: isLearner ? 'Candidate' : 'Interviewer',
        targetText: 'Line $order',
        attemptCount: 0,
        isAssessable: isLearner,
        isCompleted: false,
        totalTurnCount: 4,
      );
    });

    final dialogue = PronunciationDialogueDetail(
      id: 'dialogue-1',
      slug: 'job-interview',
      title: 'Job interview',
      description: 'Practice a job interview.',
      topic: 'career',
      difficulty: 'intermediate',
      estimatedMinutes: 5,
      completedTurnCount: 0,
      totalTurnCount: 4,
      progressPercent: 0,
      isCompleted: false,
      turns: turns,
    );

    final target = PronunciationPracticeTarget.dialogueTurn(
      dialogue: dialogue,
      turn: turns[5],
    );

    expect(target.turnOrder, 3);
    expect(target.totalTurnCount, 4);
  });
}
