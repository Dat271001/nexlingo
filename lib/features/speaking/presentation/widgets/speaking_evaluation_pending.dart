import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class SpeakingEvaluationPending extends StatelessWidget {
  const SpeakingEvaluationPending({
    this.onRefresh,
    this.onRetry,
    this.failed = false,
    this.checking = false,
    this.ending = false,
    this.refreshing = false,
    this.failureMessage,
    super.key,
  });
  final Future<void> Function()? onRefresh;
  final VoidCallback? onRetry;
  final bool failed, checking, ending, refreshing;
  final String? failureMessage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    if ((checking || ending) && failureMessage == null) {
      return const SpeakingReportSkeleton();
    }
    final content = ListView(
      key: const Key('speakingEvaluationPending'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.space6),
      children: [
        const SizedBox(height: AppSpacing.space6),
        Icon(
          failed ? Icons.rate_review_outlined : Icons.auto_awesome_outlined,
          size: AppSpacing.space10,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.space5),
        Text(
          failed ? l.speakingEvaluationFailed : l.speakingEvaluationTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(
          failed ? l.speakingEvaluationFailedBody : l.speakingReportNotReady,
          textAlign: failed ? TextAlign.start : TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (!failed) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            l.speakingReportComeBackLater,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
        if (failureMessage != null) AppErrorFeedback(message: failureMessage),
        if (onRetry != null) ...[
          const SizedBox(height: AppSpacing.space5),
          NexLingoPrimaryButton(
            buttonKey: const Key('speakingEvaluationRetry'),
            label: l.speakingRetry,
            icon: Icons.refresh,
            loading: refreshing,
            onPressed: onRetry,
          ),
        ],
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ContentConstraints.formMaxWidth,
        ),
        child: onRefresh == null
            ? content
            : RefreshIndicator(
                key: const Key('speakingReportRefresh'),
                onRefresh: onRefresh!,
                child: content,
              ),
      ),
    );
  }
}

final class SpeakingReportSkeleton extends StatelessWidget {
  const SpeakingReportSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    key: const Key('speakingReportSkeleton'),
    padding: const EdgeInsets.all(AppSpacing.space4),
    children: [
      RepaintBoundary(
        child: NexLingoSkeleton(
          label: context.l10n.speakingReportChecking,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var row = 0; row < 2; row++) ...[
                const Row(
                  children: [
                    Expanded(
                      child: SkeletonBox(
                        height: AppSpacing.space20 + AppSpacing.space8,
                      ),
                    ),
                    SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: SkeletonBox(
                        height: AppSpacing.space20 + AppSpacing.space8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space3),
              ],
              for (var section = 0; section < 3; section++) ...[
                const SizedBox(height: AppSpacing.space4),
                const SkeletonLine(fraction: .55),
                const SizedBox(height: AppSpacing.space3),
                const SkeletonBox(height: AppSpacing.space20),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}
