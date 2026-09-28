import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';

final class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl({
    required OnboardingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final OnboardingRemoteDataSource _remoteDataSource;

  @override
  Future<Result<void>> retryRoadmap() =>
      _mapOnboardingCall(_remoteDataSource.retryRoadmap);

  @override
  Future<Result<OnboardingRoadmap>> getRoadmap() =>
      _mapOnboardingCall(() async {
        final dto = await _remoteDataSource.getRoadmap();
        return OnboardingRoadmap(
          cefrLevel: dto.cefrLevel,
          totalWeeks: dto.totalWeeks,
          milestones: [
            for (final milestone in dto.milestones)
              OnboardingMilestone(
                weekNumber: milestone.weekNumber,
                title: milestone.title,
                description: milestone.description,
                modules: [
                  for (final module in milestone.modules)
                    OnboardingRoadmapModule(
                      type: module.type,
                      title: module.title,
                      topicId: module.topicId,
                      itemCount: module.itemCount,
                      cefrLevel: module.cefrLevel,
                    ),
                ],
              ),
          ],
        );
      });

  @override
  Future<Result<void>> completeOnboarding() {
    return _mapOnboardingCall(_remoteDataSource.completeOnboarding);
  }

  @override
  Future<Result<PlacementResult>> completePlacementTest(int sessionId) {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.completePlacementTest(sessionId);
      return _mapPlacementResult(dto);
    });
  }

  @override
  Future<Result<PlacementQuestion>> getNextQuestion(int sessionId) {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.getNextQuestion(sessionId);
      return _mapPlacementQuestion(dto);
    });
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.getPlacementResult();
      return _mapPlacementResult(dto);
    });
  }

  @override
  Future<Result<OnboardingStatus>> getStatus() {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.getStatus();
      return _mapOnboardingStatus(dto);
    });
  }

  @override
  Future<Result<void>> saveSettings(OnboardingSettingsSubmission submission) {
    return _mapOnboardingCall(
      () => _remoteDataSource.saveSettings(
        OnboardingSettingsRequestDto(
          dailyGoalXp: submission.dailyGoalXp,
          reminderTime: submission.reminderTime,
        ),
      ),
    );
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.startPlacementTest();
      return _mapPlacementQuestion(dto);
    });
  }

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) {
    return _mapOnboardingCall(
      () => _remoteDataSource.submitGoalSurvey(
        GoalSurveyRequestDto(
          learningPurpose: submission.learningPurpose,
          focusSkills: submission.focusSkills,
          dailyStudyMinutes: submission.dailyStudyMinutes,
          preferredEnvironment: submission.preferredEnvironment,
          previousExperience: submission.previousExperience,
        ),
      ),
    );
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.submitPlacementAnswer(
        PlacementAnswerRequestDto(
          submissionId: submission.submissionId,
          sessionId: submission.sessionId,
          questionId: submission.questionId,
          answerGiven: submission.answer,
          timeSpentMs: submission.timeSpentMs,
        ),
      );
      return _mapPlacementQuestion(dto);
    });
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) {
    return _mapOnboardingCall(() async {
      final audioFile = File(submission.audio.filePath);
      final multipartFile = await MultipartFile.fromFile(
        submission.audio.filePath,
        filename: audioFile.uri.pathSegments.last,
        contentType: DioMediaType.parse(submission.audio.format.mimeType),
      );
      final dto = await _remoteDataSource.submitPronunciationAnswer(
        submissionId: submission.submissionId,
        sessionId: submission.sessionId,
        questionId: submission.questionId,
        audioFile: multipartFile,
      );
      return _mapPlacementQuestion(dto);
    });
  }
}

Future<Result<T>> _mapOnboardingCall<T>(Future<T> Function() action) async {
  try {
    return Result<T>.success(await action());
  } on OnboardingApiResponseContractException catch (error) {
    return Result<T>.failure(
      AppFailure(
        code: AppErrorCode.parsing,
        message: 'Response data could not be parsed',
        cause: error,
      ),
    );
  } catch (error) {
    return Result<T>.failure(ExceptionMapper.toFailure(error));
  }
}

OnboardingStatus _mapOnboardingStatus(OnboardingStatusResponseDto dto) {
  return OnboardingStatus(
    goalSurveyCompleted: dto.goalSurveyCompleted,
    placementTestCompleted: dto.placementTestCompleted,
    settingsCompleted: dto.settingsCompleted,
    onboardingCompleted: dto.onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(dto.nextStep),
    stepNumber: dto.stepNumber,
    totalSteps: dto.totalSteps,
    userName: dto.userName,
    placementCefrLevel: dto.placementCefrLevel,
    dailyGoalXp: dto.dailyGoalXp,
    roadmapGenerated: dto.roadmapGenerated ?? false,
    roadmapStatus: dto.roadmapStatus,
    roadmapRetryAfterMs: dto.roadmapRetryAfterMs,
    activePlacementSessionId: dto.activePlacementSessionId,
  );
}

