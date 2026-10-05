import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

/// Replaces the completed study surface without adding a route back to its cards.
final class FlashcardResultPage extends StatelessWidget {
  const FlashcardResultPage({
    required this.count,
    required this.review,
    required this.audio,
    required this.onAgain,
    this.xp,
    super.key,
  });

  final int count;
  final int? xp;
  final bool review;
  final VocabularyAudioCubit audio;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return VocabularySessionFrame(
      title: l.vocabResultTitle,
      active: false,
      pending: false,
      audio: audio,
      useBackButton: review,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.space4),
          const Center(
            child: NexLingoMascot(
              key: Key('vocabResultMascot'),
              state: NexLingoMascotState.celebrating,
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          Semantics(
            header: true,
            child: Text(
              review ? l.vocabReviewBatchComplete : l.vocabSessionComplete,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            l.vocabSessionEncouragement,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.space6),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ResultMetric(
                    icon: Icons.style_outlined,
                    value: '$count',
                    label: l.vocabWordColumn,
                    semanticLabel: l.vocabReviewedCount(count),
                    color: colors.primary,
                  ),
                ),
                if (xp case final earned?) ...[
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: _ResultMetric(
                      icon: Icons.bolt_rounded,
                      value: l.vocabEarnedXp(earned),
                      label: l.vocabXpEarned,
                      color: context.appColors.success,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          FilledButton.icon(
            key: const Key('vocabSessionBack'),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.learning);
              }
            },
            icon: const Icon(Icons.check_rounded),
            label: Text(l.vocabDone),
          ),
          if (!review) ...[
            const SizedBox(height: AppSpacing.space3),
            OutlinedButton.icon(
              key: const Key('vocabSessionAgain'),
              onPressed: onAgain,
              icon: const Icon(Icons.replay_rounded),
              label: Text(l.vocabStudyAgain),
            ),
          ],
        ],
      ),
    );
  }
}

final class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final String value, label;
  final String? semanticLabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      label: semanticLabel ?? '$value, $label',
      excludeSemantics: true,
      child: NexLingoCard(
        borderRadius: BorderRadius.circular(AppRadius.small),
        color: Color.alphaBlend(color.withValues(alpha: .06), colors.surface),
        border: BorderSide(color: color.withValues(alpha: .16)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: AppMetrics.icon),
              const SizedBox(height: AppSpacing.space3),
              Text(
                value,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(color: color),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
