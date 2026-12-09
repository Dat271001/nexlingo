import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/final_assessment/data/final_test_complete_dto.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_failure_mapper.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';

/// Uses the authenticated Dio, including the app's no-automatic-POST-replay policy.
final class FinalAssessmentRepositoryImpl implements FinalAssessmentRepository {
  const FinalAssessmentRepositoryImpl(this._dio, [this._tokens]);
  final Dio _dio;
  final TokenManager? _tokens;
  static const _base = '/api/v1/final-test';

  Future<Result<T>> _call<T>(Future<T> Function() action) async {
    final revision = _tokens?.sessionRevision;
    try {
      final value = await action();
      if (revision != _tokens?.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed',
          ),
        );
      }
      return Result.success(value);
    } on FormatException {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Invalid assessment response',
          cause: FinalAssessmentFailure.invalidContract,
        ),
      );
    } on Object catch (error) {
      if (error is DioException && error.response?.data is Map) {
        final data = error.response!.data as Map;
        final code = '${data['code'] ?? data['errorCode']}';
        if (const {'4000', '4001', '5104'}.contains(code)) {
          return const Result.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'Roadmap request was rejected',
              cause: FinalAssessmentFailure.requestRejected,
            ),
          );
        }
        if ('${data['code'] ?? data['errorCode']}' == '5103') {
          return const Result.failure(
            AppFailure(
              code: AppErrorCode.unknown,
              message: 'Roadmap already generated',
              cause: FinalAssessmentFailure.alreadyGenerated,
            ),
          );
        }
      }
      return Result.failure(mapOnboardingFailure(error));
    }
  }

  Object _data(Response<dynamic> response) {
    final body = response.data;
    if (body is Map && body['success'] == false) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
    if (body is! Map || body['success'] != true || body['data'] == null) {
      throw const FormatException('Invalid assessment envelope');
    }
    return body['data'] as Object;
  }

  Map<String, dynamic> _map(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Expected object');
    }
    return value;
  }

  int? _id(Object? value) => value is int && value > 0 ? value : null;
  String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
  List<String> _strings(Object? value) => value is List
      ? List.unmodifiable(
          value.whereType<String>().where((s) => s.trim().isNotEmpty),
        )
      : const [];

  PlacementQuestion _question(Object value, {int? sessionId}) {
    final json = {..._map(value)};
    if (json['sessionId'] == null && sessionId != null) {
      json['sessionId'] = sessionId;
    }
    final question = mapPlacementQuestion(
      PlacementQuestionResponseDto.fromJson(json),
      requiresPlacementResult: false,
      includeAnswerFeedback: false,
    );
    if (sessionId != null && question.sessionId != sessionId) {
      throw const FormatException('Mismatched assessment session');
    }
    return question;
  }

  @override
  Future<Result<FinalEligibility>> eligibility() => _call(() async {
    final json = _map(_data(await _dio.get<dynamic>('$_base/eligibility')));
    if (json['eligible'] is! bool) {
      throw const FormatException('Missing eligible');
    }
    return FinalEligibility(
      eligible: json['eligible'] as bool,
      reason: _text(json['reason']),
      roadmapVersion: _id(json['roadmapVersion']),
      activeSessionId: _id(json['activeSessionId']),
      latestReportId: _id(json['latestReportId']),
    );
  });
  @override
  Future<Result<PlacementQuestion>> start() => _call(
    () async => _question(_data(await _dio.post<dynamic>('$_base/start'))),
  );
  @override
  Future<Result<PlacementQuestion>> nextQuestion(int sessionId) => _call(
    () async => _question(
      _data(
        await _dio.get<dynamic>(
          '$_base/next-question',
          queryParameters: {'sessionId': sessionId},
        ),
      ),
      sessionId: sessionId,
    ),
  );
  @override
  Future<Result<PlacementQuestion>> submit(PlacementAnswerSubmission answer) =>
      _call(
        () async => _question(
          _data(
            await _dio.post<dynamic>(
              '$_base/submit-answer',
              data: {
                'sessionId': answer.sessionId,
                'questionId': answer.questionId,
                'submissionId': answer.submissionId,
                'answerGiven': answer.answer,
                if (answer.timeSpentMs != null)
                  'timeSpentMs': answer.timeSpentMs,
              },
            ),
          ),
          sessionId: answer.sessionId,
        ),
      );
  @override
  Future<Result<PlacementQuestion>> submitAudio(
    PlacementPronunciationSubmission answer,
  ) => _call(() async {
    final revision = _tokens?.sessionRevision;
    final file = await MultipartFile.fromFile(
      answer.audio.filePath,
      contentType: DioMediaType.parse(answer.audio.format.mimeType),
    );
    return _question(
      _data(
        await _dio.post<dynamic>(
          '$_base/pronunciation/submit-answer',
          options: revision == null
              ? null
              : Options(extra: {RequestExtraKeys.sessionRevision: revision}),
          queryParameters: {
            'sessionId': answer.sessionId,
            'questionId': answer.questionId,
            'submissionId': answer.submissionId,
          },
          data: FormData.fromMap({'audioFile': file}),
        ),
      ),
      sessionId: answer.sessionId,
    );
  });
  @override
  Future<Result<FinalAssessmentCompletion>> complete(int sessionId) =>
      _call(() async {
        final json = _map(
          _data(await _dio.post<dynamic>('$_base/$sessionId/complete')),
        );
        return FinalTestCompleteResponseDto.fromJson(json).toDomain();
      });
  FinalReport _report(Object? value) {
    final json = _map(value);
    return FinalReport(
      id: _id(json['id']) ?? (throw const FormatException('Missing report id')),
      status: _text(json['status']) ?? '',
      roadmapVersion: _id(json['roadmapVersion']),
      nextRoadmapVersion: _id(json['nextRoadmapVersion']),
      cefrBefore: _text(json['cefrBefore']),
      cefrAfter: _text(json['cefrAfter']),
      skills: json['skills'],
      overview: json['overview'],
      feedback: json['feedback'],
      recommendation: json['recommendation'],
      strengths: _strings(json['strengths']),
      weaknesses: _strings(json['weaknesses']),
      skipped: json['skipped'] == true,
      placementSkipped: json['placementSkipped'] == true,
    );
  }

  @override
  Future<Result<FinalReport>> report(int id) => _call(() async {
    final report = _report(
      _data(await _dio.get<dynamic>('$_base/reports/$id')),
    );
    if (report.id != id) {
      throw const FormatException('Mismatched assessment report');
    }
    return report;
  });
  @override
  Future<Result<List<FinalReport>>> reports() => _call(() async {
    final data = _data(await _dio.get<dynamic>('$_base/reports'));
    if (data is! List) throw const FormatException('Expected report list');
    return data.map(_report).toList(growable: false);
  });
  @override
  Future<Result<RoadmapGenerationStatus>> generateRoadmap(
    int reportId, {
    NextRoadmapOptions? options,
  }) => _call(() async {
    final json = _map(
      _data(
        await _dio.post<dynamic>(
          '$_base/reports/$reportId/next-roadmap',
          data: options == null
              ? null
              : {
                  if (options.targetCefr != null)
                    'targetCefr': options.targetCefr,
                  if (options.dailyStudyMinutes != null)
                    'dailyStudyMinutes': options.dailyStudyMinutes,
                  if (options.focusSkills.isNotEmpty)
                    'focusSkills': options.focusSkills,
                },
        ),
      ),
    );
    return RoadmapGenerationStatus(
      kind: json['ready'] == true
          ? RoadmapGenerationKind.ready
          : switch (json['status']) {
              'PENDING' => RoadmapGenerationKind.pending,
              'PROCESSING' || 'GENERATING' => RoadmapGenerationKind.processing,
              'FAILED' => RoadmapGenerationKind.failed,
              _ => RoadmapGenerationKind.unknown,
            },
      retryAfterMs: json['retryAfterMs'] is int
          ? json['retryAfterMs'] as int
          : null,
    );
  });
}
