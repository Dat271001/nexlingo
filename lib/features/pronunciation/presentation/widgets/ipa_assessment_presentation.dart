import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

// These are display aliases, not a closed backend enum or scoring thresholds.
String _normalize(String? value) => (value ?? '')
    .trim()
    .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]}_${m[2]}')
    .replaceAll(RegExp(r'[\s_-]+'), '_')
    .toUpperCase();

String _readable(String value) =>
    _normalize(value).replaceAll('_', ' ').toLowerCase();

String? ipaScoreLevelLabel(BuildContext context, String? value) {
  final l = context.l10n;
  return switch (_normalize(value)) {
    '' => null,
    'NONE' => l.ipaScoreNotRated,
    'EXCELLENT' => l.ipaScoreExcellent,
    'GOOD' => l.ipaScoreGood,
    'FAIR' => l.ipaScoreFair,
    'POOR' || 'NEEDS_IMPROVEMENT' => l.ipaScorePoor,
    'NEEDS_PRACTICE' => l.ipaMasteryNeedsPractice,
    'MASTERED' => l.ipaMasteryMastered,
    'LEARNING' => l.ipaMasteryLearning,
    'UNLEARNED' => l.ipaMasteryUnlearned,
    _ => l.ipaScoreOther(_readable(value!)),
  };
}

IconData ipaAssessmentIcon({String? level, String? errorType}) {
  return switch (_normalize(errorType)) {
    'NONE' || 'NO_ERROR' => Icons.check_rounded,
    'MISPRONUNCIATION' ||
    'OMISSION' ||
    'INSERTION' ||
    'SUBSTITUTION' => Icons.priority_high_rounded,
    _ => switch (_normalize(level)) {
      'EXCELLENT' || 'GOOD' || 'MASTERED' => Icons.check_rounded,
      'FAIR' ||
      'POOR' ||
      'NEEDS_PRACTICE' ||
      'NEEDS_IMPROVEMENT' => Icons.priority_high_rounded,
      'LEARNING' => Icons.trending_up_rounded,
      _ => Icons.remove_rounded,
    },
  };
}

String? ipaErrorTypeLabel(BuildContext context, String? value) {
  final l = context.l10n;
  return switch (_normalize(value)) {
    '' => null,
    'NONE' || 'NO_ERROR' => l.ipaErrorNone,
    'MISPRONUNCIATION' => l.ipaErrorMispronunciation,
    'OMISSION' => l.ipaErrorOmission,
    'INSERTION' => l.ipaErrorInsertion,
    'SUBSTITUTION' => l.ipaErrorSubstitution,
    _ => l.ipaErrorOther(_readable(value!)),
  };
}

Color ipaAssessmentColor(BuildContext context, {String? color, String? level}) {
  final colors =
      Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
  // Prefer the explicit backend color. Unrecognized colors may still use a
  // recognized level; neither an unknown code nor a numeric score implies failure.
  return switch (_normalize(color)) {
    'GREEN' => colors.success,
    'YELLOW' || 'ORANGE' => colors.warning,
    'BLUE' => colors.info,
    'RED' => Theme.of(context).colorScheme.error,
    'GRAY' || 'GREY' => colors.muted,
    _ => switch (_normalize(level)) {
      'EXCELLENT' || 'GOOD' || 'MASTERED' => colors.success,
      'FAIR' || 'NEEDS_PRACTICE' || 'NEEDS_IMPROVEMENT' => colors.warning,
      'POOR' => Theme.of(context).colorScheme.error,
      'LEARNING' => colors.info,
      _ => colors.muted,
    },
  };
}

int? ipaBackendErrorCode(AppFailure? failure) {
  return switch (failure?.cause) {
    IpaApiError(:final code, :final symbolicCode) =>
      code ?? _ipaCodeFromSymbolic(symbolicCode),
    IpaRateLimit(:final code) => code ?? 4029,
    _ => null,
  };
}

int? _ipaCodeFromSymbolic(String? symbolic) {
  return switch (_normalize(symbolic)) {
    'SPEAKING_AUDIO_NO_SPEECH' => 8112,
    'SPEAKING_AUDIO_UNSUPPORTED_FORMAT' || 'UNSUPPORTED_AUDIO_FORMAT' => 5010,
    'SPEAKING_AUDIO_EMPTY_OR_CORRUPTED' || 'AUDIO_EMPTY_OR_CORRUPTED' => 5012,
    'RATE_LIMIT_EXCEEDED' || 'TOO_MANY_REQUESTS' => 4029,
    'AI_QUOTA_EXCEEDED' || 'QUOTA_EXCEEDED' => 6001,
    'PRONUNCIATION_SERVICE_UNAVAILABLE' || 'AI_SERVICE_UNAVAILABLE' => 5013,
    'PHONEME_NOT_FOUND' => 9101,
    'PRACTICE_LOG_NOT_FOUND' => 9105,
    _ => null,
  };
}

bool isIpaQuotaExceeded(AppFailure? failure) =>
    ipaBackendErrorCode(failure) == 6001;

bool isIpaPracticeLogNotFound(AppFailure? failure) =>
    ipaBackendErrorCode(failure) == 9105;

bool isIpaPhonemeNotFound(AppFailure? failure) =>
    ipaBackendErrorCode(failure) == 9101;

String? ipaLocalizedApiFailureMessage(
  BuildContext context,
  AppFailure? failure,
) {
  final l = context.l10n;
  if (failure?.cause case IpaRateLimit(
    :final message,
    :final retryAfterSeconds,
  )) {
    final text = message?.trim().isNotEmpty == true
        ? message!
        : l.ipaRateLimited;
    return retryAfterSeconds == null
        ? text
        : '$text ${l.ipaRetryAfter(retryAfterSeconds)}';
  }
  return switch (ipaBackendErrorCode(failure)) {
    8112 => l.ipaErrorNoSpeech,
    5010 => l.ipaErrorUnsupportedAudioFormat,
    5012 => l.ipaErrorEmptyOrCorruptedAudio,
    4029 => l.ipaRateLimited,
    6001 => l.ipaErrorQuotaExceeded,
    5013 => l.ipaErrorServiceUnavailable,
    9101 => l.ipaErrorPhonemeNotFound,
    9105 => l.ipaErrorPracticeLogNotFound,
    _ => null,
  };
}

Future<void> showIpaQuotaUpgradeDialog(BuildContext context) async {
  final l = context.l10n;
  final result = await showNexLingoDialog(
    context: context,
    title: l.scenarioQuotaTitle,
    message: l.ipaErrorQuotaExceeded,
    icon: Icons.workspace_premium_outlined,
    primaryLabel: l.scenarioUpgrade,
    secondaryLabel: l.scenarioLater,
    dialogKey: const Key('ipaQuotaDialog'),
    primaryKey: const Key('ipaQuotaUpgradeButton'),
    secondaryKey: const Key('ipaQuotaLaterButton'),
  );
  if (context.mounted &&
      result == NexLingoDialogResult.primary &&
      GoRouter.maybeOf(context) != null) {
    await context.push(AppRoutes.premium);
  }
}
