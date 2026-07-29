import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_state.dart';

void main() {
  group('PronunciationDialogueListBloc', () {
    blocTest<PronunciationDialogueListBloc, PronunciationDialogueListState>(
      'loads dialogue page',
      build: () => PronunciationDialogueListBloc(
        repository: const FakeDialogueRepository(page: dialoguePage),
      ),
      act: (bloc) => bloc.add(const PronunciationDialogueListStarted()),
      expect: () => <Object>[
        const PronunciationDialogueListState.loading(),
        const PronunciationDialogueListState.data(page: dialoguePage),
      ],
    );

    blocTest<PronunciationDialogueListBloc, PronunciationDialogueListState>(
      'emits failure',
      build: () => PronunciationDialogueListBloc(
        repository: const FakeDialogueRepository(failure: failure),
      ),
      act: (bloc) => bloc.add(const PronunciationDialogueListStarted()),
      expect: () => <Object>[
        const PronunciationDialogueListState.loading(),
        const PronunciationDialogueListState.failure(failure),
      ],
    );
  });

  group('PronunciationDialogueDetailBloc', () {
    blocTest<PronunciationDialogueDetailBloc, PronunciationDialogueDetailState>(
      'loads detail and records selected turn',
      build: () => PronunciationDialogueDetailBloc(
        repository: const FakeDialogueRepository(detail: dialogueDetail),
      ),
      act: (bloc) {
        bloc
          ..add(const PronunciationDialogueDetailStarted('dialogue-1'))
          ..add(const PronunciationDialogueTurnSelected('turn-1'));
      },
      expect: () => <Object>[
        const PronunciationDialogueDetailState.loading(),
        const PronunciationDialogueDetailState.data(
          detail: dialogueDetail,
          selectedTurnId: null,
        ),
        const PronunciationDialogueDetailState.data(
          detail: dialogueDetail,
          selectedTurnId: 'turn-1',
        ),
      ],
    );
  });
}

const failure = AppFailure(
  code: AppErrorCode.server,
  message: 'Backend unavailable',
);

const dialogue = PronunciationDialogue(
  id: 'dialogue-1',
  slug: 'at-the-coffee-shop',
  title: 'At the coffee shop',
  description: 'Practice ordering coffee.',
  topic: 'DAILY_LIFE',
  difficulty: 'BEGINNER',
  estimatedMinutes: 5,
  turnCount: 1,
  completedTurnCount: 0,
  progressPercent: 0,
  isCompleted: false,
);

const turn = PronunciationDialogueTurn(
  id: 'turn-1',
  orderIndex: 1,
  speakerKey: 'A',
  speakerDisplayName: 'Customer',
  targetText: 'Good morning. Can I have a coffee?',
  translation: 'Chào buổi sáng.',
  attemptCount: 0,
  isCompleted: false,
  totalTurnCount: 1,
);

const dialoguePage = PronunciationDialoguePage(
  items: <PronunciationDialogue>[dialogue],
  page: 1,
  pageSize: 20,
  total: 1,
);

const dialogueDetail = PronunciationDialogueDetail(
  id: 'dialogue-1',
  slug: 'at-the-coffee-shop',
  title: 'At the coffee shop',
  description: 'Practice ordering coffee.',
  topic: 'DAILY_LIFE',
  difficulty: 'BEGINNER',
  estimatedMinutes: 5,
  completedTurnCount: 0,
  totalTurnCount: 1,
  progressPercent: 0,
  isCompleted: false,
  turns: <PronunciationDialogueTurn>[turn],
);

final class FakeDialogueRepository implements PronunciationDialogueRepository {
  const FakeDialogueRepository({this.page, this.detail, this.failure});

  final PronunciationDialoguePage? page;
  final PronunciationDialogueDetail? detail;
  final AppFailure? failure;

  @override
  Future<Result<PronunciationDialoguePage>> getDialogues(
    DialogueQuery query,
  ) async {
    final failure = this.failure;
    if (failure != null) {
      return Result<PronunciationDialoguePage>.failure(failure);
    }
    return Result<PronunciationDialoguePage>.success(page!);
  }

  @override
  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  ) async {
    final failure = this.failure;
    if (failure != null) {
      return Result<PronunciationDialogueDetail>.failure(failure);
    }
    return Result<PronunciationDialogueDetail>.success(detail!);
  }
}
