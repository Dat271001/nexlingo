import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_context.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart';

void main() {
  late FakeAttemptRepository repository;

  PronunciationAttemptAnalysisCoordinator buildCoordinator({
    Duration pollInterval = Duration.zero,
    int maxAttempts = 3,
  }) {
    return PronunciationAttemptAnalysisCoordinator(
      repository: repository,
      pollInterval: pollInterval,
      maxAttempts: maxAttempts,
    );
  }

  setUp(() {
    repository = FakeAttemptRepository();
  });

  test('polls until a completed detail maps to an assessment result', () async {
    repository.responses.addAll(<Future<Result<PronunciationAttemptDetail>>>[
      Future<Result<PronunciationAttemptDetail>>.value(
        Result<PronunciationAttemptDetail>.success(_detail()),
      ),
      Future<Result<PronunciationAttemptDetail>>.value(
        Result<PronunciationAttemptDetail>.success(
          _detail(status: PronunciationAttemptStatus.completed),
        ),
      ),
    ]);

    final results = await buildCoordinator().watch(_initial()).toList();

    expect(repository.requestedAttemptIds, <String>['attempt-1', 'attempt-1']);
    expect(results, hasLength(1));
    expect(results.single.dataOrNull?.attemptId, 'attempt-1');
    expect(results.single.dataOrNull?.detailedFeedback, isNotNull);
  });

  test(
    'emits timeout after the bounded number of non-terminal polls',
    () async {
      repository.responses.addAll(
        List<Future<Result<PronunciationAttemptDetail>>>.generate(
          2,
          (_) => Future<Result<PronunciationAttemptDetail>>.value(
            Result<PronunciationAttemptDetail>.success(_detail()),
          ),
        ),
      );

      final results = await buildCoordinator(
        maxAttempts: 2,
      ).watch(_initial()).toList();

      expect(repository.requestedAttemptIds, <String>[
        'attempt-1',
        'attempt-1',
      ]);
      expect(results, hasLength(1));
      expect(results.single.failureOrNull?.code, AppErrorCode.timeout);
    },
  );

  test('emits timeout without polling when max attempts is zero', () async {
    final results = await buildCoordinator(
      maxAttempts: 0,
    ).watch(_initial()).toList().timeout(const Duration(milliseconds: 50));

    expect(repository.requestedAttemptIds, isEmpty);
    expect(results, hasLength(1));
    expect(results.single.failureOrNull?.code, AppErrorCode.timeout);
  });

  test('emits a repository failure without another polling request', () async {
    const failure = AppFailure(
      code: AppErrorCode.networkUnavailable,
      message: 'Network is unavailable.',
    );
    repository.responses.add(
      Future<Result<PronunciationAttemptDetail>>.value(
        const Result<PronunciationAttemptDetail>.failure(failure),
      ),
    );

    final results = await buildCoordinator().watch(_initial()).toList();

    expect(repository.requestedAttemptIds, <String>['attempt-1']);
    expect(results.single.failureOrNull, failure);
  });

  test(
    'treats a completed content mismatch as terminal without polling again',
    () async {
      repository.responses.add(
        Future<Result<PronunciationAttemptDetail>>.value(
          Result<PronunciationAttemptDetail>.success(
            _detail(
              status: PronunciationAttemptStatus.completed,
              detailedFeedback: const PronunciationDetailedFeedback(
                available: false,
                phonemeAssessment: PronunciationPhonemeAssessment(
                  available: false,
                  reason: 'CONTENT_MISMATCH',
                ),
              ),
            ),
          ),
        ),
      );

      final results = await buildCoordinator()
          .watch(_initialWithoutPhonemeEvidence())
          .toList();

      expect(repository.requestedAttemptIds, <String>['attempt-1']);
      expect(results, hasLength(1));
      expect(
        results.single.dataOrNull?.detailedFeedback?.phonemeAssessment?.reason,
        'CONTENT_MISMATCH',
      );
    },
  );

  test('rejects terminal details for a different attempt ID', () async {
    repository.responses.add(
      Future<Result<PronunciationAttemptDetail>>.value(
        Result<PronunciationAttemptDetail>.success(
          _detail(
            attemptId: 'other-attempt',
            status: PronunciationAttemptStatus.completed,
          ),
        ),
      ),
    );

    final results = await buildCoordinator().watch(_initial()).toList();

    expect(repository.requestedAttemptIds, <String>['attempt-1']);
    expect(results, hasLength(1));
    expect(results.single.failureOrNull?.code, AppErrorCode.validation);
  });

  test('stops polling when its stream subscription is cancelled', () async {
    repository.responses.add(
      Future<Result<PronunciationAttemptDetail>>.value(
        Result<PronunciationAttemptDetail>.success(_detail()),
      ),
    );
    final firstRequestStarted = Completer<void>();
    repository.requestStartSignals.add(firstRequestStarted);
    final subscription = buildCoordinator(
      pollInterval: const Duration(milliseconds: 20),
    ).watch(_initial()).listen((_) {});

    await firstRequestStarted.future;
    await subscription.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(repository.requestedAttemptIds, <String>['attempt-1']);
  });

  test('waits for each polling request before starting the next one', () async {
    final firstResponse = Completer<Result<PronunciationAttemptDetail>>();
    final firstRequestStarted = Completer<void>();
    final secondRequestStarted = Completer<void>();
    repository.requestStartSignals.addAll(<Completer<void>>[
      firstRequestStarted,
      secondRequestStarted,
    ]);
    repository.responses.add(firstResponse.future);
    repository.responses.add(
      Future<Result<PronunciationAttemptDetail>>.value(
        Result<PronunciationAttemptDetail>.success(
          _detail(status: PronunciationAttemptStatus.completed),
        ),
      ),
    );

    final results = buildCoordinator().watch(_initial()).toList();
    await firstRequestStarted.future;

    expect(repository.requestedAttemptIds, <String>['attempt-1']);
    firstResponse.complete(
      Result<PronunciationAttemptDetail>.success(_detail()),
    );
    await secondRequestStarted.future;

    expect(repository.requestedAttemptIds, <String>['attempt-1', 'attempt-1']);
    expect((await results).single.dataOrNull?.attemptId, 'attempt-1');
  });

  test(
    'preserves real phoneme evidence when a terminal fallback lacks it',
    () async {
      repository.responses.add(
        Future<Result<PronunciationAttemptDetail>>.value(
          Result<PronunciationAttemptDetail>.success(
            _detail(
              status: PronunciationAttemptStatus.completed,
              detailedFeedback: const PronunciationDetailedFeedback(
                available: false,
                phonemeAssessment: PronunciationPhonemeAssessment(
                  available: false,
                  reason: 'ANALYSIS_UNAVAILABLE',
                ),
              ),
            ),
          ),
        ),
      );

      final results = await buildCoordinator().watch(_initial()).toList();

      final feedback = results.single.dataOrNull?.detailedFeedback;
      expect(feedback?.phonemeAssessment?.available, isTrue);
      expect(feedback?.words.single.phonemes.single.symbol, 'h');
    },
  );

  test(
    'preserves the initial practice context on a completed update',
    () async {
      const context = PronunciationPracticeContext(
        mode: 'DIALOGUE_TURN',
        dialogueId: 'dialogue-1',
        turnId: 'turn-2',
      );
      repository.responses.add(
        Future<Result<PronunciationAttemptDetail>>.value(
          Result<PronunciationAttemptDetail>.success(
            _detail(status: PronunciationAttemptStatus.completed),
          ),
        ),
      );

      final results = await buildCoordinator()
          .watch(_initial(practiceContext: context))
          .toList();

      expect(results.single.dataOrNull?.practiceContext, same(context));
    },
  );
}

