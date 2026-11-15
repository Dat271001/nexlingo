import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

String? roadmapUnlockMessage(
  AppLocalizations l,
  RoadmapUnlockCondition? condition,
) {
  final prerequisite = condition?.prerequisiteWeek;
  if (condition?.reasonCode != 'PREVIOUS_WEEK_REQUIRED' ||
      prerequisite == null ||
      prerequisite <= 0) {
    return null;
  }
  return l.roadmapPreviousStageRequired(prerequisite);
}
