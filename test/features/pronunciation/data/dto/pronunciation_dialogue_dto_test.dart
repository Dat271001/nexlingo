import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_dialogue_dto.dart';

void main() {
  test('maps dialogue list, detail, and nullable turn progress', () {
    final page = DialogueListResponseDto.fromJson(const <String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'dialogue-1',
          'slug': 'at-the-coffee-shop',
          'title': 'At the coffee shop',
          'description': 'Practice ordering coffee.',
          'topic': 'DAILY_LIFE',
          'difficulty': 'BEGINNER',
          'estimatedMinutes': 5,
          'turnCount': 8,
          'completedTurnCount': 3,
          'progressPercent': 37.5,
          'isCompleted': false,
          'lastPracticedAt': null,
        },
      ],
      'page': 1,
      'pageSize': 20,
      'total': 1,
    }).toEntity();

    expect(page.items.single.slug, 'at-the-coffee-shop');
    expect(page.items.single.completedTurnCount, 3);
    expect(page.items.single.progressPercent, 37.5);

    final detail = DialogueDetailResponseDto.fromJson(const <String, dynamic>{
      'id': 'dialogue-1',
      'slug': 'at-the-coffee-shop',
      'title': 'At the coffee shop',
      'description': 'Practice ordering coffee.',
      'topic': 'DAILY_LIFE',
      'difficulty': 'BEGINNER',
      'estimatedMinutes': 5,
      'completedTurnCount': 0,
      'totalTurnCount': 1,
      'progressPercent': 0.0,
      'isCompleted': false,
      'lastPracticedAt': null,
      'completionSummary': <String, dynamic>{
        'isCompleted': true,
        'completedTurnCount': 1,
        'totalTurnCount': 1,
        'averageBestScore': 86.5,
        'strongestTurns': <Map<String, dynamic>>[
          <String, dynamic>{
            'turnId': 'turn-1',
            'orderIndex': 1,
            'targetText': 'Good morning. Can I have a coffee?',
            'bestScore': 86,
            'bestClassification': 'CORRECT',
          },
        ],
        'needsPracticeTurns': <Map<String, dynamic>>[
          <String, dynamic>{
            'turnId': 'turn-1',
            'orderIndex': 1,
            'targetText': 'Good morning. Can I have a coffee?',
            'bestScore': 86,
            'bestClassification': 'CORRECT',
          },
        ],
      },
      'turns': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'turn-1',
          'orderIndex': 1,
          'speakerKey': 'A',
          'speakerDisplayName': 'Customer',
          'targetText': 'Good morning. Can I have a coffee?',
          'translation': 'Chào buổi sáng.',
          'optionalHint': null,
          'attemptCount': 0,
          'bestScore': null,
          'bestClassification': null,
          'bestAttemptId': null,
          'lastAttemptId': null,
          'lastPracticedAt': null,
          'isCompleted': false,
          'totalTurnCount': 1,
        },
      ],
    }).toEntity();

    expect(detail.turns.single.targetText, contains('coffee'));
    expect(detail.turns.single.bestScore, isNull);
    expect(detail.turns.single.isCompleted, isFalse);
    expect(detail.completionSummary.isCompleted, isTrue);
    expect(detail.completionSummary.averageBestScore, 86.5);
    expect(detail.completionSummary.strongestTurns.single.turnId, 'turn-1');
    expect(detail.completionSummary.needsPracticeTurns.single.bestScore, 86);
  });
}
