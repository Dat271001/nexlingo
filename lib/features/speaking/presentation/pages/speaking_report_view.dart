import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../widgets/speaking_error_feedback.dart';
import '../widgets/speaking_evaluation_pending.dart';

final class SpeakingReportView extends StatelessWidget {
  const SpeakingReportView({
    required this.session,
    required this.onRefresh,
    this.onRetry,
    this.onRetryEnd,
    this.refreshing = false,
    this.ending = false,
    this.pollingPaused = false,
    this.failureMessage,
    super.key,
  });
  final SpeakingSession session;
  final Future<void> Function() onRefresh;
  final VoidCallback? onRetry, onRetryEnd;
  final bool refreshing, ending, pollingPaused;
  final String? failureMessage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final complete = session.hasGeneratedReport;
    if (!complete) {
      return SpeakingEvaluationPending(
        onRefresh: onRefresh,
        onRetry: onRetry ?? onRetryEnd,
        failed:
            session.status == SpeakingSessionStatus.evaluationFailed ||
            (session.status != SpeakingSessionStatus.evaluating && !ending),
        ending: ending,
        pollingPaused: pollingPaused,
        refreshing: refreshing,
        failureMessage: failureMessage,
      );
    }
    final evaluation = session.evaluation;
    final feedback = evaluation?.generalFeedback;
    final theme = Theme.of(context);
    final cards = <Widget>[
      if (session.hasReport) ...[
        _ScoreRow(
          children: [
            _ScoreCard(
              key: const Key('speakingTaskScore'),
              icon: Icons.flag_outlined,
              label: l.speakingTaskScore,
              value: session.taskCompletionScore,
              suffix: '/100',
            ),
            _ScoreCard(
              key: const Key('speakingXp'),
              icon: Icons.star_outline_rounded,
              label: l.speakingXp,
              value: session.xpEarned,
              color: theme.colorScheme.tertiary,
            ),
          ],
        ),
        _ScoreRow(
          children: [
            _ScoreCard(
              key: const Key('speakingFluencyScore'),
              icon: Icons.graphic_eq_rounded,
              label: l.speakingFluencyScore,
              value: session.fluencyScore,
            ),
            _ScoreCard(
              key: const Key('speakingIntonationScore'),
              icon: Icons.multitrack_audio_rounded,
              label: l.speakingIntonationScore,
              value: session.intonationScore,
            ),
          ],
        ),
        for (final criterion
            in evaluation?.criteria ?? const <SpeakingCriterion>[])
          _ReportCard(
            icon: criterion.achieved == true
                ? Icons.check_circle_outline
                : Icons.radio_button_unchecked,
            title: criterion.goal ?? l.speakingNotAssessed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (criterion.explanation?.isNotEmpty == true)
                  Text(criterion.explanation!),
                if (criterion.evidence?.isNotEmpty == true) ...[
                  const Divider(height: AppSpacing.space6),
                  Text(
                    criterion.evidence!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (feedback?.strengths?.isNotEmpty == true)
          _ReportCard(
            icon: Icons.thumb_up_outlined,
            title: l.speakingStrengths,
            child: Text(feedback!.strengths!),
          ),
        if (feedback?.weaknesses?.isNotEmpty == true)
          _ReportCard(
            icon: Icons.trending_up_rounded,
            title: l.speakingWeaknesses,
            child: Text(feedback!.weaknesses!),
          ),
        if (feedback?.overallFeedback?.isNotEmpty == true)
          _ReportCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: l.speakingFeedback,
            child: Text(feedback!.overallFeedback!),
          ),
        if (evaluation?.fluency?.wpm != null)
          _ReportCard(
            icon: Icons.speed_rounded,
            title: l.speakingWpm,
            child: Text('${evaluation!.fluency!.wpm}'),
          ),
        if (evaluation?.fluency?.durationSeconds != null)
          _ReportCard(
            icon: Icons.timer_outlined,
            title: l.speakingDuration,
            child: Text('${evaluation!.fluency!.durationSeconds}'),
          ),
        if (session.unsupportedContent)
          NexLingoNotice(message: l.speakingNotAssessed),
      ],
    ];
    return SpeakingErrorFeedback(
      message: failureMessage,
      child: NexLingoRefreshIndicator(
        indicatorKey: const Key('speakingReportRefresh'),
        onRefresh: () async {
          if (!refreshing) await onRefresh();
        },
        child: ListView.separated(
          key: const Key('speakingReportContent'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.space4),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space3),
          itemBuilder: (_, index) => cards[index],
        ),
      ),
    );
  }
}

final class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: children.first),
        const SizedBox(width: AppSpacing.space3),
        Expanded(child: children.last),
      ],
    ),
  );
}

final class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.icon,
    required this.label,
    required this.value,
    this.suffix = '',
    this.color,
    super.key,
  });
  final IconData icon;
  final String label, suffix;
  final int? value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    return NexLingoCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icon, color: accent)),
            const SizedBox(height: AppSpacing.space2),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            const Spacer(),
            Text(
              value == null
                  ? context.l10n.speakingNotAssessed
                  : '$value$suffix',
              style: value == null
                  ? theme.textTheme.bodyMedium
                  : theme.textTheme.headlineSmall?.copyWith(color: accent),
            ),
            if (value != null && icon != Icons.star_outline_rounded) ...[
              const SizedBox(height: AppSpacing.space2),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.space1),
                child: LinearProgressIndicator(
                  value: (value!.clamp(0, 100) / 100).toDouble(),
                  minHeight: AppSpacing.space1,
                  color: accent,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: AppMetrics.iconSmall,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            DefaultTextStyle(style: theme.textTheme.bodyMedium!, child: child),
          ],
        ),
      ),
    );
  }
}
