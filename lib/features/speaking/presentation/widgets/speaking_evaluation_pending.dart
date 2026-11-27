import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'speaking_error_feedback.dart';

final class SpeakingEvaluationPending extends StatefulWidget {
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
  State<SpeakingEvaluationPending> createState() =>
      _SpeakingEvaluationPendingState();
}

final class _SpeakingEvaluationPendingState
    extends State<SpeakingEvaluationPending> {
  Timer? _loadingTimer;
  bool _loadingExpired = false;

  @override
  void initState() {
    super.initState();
    _limitLoading();
  }

  @override
  void didUpdateWidget(SpeakingEvaluationPending oldWidget) {
    super.didUpdateWidget(oldWidget);
    _limitLoading();
  }

  void _limitLoading() {
    if (_loadingExpired || !(widget.checking || widget.ending)) return;
    // A slow End request must not keep the report skeleton on screen.
    _loadingTimer ??= Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _loadingExpired = true);
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final failed = widget.failed;
    final refreshing = widget.refreshing;
    final failureMessage = widget.failureMessage;
    final onRefresh = widget.onRefresh;
    final onRetry = widget.onRetry;
    final l = context.l10n;
    final theme = Theme.of(context);
    final delayed =
        _loadingExpired ||
        widget.pollingPaused ||
        (failureMessage != null && !failed);
    if ((widget.checking || widget.ending) &&
        !delayed &&
        failureMessage == null) {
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
          failed
              ? l.speakingEvaluationFailed
              : delayed
              ? l.speakingReportDelayedTitle
              : l.speakingEvaluationTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(
          failed
              ? l.speakingEvaluationFailedBody
              : delayed
              ? l.speakingEvaluationDelayed
              : l.speakingReportNotReady,
          textAlign: failed ? TextAlign.start : TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (!failed && !delayed) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            l.speakingReportComeBackLater,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
        if (onRetry != null) ...[
          const SizedBox(height: AppSpacing.space5),
          NexLingoPrimaryButton(
            buttonKey: const Key('speakingEvaluationRetry'),
            label: l.speakingRetry,
            icon: Icons.refresh,
            loading: refreshing,
            onPressed: onRetry,
          ),
        ] else if (delayed &&
            onRefresh != null &&
            !(widget.checking && refreshing) &&
            !(widget.ending && refreshing)) ...[
          const SizedBox(height: AppSpacing.space5),
          NexLingoPrimaryButton(
            buttonKey: const Key('speakingReportCheckAgain'),
            label: l.speakingReportCheckAgain,
            icon: Icons.refresh,
            loading: refreshing,
            onPressed: refreshing ? null : onRefresh,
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
              : RefreshIndicator(
                  key: const Key('speakingReportRefresh'),
                  onRefresh: onRefresh,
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