AssessmentResult _initial({PronunciationPracticeContext? practiceContext}) {
  return AssessmentResult(
    attemptId: 'attempt-1',
    targetText: 'Hello',
    model: _model,
    createdAt: _createdAt,
    practiceContext: practiceContext,
    detailedFeedback: const PronunciationDetailedFeedback(
      available: true,
      phonemeAssessment: PronunciationPhonemeAssessment(available: true),
      words: <PronunciationWordFeedback>[
        PronunciationWordFeedback(
          index: 0,
          text: 'Hello',
          phonemes: <PronunciationPhonemeFeedback>[
            PronunciationPhonemeFeedback(index: 0, symbol: 'h'),
          ],
        ),
      ],
    ),
  );
}

AssessmentResult _initialWithoutPhonemeEvidence() {
  return AssessmentResult(
    attemptId: 'attempt-1',
    targetText: 'Hello',
    model: _model,
    createdAt: _createdAt,
  );
}

PronunciationAttemptDetail _detail({
  String attemptId = 'attempt-1',
  PronunciationAttemptStatus status = PronunciationAttemptStatus.processing,
  PronunciationDetailedFeedback? detailedFeedback,
}) {
  return PronunciationAttemptDetail(
    attemptId: attemptId,
    targetText: 'Hello',
    status: status,
    model: _model,
    createdAt: _createdAt,
    detailedFeedback:
        detailedFeedback ??
        const PronunciationDetailedFeedback(
          available: true,
          phonemeAssessment: PronunciationPhonemeAssessment(available: true),
          words: <PronunciationWordFeedback>[
            PronunciationWordFeedback(
              index: 0,
              text: 'Hello',
              phonemes: <PronunciationPhonemeFeedback>[
                PronunciationPhonemeFeedback(index: 0, symbol: 'h'),
              ],
            ),
          ],
        ),
  );
}

const _model = AssessmentModel(
  name: 'test-model',
  version: '1',
  dataFreezeVersion: '1',
  scoreMappingVersion: '1',
);

final _createdAt = DateTime.utc(2026);

final class FakeAttemptRepository implements PronunciationAttemptRepository {
  final List<String> requestedAttemptIds = <String>[];
  final List<Future<Result<PronunciationAttemptDetail>>> responses =
      <Future<Result<PronunciationAttemptDetail>>>[];
  final List<Completer<void>> requestStartSignals = <Completer<void>>[];

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId) {
    requestedAttemptIds.add(attemptId);
    if (requestStartSignals.isNotEmpty) {
      requestStartSignals.removeAt(0).complete();
    }
    return responses.removeAt(0);
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) {
    throw UnimplementedError();
  }
}
