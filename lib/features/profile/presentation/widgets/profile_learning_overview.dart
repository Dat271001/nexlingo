import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import 'package:nexlingo/features/progress/presentation/progress_presentation.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import 'profile_ability_gauge.dart';

/// A compact read-only snapshot; evidence/history remain in Progress details.
final class ProfileLearningOverview extends StatelessWidget {
  const ProfileLearningOverview({
    required this.state,
    required this.onRetry,
    this.onPlacementRequired,
    super.key,
  });
  final LearningProgressState state;
  final VoidCallback onRetry;
  final VoidCallback? onPlacementRequired;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final profile = state.needsPlacement ? null : state.profile.data;
    final summary = state.needsPlacement ? null : state.summary.data;
    final failure = state.profile.failure ?? state.summary.failure;
    final loading = state.profile.loading || state.summary.loading;
    final skills =
        profile?.skills
            .where((skill) => skill.skill != LearnerSkillType.unknown)
            .toList() ??
        const <LearnerSkill>[];
    return AppErrorFeedback(
      message: failure != null && !state.needsPlacement
          ? l.vocabLoadError
          : null,
      errorIdentity: failure,
      child: Column(
        key: const Key('profileLearningOverview'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 20,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Text(
                  l.profileLearningTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (failure != null && !state.needsPlacement)
                IconButton(
                  key: const Key('profileLearningRetry'),
                  tooltip: l.vocabRetry,
                  onPressed: loading ? null : onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              if (profile != null || summary != null)
                IconButton(
                  key: const Key('profileSkillsDetails'),
                  tooltip: l.setupSkillOverview,
                  onPressed: () => context.push(AppRoutes.progressSkills),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          if (profile == null && summary == null && loading)
            const _LearningSkeleton()
          else if (state.needsPlacement ||
              (failure == null &&
                  profile?.cefr == null &&
                  skills.isEmpty &&
                  profile?.overallMastery == null &&
                  summary?.overallMastery == null &&
                  summary?.cefr == null))
            _Unassessed(
              placementRequired: state.needsPlacement,
              onPlacementRequired: onPlacementRequired,
            )
          else if (profile != null || summary != null) ...[
            MotionReveal(
              child: _AbilityCard(
                cefr: profile?.cefr ?? summary?.cefr,
                source: profile?.cefr != null
                    ? profile!.cefrSource
                    : LearnerEvidenceSource.unknown,
                assessedAt: profile?.cefr != null
                    ? profile!.cefrAssessedAt
                    : null,
                mastery: progressScore(
                  profile?.overallMastery ?? summary?.overallMastery,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _AbilityCard extends StatelessWidget {
  const _AbilityCard({
    this.cefr,
    this.assessedAt,
    required this.source,
    this.mastery,
  });
  final String? cefr;
  final DateTime? assessedAt;
  final LearnerEvidenceSource source;
  final double? mastery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final sourceLabel = switch (source) {
      LearnerEvidenceSource.placement => l.progressPlacementSource,
      LearnerEvidenceSource.practice => l.progressPracticeSource,
      LearnerEvidenceSource.unknown => null,
    };
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mastery != null)
          _AssessmentFact(
            icon: Icons.workspace_premium_outlined,
            label: l.profileAbilityScore,
            value: '${progressNumber(context, mastery!)} / 100',
            valueKey: const Key('profileMastery'),
            prominent: true,
          ),
        if (mastery != null && assessedAt != null) ...[
          const SizedBox(height: AppSpacing.space3),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.space3),
        ],
        if (assessedAt != null)
          _AssessmentFact(
            icon: Icons.calendar_month_outlined,
            label: l.profileAssessedOn,
            value: DateFormat(
              'dd/MM/yyyy',
              Localizations.localeOf(context).toLanguageTag(),
            ).format(assessedAt!),
          ),
        if (sourceLabel != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(sourceLabel, style: theme.textTheme.bodySmall),
        ],
      ],
    );
    return LayoutBuilder(
      key: const Key('profileAbilityCard'),
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(14) > 20;
        final gauge = ProfileAbilityGauge(cefr: cefr, mastery: mastery);
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: SizedBox(width: 220, child: gauge)),
              const SizedBox(height: AppSpacing.space3),
              details,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: gauge),
            const SizedBox(width: AppSpacing.space4),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(left: AppSpacing.space4),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: details,
              ),
            ),
          ],
        );
      },
    );
  }
}

final class _AssessmentFact extends StatelessWidget {
  const _AssessmentFact({
    required this.icon,
    required this.label,
    required this.value,
    this.valueKey,
    this.prominent = false,
  });
  final IconData icon;
  final String label, value;
  final Key? valueKey;
  final bool prominent;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.space2),
            Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
          ],
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          value,
          key: valueKey,
          style: prominent
              ? theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                )
              : theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

final class _Unassessed extends StatelessWidget {
  const _Unassessed({
    required this.placementRequired,
    this.onPlacementRequired,
  });
  final bool placementRequired;
  final VoidCallback? onPlacementRequired;
  @override
  Widget build(BuildContext context) => NexLingoCard(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.progressNoData,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            placementRequired
                ? context.l10n.progressPlacementRequired
                : context.l10n.profileUnassessedBody,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.space3),
          TextButton(
            key: const Key('profileAssessmentAction'),
            onPressed: placementRequired
                ? onPlacementRequired
                : () => context.push(AppRoutes.practice),
            child: Text(
              placementRequired
                  ? context.l10n.profilePlacementAction
                  : context.l10n.practiceTab,
            ),
          ),
        ],
      ),
    ),
  );
}

final class _LearningSkeleton extends StatelessWidget {
  const _LearningSkeleton();
  @override
  Widget build(BuildContext context) => const NexLingoSkeleton(
    key: Key('profileLearningSkeleton'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBox(height: 150),
        SizedBox(height: AppSpacing.space5),
        SkeletonLine(fraction: .6),
        SizedBox(height: AppSpacing.space2),
        SkeletonLine(fraction: .8),
      ],
    ),
  );
}
