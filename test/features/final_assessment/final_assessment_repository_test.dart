import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/features/final_assessment/data/final_assessment_repository_impl.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

void main() {
  late Dio dio;
  late FakeDioAdapter adapter;
  late FinalAssessmentRepositoryImpl repo;
  late Map<String, dynamic> data;
  setUp(() {
    data = {
      'sessionId': 91,
      'questionId': 1,
      'questionType': 'MULTIPLE_CHOICE',
      'questionIndex': 1,
      'totalQuestions': 5,
      'content': {
        'question': 'Choose',
        'options': ['A', 'B'],
      },
    };
    adapter = FakeDioAdapter(
      responseData: (_) => {'success': true, 'data': data},
    );
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    repo = FinalAssessmentRepositoryImpl(dio);
  });
  tearDown(() => dio.close(force: true));
  test(
    'completion retains Bayesian evidence in a single existing request',
    () async {
      data = {
        'assessmentId': 8,
        'overallCefr': 'B1',
        'assessmentModel': 'BAYES_1PL_V1',
        'skills': [
          {'cefr': 'B1', 'score': 62, 'ability': 1100, 'posteriorSd': 42.5},
        ],
      };
      final result = (await repo.complete(91)).dataOrNull!;
      expect(result.assessmentId, 8);
      expect(result.assessmentModel, 'BAYES_1PL_V1');
      expect(result.overallCefr, 'B1');
      expect(result.skills.single.ability, 1100.0);
      expect(result.skills.single.posteriorSd, 42.5);
      expect(adapter.requests.single.path, '/api/v1/final-test/91/complete');
      expect(adapter.requests.single.method, 'POST');
    },
  );
  test('next roadmap sends only explicit optional overrides', () async {
    data = {'status': 'PENDING', 'retryAfterMs': 2500};
    await repo.generateRoadmap(
      8,
      options: const NextRoadmapOptions(
        targetCefr: 'B1',
        dailyStudyMinutes: 25,
        focusSkills: ['LISTENING'],
      ),
    );
    expect(adapter.requests.single.data, {
      'targetCefr': 'B1',
      'dailyStudyMinutes': 25,
      'focusSkills': ['LISTENING'],
    });
    expect(adapter.requests.single.queryParameters, isEmpty);
  });
  test(
    'skipped flags survive report mapping without fabricated levels',
    () async {
      data = {
        'id': 8,
        'status': 'READY',
        'skipped': true,
        'placementSkipped': true,
      };
      final report = (await repo.report(8)).dataOrNull!;
      expect(report.skipped, isTrue);
      expect(report.placementSkipped, isTrue);
      expect(report.cefrAfter, isNull);
    },
  );
  for (final code in [4000, 4001, 5104]) {
    test('definite next-roadmap rejection $code is not ambiguous', () async {
      dio.httpClientAdapter = FakeDioAdapter(
        responseData: (_) => {'success': false, 'code': code},
      );
      expect(
        (await repo.generateRoadmap(8)).failureOrNull!.cause,
        FinalAssessmentFailure.requestRejected,
      );
    });
  }
  test('late response from replaced account is discarded', () async {
    final tokens = TokenManager(FakeTokenStorage());
    repo = FinalAssessmentRepositoryImpl(dio, tokens);
    dio.httpClientAdapter = FakeDioAdapter(
      responseData: (_) {
        tokens.clear();
        return {
          'success': true,
          'data': {'eligible': true, 'roadmapVersion': 3},
        };
      },
    );
    expect((await repo.eligibility()).isFailure, isTrue);
  });
  test('declared already-generated business failure preserves 5103', () async {
    dio.httpClientAdapter = FakeDioAdapter(
      responseData: (_) => {'success': false, 'code': 5103},
    );
    expect(
      (await repo.generateRoadmap(8)).failureOrNull!.cause,
      FinalAssessmentFailure.alreadyGenerated,
    );
  });
  test('wrong report identity fails closed', () async {
    data = {'id': 9, 'status': 'READY', 'roadmapVersion': 3};
    expect((await repo.report(8)).isFailure, isTrue);
  });
  test('wrong session identity fails closed', () async {
    data['sessionId'] = 92;
    expect((await repo.nextQuestion(91)).isFailure, isTrue);
  });
  test('start parses question and GET recovery sends only sessionId', () async {
    expect((await repo.start()).dataOrNull!.id, 1);
    expect(adapter.requests.single.path, '/api/v1/final-test/start');
    await repo.nextQuestion(91);
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.queryParameters, {'sessionId': 91});
  });
  test(
    'text answer JSON matches Swagger and consumes nested nextQuestion',
    () async {
      data = {
        'sessionId': 91,
        'submittedQuestionId': 1,
        'nextQuestion': {...data, 'questionId': 2},
        'previousCorrectAnswer': 'secret',
        'previousAnswerCorrect': true,
        'previousExplanation': 'secret',
      };
      final response = await repo.submit(
        const PlacementAnswerSubmission(
          submissionId: 'uuid',
          sessionId: 91,
          questionId: 1,
          answer: 'A',
          timeSpentMs: 432,
        ),
      );
      expect(response.dataOrNull!.id, 2);
      expect(response.dataOrNull!.previousAnswerCorrect, isNull);
      expect(response.dataOrNull!.previousExplanation, isNull);
      expect(adapter.requests.single.data, {
        'sessionId': 91,
        'questionId': 1,
        'submissionId': 'uuid',
        'answerGiven': 'A',
        'timeSpentMs': 432,
      });
      expect(adapter.requests.single.queryParameters, isEmpty);
    },
  );
  test('final completed response does not require placementResult', () async {
    data = {'testCompleted': true, 'sessionId': 91};
    final response = await repo.nextQuestion(91);
    expect(response.isSuccess, isTrue);
    expect(response.dataOrNull!.isCompleted, isTrue);
    expect(response.dataOrNull!.result, isNull);
  });
  test('audio file is multipart with documented query identifiers', () async {
    final dir = Directory.systemTemp.createTempSync('final-test-audio-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/recording.wav')..writeAsBytesSync([0, 1, 2]);
    dio.httpClientAdapter = _DrainRequestAdapter(adapter);
    final result = await repo.submitAudio(
      PlacementPronunciationSubmission(
        submissionId: 'audio-uuid',
        sessionId: 91,
        questionId: 1,
        audio: RecordedAudio(
          filePath: file.path,
          duration: const Duration(seconds: 1),
          format: AudioFormat.standard(),
        ),
      ),
    );
    expect(result.isSuccess, isTrue);
    final request = adapter.requests.single;
    expect(request.path, '/api/v1/final-test/pronunciation/submit-answer');
    expect(request.queryParameters, {
      'sessionId': 91,
      'questionId': 1,
      'submissionId': 'audio-uuid',
    });
    expect((request.data as FormData).files.single.key, 'audioFile');
  });
  test('completion extracts assessment id not a placement result', () async {
    data = {'assessmentId': 8, 'overallCefr': 'A2'};
    expect((await repo.complete(91)).dataOrNull?.assessmentId, 8);
    expect(adapter.requests.single.path, '/api/v1/final-test/91/complete');
  });
  test('missing eligibility fails closed', () async {
    data = {'roadmapVersion': 3};
    expect((await repo.eligibility()).isFailure, isTrue);
  });
  test(
    'nullable and dynamic report fields survive without invented scores',
    () async {
      data = {
        'id': 8,
        'status': 'PENDING',
        'roadmapVersion': 3,
        'feedback': null,
        'skills': {
          'reading': {'cefr': 'A2'},
        },
        'weaknesses': null,
      };
      final result = (await repo.report(8)).dataOrNull!;
      expect(result.pending, isTrue);
      expect(result.cefrAfter, isNull);
      expect(result.weaknesses, isEmpty);
      expect(result.feedback, isNull);
    },
  );
  test(
    'generation optional request body omitted and retry interval retained',
    () async {
      data = {
        'status': 'PROCESSING',
        'ready': false,
        'attempts': 1,
        'retryAfterMs': 7000,
      };
      expect((await repo.generateRoadmap(8)).dataOrNull!.retryAfterMs, 7000);
      expect(adapter.requests.single.data, isNull);
    },
  );
  test('declared failure envelope is not accepted as success', () async {
    dio.httpClientAdapter = FakeDioAdapter(
      responseData: (_) => {'success': false, 'data': data},
    );
    expect((await repo.start()).isFailure, isTrue);
  });
}

final class _DrainRequestAdapter implements HttpClientAdapter {
  _DrainRequestAdapter(this.delegate);
  final FakeDioAdapter delegate;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    return delegate.fetch(options, null, cancelFuture);
  }

  @override
  void close({bool force = false}) => delegate.close(force: force);
}
