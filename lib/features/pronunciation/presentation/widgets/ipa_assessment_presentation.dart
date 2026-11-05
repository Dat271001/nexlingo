import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';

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
    _ => switch (_normalize(level)) {
      'EXCELLENT' || 'GOOD' || 'MASTERED' => colors.success,
      'FAIR' || 'NEEDS_PRACTICE' || 'NEEDS_IMPROVEMENT' => colors.warning,
      'POOR' => Theme.of(context).colorScheme.error,
      'LEARNING' => colors.info,
      _ => colors.muted,
    },
  };
}
