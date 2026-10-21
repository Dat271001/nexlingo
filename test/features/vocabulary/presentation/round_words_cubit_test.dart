import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/word_round_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/round_words_cubit.dart';
import '../round_fixtures.dart';

void main() {
  test(
    'submission disabled until server canSubmit and available agree',
    () async {
      final repo = _Assignments();
      final cubit = RoundWordsCubit(repo, courseId: 3, assignmentId: 6);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.submit();
      expect(repo.submits, 0);
      repo.canSubmit = true;
      await cubit.load();
      expect(cubit.state.canSubmit, isTrue);
      repo.available = false;
      await cubit.load();
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.state.canPlay, isFalse);
      repo.available = true;
      repo.status = 'GRADED';
      await cubit.load();
      expect(cubit.state.canSubmit, isFalse);
    },
  );
  test(
    'submit single-flight and refresh; SUBMITTED may resubmit if server allows',
    () async {
      final repo = _Assignments()
        ..canSubmit = true
        ..pending = Completer();
      final cubit = RoundWordsCubit(repo, courseId: 3, assignmentId: 6);
      addTearDown(cubit.close);
      await cubit.load();
      final first = cubit.submit();
      await cubit.load();
      expect(cubit.state.submitting, isTrue);
      expect(repo.wordReads, 1);
      await cubit.submit();
      expect(repo.submits, 1);
      repo.status = 'SUBMITTED';
      repo.pending!.complete(
        Result.success(
          WordSubmission(id: 7, assignmentId: 6, status: 'SUBMITTED'),
        ),
      );
      await first;
      expect(cubit.state.submitted, 1);
      expect(cubit.state.canSubmit, isTrue);
      expect(repo.wordReads, 2);
    },
  );
  test(
    'server canSubmit enables submission without a local round ID',
    () async {
      final repo = _Assignments()..canSubmit = true;
      final cubit = RoundWordsCubit(repo, courseId: 3, assignmentId: 6);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canSubmit, isTrue);

      await cubit.submit();

      expect(repo.submits, 1);
      expect(repo.lastResultRefId, isNull);
    },
  );
  test(
    '9014 refresh preserves missing IDs for highlight; 9015 blocks stale UI',
    () async {
      final repo = _Assignments()..canSubmit = true;
      final cubit = RoundWordsCubit(repo, courseId: 3, assignmentId: 6);
      addTearDown(cubit.close);
      await cubit.load();
      repo.failure = const RoundFailureDetails(9014, missingVocabularyIds: [3]);
      await cubit.submit();
      expect(cubit.state.missing, {3});
      expect(repo.wordReads, 2);
      repo.failure = const RoundFailureDetails(9015);
      await cubit.submit();
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.state.canPlay, isFalse);
    },
  );
}

class _Assignments extends RoundFake {
  bool canSubmit = false, available = true;
  String? status;
  int submits = 0;
  int? lastResultRefId;
  RoundFailureDetails? failure;
  Completer<Result<WordSubmission>>? pending;
  @override
  Future<Result<RoundWordList>> assignmentWords(
    int courseId,
    int assignmentId,
  ) async {
    wordReads++;
    return Result.success(
      WordRoundMapper.words({
        ...wordsJson(),
        'assignment': {
          'assignmentId': assignmentId,
          'title': 'Practice daily life',
          'available': available,
          'canSubmit': canSubmit,
          'submissionStatus': status,
        },
      }),
    );
  }

  @override
  Future<Result<WordSubmission>> submitAssignment(
    int courseId,
    int assignmentId, [
    int? resultRefId,
  ]) async {
    submits++;
    lastResultRefId = resultRefId;
    if (failure != null) {
      return Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Rejected',
          cause: failure,
        ),
      );
    }
    return pending?.future ??
        Future.value(
          Result.success(
            WordSubmission(
              id: 7,
              assignmentId: assignmentId,
              status: 'SUBMITTED',
            ),
          ),
        );
  }
}
