import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../../domain/entities/speaking_report_summary.dart';

final class SpeakingHistoryCard extends StatelessWidget {
  const SpeakingHistoryCard({
    required this.report,
    required this.onTap,
    super.key,
  });
  final SpeakingReportSummary report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final titles = locale.languageCode == 'vi'
        ? [report.scenarioTitleVi, report.scenarioTitleEn]
        : [report.scenarioTitleEn, report.scenarioTitleVi];
    final title =
        titles
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .firstOrNull ??
        l.speakingTitle;
    final date = DateTime.tryParse(report.endedAt ?? report.startedAt ?? '');
    return NexLingoCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: AppMetrics.iconSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (report.cefrLevel?.trim().isNotEmpty == true)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space2,
                          vertical: AppSpacing.space1,
                        ),
                        child: Text(
                          report.cefrLevel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                  if (date != null)
                    Text(
                      DateFormat.yMMMd(
                        locale.toLanguageTag(),
                      ).add_Hm().format(date),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space4,
                runSpacing: AppSpacing.space2,
                children: [
                  for (final score in [
                    (l.speakingHistoryTask, report.taskCompletionScore),
                    (l.speakingHistoryFluency, report.fluencyScore),
                    (l.speakingHistoryIntonation, report.intonationScore),
                  ])
                    if (score.$2 != null)
                      Text(
                        '${score.$1}  ${score.$2}',
                        style: theme.textTheme.bodyMedium,
                      ),
                  if (report.xpEarned != null)
                    Text(
                      '${report.xpEarned} XP',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
