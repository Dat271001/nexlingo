import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class IpaMasterySummaryCard extends StatelessWidget {
  const IpaMasterySummaryCard({required this.summary, super.key});
  final IpaMasterySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final l = context.l10n;
    final percent = summary.overallMasteryPercent;
    final total = summary.totalPhonemes;
    final items = [
      if (summary.masteredCount case final count?)
        (label: l.ipaMasteryMastered, count: count, color: colors.success),
      if (summary.learningCount case final count?)
        (label: l.ipaMasteryLearning, count: count, color: colors.link),
      if (summary.needsPracticeCount case final count?)
        (label: l.ipaMasteryNeedsPractice, count: count, color: colors.warning),
      if (summary.unlearnedCount case final count?)
        (label: l.ipaMasteryUnlearned, count: count, color: colors.muted),
    ];
    if (percent == null && total == null && items.isEmpty) {
      return const SizedBox.shrink();
    }
    return NexLingoCard(
      key: const Key('ipaMasterySummaryCard'),
      level: NexLingoCardLevel.featured,
      color: colors.primarySubtle,
      border: BorderSide(color: colors.selectedBorder.withValues(alpha: .6)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.ipaMasteryOverview,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                const LearningArt(
                  LearningArtwork.pronunciation,
                  size: AppSpacing.space12,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space4),
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked = MediaQuery.textScalerOf(context).scale(32) > 40;
                final width = stacked || percent == null || total == null
                    ? constraints.maxWidth
                    : (constraints.maxWidth - AppSpacing.space4) / 2;
                return Wrap(
                  spacing: AppSpacing.space4,
                  runSpacing: AppSpacing.space4,
                  children: [
                    if (percent != null)
                      SizedBox(
                        width: width,
                        child: _SummaryValue(
                          label: l.ipaMasteryOverallPercent,
                          value: '${_number(percent)}%',
                          prominent: true,
                        ),
                      ),
                    if (total != null)
                      SizedBox(
                        width: width,
                        child: _SummaryValue(
                          label: l.ipaMasteryTotalPhonemes,
                          value: '$total',
                        ),
                      ),
                  ],
                );
              },
            ),
            if (percent != null &&
                percent.isFinite &&
                percent >= 0 &&
                percent <= 100) ...[
              const SizedBox(height: AppSpacing.space4),
              LinearProgressIndicator(
                key: const Key('ipaMasteryOverallProgress'),
                value: percent / 100,
                minHeight: AppSpacing.space2,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                color: colors.link,
                backgroundColor: colors.progressSoft,
                semanticsLabel: l.ipaMasteryOverallPercent,
              ),
            ],
            if (items.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.space4),
                child: Divider(height: 1),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      constraints.maxWidth >= 260 &&
                          MediaQuery.textScalerOf(context).scale(12) <= 18
                      ? 2
                      : 1;
                  return Wrap(
                    spacing: AppSpacing.space6,
                    runSpacing: AppSpacing.space4,
                    children: [
                      for (final item in items)
                        SizedBox(
                          width:
                              (constraints.maxWidth -
                                  AppSpacing.space6 * (columns - 1)) /
                              columns,
                          child: Row(
                            children: [
                              ExcludeSemantics(
                                child: Icon(
                                  Icons.circle,
                                  size: AppSpacing.space2,
                                  color: item.color,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.space2),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.space2),
                              Text(
                                '${item.count}',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: item.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.label,
    required this.value,
    this.prominent = false,
  });
  final String label, value;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.displayLarge?.copyWith(
            color: prominent
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

final class IpaMasterySkeleton extends StatelessWidget {
  const IpaMasterySkeleton({super.key});

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    label: context.l10n.ipaMasteryTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NexLingoCard(
          level: NexLingoCardLevel.featured,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Expanded(child: SkeletonLine(fraction: .7)),
                    SizedBox(width: 16),
                    SkeletonBox(height: 48, width: 48),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked =
                        MediaQuery.textScalerOf(context).scale(32) > 40;
                    final width = stacked
                        ? constraints.maxWidth
                        : (constraints.maxWidth - AppSpacing.space4) / 2;
                    final style = Theme.of(context).textTheme.displayLarge!;
                    final height =
                        MediaQuery.textScalerOf(
                              context,
                            ).scale(style.fontSize!) *
                            style.height! +
                        AppSpacing.space4;
                    return Wrap(
                      spacing: AppSpacing.space4,
                      runSpacing: AppSpacing.space4,
                      children: [
                        for (var i = 0; i < 2; i++)
                          SizedBox(
                            width: width,
                            child: SkeletonBox(height: height),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                const SkeletonBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        constraints.maxWidth >= 260 &&
                            MediaQuery.textScalerOf(context).scale(12) <= 18
                        ? 2
                        : 1;
                    return Wrap(
                      spacing: AppSpacing.space6,
                      runSpacing: AppSpacing.space4,
                      children: [
                        for (var i = 0; i < 4; i++)
                          SizedBox(
                            width:
                                (constraints.maxWidth -
                                    AppSpacing.space6 * (columns - 1)) /
                                columns,
                            child: const Row(
                              children: [
                                Expanded(child: SkeletonLine(fraction: .8)),
                                SizedBox(width: 8),
                                SkeletonBox(height: 28, width: 20),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonLine(fraction: .45),
        for (var i = 0; i < 3; i++) ...[
          const SizedBox(height: 12),
          const NexLingoCard(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      SkeletonBox(height: 48, width: 48),
                      SizedBox(width: 12),
                      Expanded(child: SkeletonLine(fraction: .75)),
                    ],
                  ),
                  SizedBox(height: 12),
                  SkeletonLine(fraction: .8),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

String _number(num value) => value == value.truncateToDouble()
    ? value.toStringAsFixed(0)
    : value.toString();
