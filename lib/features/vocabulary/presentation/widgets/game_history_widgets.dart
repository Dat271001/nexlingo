import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_game_card.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class GameHistorySummary extends StatelessWidget {
  const GameHistorySummary({
    required this.loadedCount,
    this.totalCount,
    super.key,
  });
  final int loadedCount;
  final int? totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space5),
      child: NexLingoSummaryBand(
        child: Row(
          children: [
            const VocabularyGameIcon(),
            const SizedBox(width: AppSpacing.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MaterialLocalizations.of(
                      context,
                    ).formatDecimal(totalCount ?? loadedCount),
                    key: const Key('gameHistoryCount'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    totalCount == null
                        ? context.l10n.vocabHistoryLoadedResults
                        : context.l10n.vocabHistoryRecordedResults,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class GameHistoryItemCard extends StatelessWidget {
  const GameHistoryItemCard({required this.item, super.key});
  final MiniGameHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final date = item.playedAt?.toLocal();
    return _HistorySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              VocabularyGameIcon(type: item.gameType),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Text(
                  item.gameType == null
                      ? context.l10n.vocabGames
                      : vocabularyGameLabel(context, item.gameType!),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          if (item.score != null || item.xpEarned != null) ...[
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space4,
              runSpacing: AppSpacing.space2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (item.score case final score?)
                  Text(
                    context.l10n.vocabGameScore(score),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                if (item.xpEarned case final xp?)
                  Text(
                    context.l10n.vocabEarnedXp(xp),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
          if (item.topicName?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(item.topicName!, style: theme.textTheme.bodyMedium),
          ],
          if (date != null || item.durationSeconds != null) ...[
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space4,
              runSpacing: AppSpacing.space2,
              children: [
                if (date != null)
                  _HistoryDetail(
                    icon: Icons.schedule_rounded,
                    text:
                        '${localizations.formatMediumDate(date)} · ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
                  ),
                if (item.durationSeconds case final seconds?)
                  _HistoryDetail(
                    icon: Icons.timer_outlined,
                    text: context.l10n.vocabSeconds(seconds),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

final class _HistoryDetail extends StatelessWidget {
  const _HistoryDetail({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: Icon(
          icon,
          size: AppMetrics.iconSmall,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(width: AppSpacing.space1),
      Flexible(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

final class GameHistorySkeleton extends StatelessWidget {
  const GameHistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    label: context.l10n.loadingLabel,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const NexLingoSummaryBand(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: AppSpacing.space8, width: AppSpacing.space16),
              SizedBox(height: AppSpacing.space3),
              SkeletonLine(fraction: .6),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space5),
        for (var i = 0; i < 3; i++)
          const _HistorySurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkeletonBox(
                      width: AppMetrics.touchTarget,
                      height: AppMetrics.touchTarget,
                    ),
                    SizedBox(width: AppSpacing.space3),
                    Expanded(child: SkeletonLine(fraction: .8)),
                  ],
                ),
                SizedBox(height: AppSpacing.space3),
                SkeletonLine(fraction: .4),
                SizedBox(height: AppSpacing.space3),
                SkeletonLine(fraction: .7),
              ],
            ),
          ),
      ],
    ),
  );
}

final class _HistorySurface extends StatelessWidget {
  const _HistorySurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
    child: NexLingoCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: child,
      ),
    ),
  );
}
