import 'package:dio/dio.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';

AppFailure mapOnboardingFailure(Object error) {
  final mapped = ExceptionMapper.toFailure(error);
  if (error is! DioException || error.response?.data is! Map) return mapped;
  final data = error.response!.data as Map;
  final code = int.tryParse('${data['code'] ?? data['errorCode']}');
  final cause = switch (code) {
    4000 || 4001 => OnboardingFailure.invalidPayload,
    5012 => OnboardingFailure.invalidAudio,
    5013 => OnboardingFailure.pronunciationUnavailable,
    5016 => OnboardingFailure.questionMismatch,
    5017 => OnboardingFailure.incompleteTest,
    5018 => OnboardingFailure.roadmapGenerating,
    5019 => OnboardingFailure.roadmapFailed,
    5020 => OnboardingFailure.submissionConflict,
    5021 => OnboardingFailure.submissionProcessing,
    5022 => OnboardingFailure.goalRequired,
    5023 => OnboardingFailure.goalLocked,
    _ => null,
  };
  return cause == null
      ? mapped
      : AppFailure(code: mapped.code, message: mapped.message, cause: cause);
}
