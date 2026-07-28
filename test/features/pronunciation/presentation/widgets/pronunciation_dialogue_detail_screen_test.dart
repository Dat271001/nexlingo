import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_dialogue_detail_screen.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationDialogueDetailBloc>()) {
      await getIt.unregister<PronunciationDialogueDetailBloc>();
    }
  });

  testWidgets('renders completed dialogue summary and weak-turn action', (
    tester,
  ) async {
    getIt.registerFactory<PronunciationDialogueDetailBloc>(
      () => PronunciationDialogueDetailBloc(
        repository: const _DialogueRepository(detail: _completedDetail),
      ),
    );
    final router = GoRouter(
      initialLocation: '/dialogues/dialogue-1',
      routes: <RouteBase>[
        GoRoute(
          path: '/dialogues/:dialogueId',
          builder: (_, state) => PronunciationDialogueDetailScreen(
            dialogueId: state.pathParameters['dialogueId']!,
          ),
        ),
        GoRoute(
          path:
              '/practice/pronunciation/dialogues/:dialogueId/turns/:turnId/practice',
          builder: (_, state) => Scaffold(
            body: Text('Practice ${state.pathParameters['turnId']}'),
          ),
        ),
        GoRoute(
          path: '/practice/pronunciation/dialogues',
          builder: (context, state) =>
              const Scaffold(body: Text('Dialogue list')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Hoàn thành hội thoại'), findsOneWidget);
    expect(find.text('84.0'), findsOneWidget);
    expect(find.text('Lượt mạnh nhất'), findsOneWidget);
    expect(find.text('Cần luyện thêm'), findsOneWidget);
    expect(find.textContaining('Good morning'), findsWidgets);
    expect(find.text('Luyện câu cần cải thiện'), findsOneWidget);

    await tester.ensureVisible(find.text('Luyện câu cần cải thiện'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luyện câu cần cải thiện'));
    await tester.pumpAndSettle();

    expect(find.text('Practice turn-2'), findsOneWidget);
  });
}

const _turn1 = PronunciationDialogueTurn(
  id: 'turn-1',
  orderIndex: 1,
  speakerKey: 'A',
  speakerDisplayName: 'Customer',
  targetText: 'Good morning. Can I have a coffee?',
  translation: 'Chào buổi sáng.',
  attemptCount: 1,
  bestScore: 92,
  bestClassification: 'CORRECT',
  isCompleted: true,
  totalTurnCount: 2,
);

const _turn2 = PronunciationDialogueTurn(
  id: 'turn-2',
  orderIndex: 2,
  speakerKey: 'B',
  speakerDisplayName: 'Barista',
  targetText: 'Would you like anything else?',
  translation: 'Bạn có muốn dùng thêm gì không?',
  attemptCount: 1,
  bestScore: 76,
  bestClassification: 'NEARLY_CORRECT',
  isCompleted: true,
  totalTurnCount: 2,
);

const _completedDetail = PronunciationDialogueDetail(
  id: 'dialogue-1',
  slug: 'at-the-coffee-shop',
  title: 'At the coffee shop',
  description: 'Practice ordering coffee.',
  topic: 'DAILY_LIFE',
  difficulty: 'BEGINNER',
  estimatedMinutes: 5,
  completedTurnCount: 2,
  totalTurnCount: 2,
  progressPercent: 100,
  isCompleted: true,
  completionSummary: PronunciationDialogueCompletionSummary(
    isCompleted: true,
    completedTurnCount: 2,
    totalTurnCount: 2,
    averageBestScore: 84,
    strongestTurns: <PronunciationDialogueCompletionTurn>[
      PronunciationDialogueCompletionTurn(
        turnId: 'turn-1',
        orderIndex: 1,
        targetText: 'Good morning. Can I have a coffee?',
        bestScore: 92,
        bestClassification: 'CORRECT',
      ),
    ],
    needsPracticeTurns: <PronunciationDialogueCompletionTurn>[
      PronunciationDialogueCompletionTurn(
        turnId: 'turn-2',
        orderIndex: 2,
        targetText: 'Would you like anything else?',
        bestScore: 76,
        bestClassification: 'NEARLY_CORRECT',
      ),
    ],
  ),
  turns: <PronunciationDialogueTurn>[_turn1, _turn2],
);

final class _DialogueRepository implements PronunciationDialogueRepository {
  const _DialogueRepository({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  Future<Result<PronunciationDialoguePage>> getDialogues(
    DialogueQuery query,
  ) async {
    return const Result<PronunciationDialoguePage>.success(
      PronunciationDialoguePage(
        items: <PronunciationDialogue>[],
        page: 1,
        pageSize: 20,
        total: 0,
      ),
    );
  }

  @override
  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  ) async {
    return Result<PronunciationDialogueDetail>.success(detail);
  }
}