PlacementQuestion _mapPlacementQuestion(PlacementQuestionResponseDto dto) {
  final resultDto = dto.placementResult ?? dto.nextQuestion?.placementResult;
  final result = resultDto == null ? null : _mapPlacementResult(resultDto);
  final isCompleted =
      dto.testCompleted == true ||
      _isCompletedSession(dto.sessionStatus) ||
      result != null;
  final question = isCompleted ? dto : dto.nextQuestion ?? dto;
  final sessionId = question.sessionId ?? dto.sessionId;
  if ((!isCompleted || result == null) &&
      (sessionId == null || sessionId <= 0)) {
    throw const OnboardingApiResponseContractException(
      'Placement question response omitted valid session identity',
    );
  }
  final questionId =
      question.questionId ?? (isCompleted ? dto.submittedQuestionId : null);
  if (!isCompleted && (questionId == null || questionId <= 0)) {
    throw const OnboardingApiResponseContractException(
      'Placement question response omitted question identity',
    );
  }
  final rawType = question.questionType ?? (isCompleted ? 'COMPLETED' : null);
  if (rawType == null) {
    throw const OnboardingApiResponseContractException(
      'Placement question response omitted question type',
    );
  }
  final contentJson = question.content;
  if (!isCompleted && contentJson == null) {
    throw const OnboardingApiResponseContractException(
      'Placement question response omitted question content',
    );
  }
  if (!isCompleted &&
      (question.questionIndex == null || question.totalQuestions == null)) {
    throw const OnboardingApiResponseContractException(
      'Placement question response omitted question progress',
    );
  }
  final content = _mapPlacementContent(
    contentJson ?? const <String, dynamic>{},
  );
  final progressTotal = isCompleted && result?.totalQuestions != null
      ? result!.totalQuestions!
      : question.totalQuestions ?? 0;
  final progressCurrent = isCompleted
      ? progressTotal
      : question.questionIndex ?? 0;
  return PlacementQuestion(
    sessionId: sessionId,
    id: questionId,
    type: placementQuestionTypeFromRaw(rawType),
    rawType: rawType,
    cefrLevel: question.cefrLevel,
    skill: question.skill,
    timeoutSeconds: question.timeoutSeconds,
    content: content,
    answers: _mapAnswers(contentJson ?? const <String, dynamic>{}),
    progress: PlacementProgress(current: progressCurrent, total: progressTotal),
    previousAnswerCorrect:
        dto.previousAnswerCorrect ?? question.previousAnswerCorrect,
    previousCorrectAnswer:
        dto.previousCorrectAnswer ?? question.previousCorrectAnswer,
    previousExplanation:
        dto.previousExplanation ?? question.previousExplanation,
    isCompleted: isCompleted,
    result: result,
  );
}

bool _isCompletedSession(String? sessionStatus) {
  return sessionStatus?.trim().toUpperCase() == 'COMPLETED';
}

PlacementQuestionContent _mapPlacementContent(Map<String, dynamic> content) {
  final question = _stringValue(content['question']);
  final instruction = _stringValue(content['instruction']);
  final word = _stringValue(content['word']);
  return PlacementQuestionContent(
    prompt: question ?? instruction ?? word ?? '',
    passage: _stringValue(content['passage']),
    audioUrl: _stringValue(content['audioUrl']),
    word: word,
    wordIndex: _intValue(content['wordIndex']),
    ipaTranscription: _stringValue(content['ipaTranscription']),
    instruction: instruction,
    audioGuideUrl: _stringValue(content['audioGuideUrl']),
    explanation: _stringValue(content['explanation']),
    raw: Map<String, dynamic>.unmodifiable(content),
  );
}

List<PlacementAnswer> _mapAnswers(Map<String, dynamic> content) {
  final options = content['options'];
  if (options is! List) {
    return const <PlacementAnswer>[];
  }
  return options.indexed
      .map((indexedOption) {
        final (index, option) = indexedOption;
        final value = option?.toString().trim() ?? '';
        return PlacementAnswer(
          id: index.toString(),
          label: _answerLabel(index),
          value: value,
        );
      })
      .where((answer) => answer.value.isNotEmpty)
      .toList(growable: false);
}

String _answerLabel(int index) {
  const labels = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  if (index >= 0 && index < labels.length) {
    return labels[index];
  }
  return (index + 1).toString();
}

String? _stringValue(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _intValue(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString().trim() ?? '');
}

PlacementResult _mapPlacementResult(PlacementResultResponseDto dto) {
  return PlacementResult(
    cefrLevel: dto.cefrLevel,
    totalQuestions: dto.totalQuestions,
    correctAnswers: dto.correctAnswers,
    vocabScore: dto.vocabScore,
    grammarScore: dto.grammarScore,
    readingScore: dto.readingScore,
    listeningScore: dto.listeningScore,
    pronunciationScore: dto.pronunciationScore,
    radarChartData: Map<String, int>.unmodifiable(
      dto.radarChartData ?? const <String, int>{},
    ),
    message: dto.message,
    cefrDescription: dto.cefrDescription,
    strengths: List<String>.unmodifiable(dto.strengths ?? const <String>[]),
    weaknesses: List<String>.unmodifiable(dto.weaknesses ?? const <String>[]),
    roadmapGenerated: dto.roadmapGenerated ?? false,
    suggestedModules: List<String>.unmodifiable(
      dto.suggestedModules ?? const <String>[],
    ),
    diagnosticTips: List<String>.unmodifiable(
      dto.diagnosticTips ?? const <String>[],
    ),
  );
}
