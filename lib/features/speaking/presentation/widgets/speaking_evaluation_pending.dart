import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'speaking_error_feedback.dart';

final class SpeakingEvaluationPending extends StatelessWidget {
  const SpeakingEvaluationPending({
    this.onRefresh,
    this.onRetry,
    this.failed = false,
    this.checking = false,
    this.ending = false,
    this.refreshing = false,
    this.pollingPaused = false,
    this.failureMessage,
    super.key,
  });
  final Future<void> Function()? onRefresh;
  final VoidCallback? onRetry;
  final bool failed, checking, ending, refreshing, pollingPaused;
  final String? failureMessage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final content = ListView(
      key: const Key('speakingEvaluationPending'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.space6),
      children: [
        const SizedBox(height: AppSpacing.space6),
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: .4),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space6),
              child: Icon(
                failed ? Icons.rate_review_outlined : Icons.assessment_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space5),
        Text(
          failed ? l.speakingEvaluationFailed : l.speakingEvaluationTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(
          failed ? l.speakingEvaluationFailedBody : l.speakingEvaluationBody,
          textAlign: failed ? TextAlign.start : TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.space5),
        SizedBox(
          height: 24,
          child: !failed && (checking || ending || refreshing)
              ? NexLingoLoader(
                  size: 24,
                  showBrand: false,
                  semanticLabel: l.speakingReportChecking,
                )
              : const SizedBox.shrink(),
        ),
        if (failed && onRetry != null) ...[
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
    // Keep banner ownership outside lazy content so resizing cannot re-show it.
    return SpeakingErrorFeedback(
      message: failureMessage,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ContentConstraints.formMaxWidth,
          ),
          child: onRefresh == null
              ? content
              : NexLingoRefreshIndicator(
                  indicatorKey: const Key('speakingReportRefresh'),
                  onRefresh: () async {
                    if (!refreshing && !ending && !checking) {
                      await onRefresh?.call();
                    }
                  },
                  child: content,
                ),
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
