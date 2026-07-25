import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/attempt_summary_tile.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationHistoryScreen extends StatelessWidget {
  const PronunciationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PronunciationHistoryBloc>(
      create: (_) =>
          getIt<PronunciationHistoryBloc>()
            ..add(const PronunciationHistoryRequested()),
      child: const _PronunciationHistoryView(),
    );
  }
}

final class _PronunciationHistoryView extends StatelessWidget {
  const _PronunciationHistoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.assessmentHistory)),
      body: BlocBuilder<PronunciationHistoryBloc, PronunciationHistoryState>(
        builder: (context, state) {
          final l10n = context.l10n;
          return switch (state) {
            PronunciationHistoryInitial() || PronunciationHistoryLoading() =>
              AppLoadingIndicator(label: l10n.assessmentHistory),
            PronunciationHistoryEmpty() => AppEmptyState(
              icon: Icons.history,
              title: l10n.historyEmptyTitle,
              message: l10n.historyEmptyMessage,
            ),
            PronunciationHistoryFailure(:final failure) => AppErrorState(
              title: l10n.errorUnexpected,
              message: failure.message,
              retryLabel: l10n.tryAgain,
              onRetry: () => context.read<PronunciationHistoryBloc>().add(
                const PronunciationHistoryRequested(),
              ),
            ),
            PronunciationHistoryLoaded(:final page) => RefreshIndicator(
              onRefresh: () async {
                context.read<PronunciationHistoryBloc>().add(
                  const PronunciationHistoryRefreshed(),
                );
                await context.read<PronunciationHistoryBloc>().stream.first;
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount:
                    page.items.length +
                    1 +
                    (page.page < page.totalPages ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: _HistoryOverviewHeader(page: page),
                    );
                  }
                  final attemptIndex = index - 1;
                  if (attemptIndex == page.items.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: OutlinedButton.icon(
                        onPressed: () => context
                            .read<PronunciationHistoryBloc>()
                            .add(const PronunciationHistoryNextPageRequested()),
                        icon: const Icon(Icons.expand_more_rounded),
                        label: Text(l10n.historyLoadMore),
                      ),
                    );
                  }
                  final attempt = page.items[attemptIndex];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AttemptSummaryTile(
                      attempt: attempt,
                      onTap: () => context.push(
                        AppRoutes.pronunciationAttemptDetail(attempt.attemptId),
                      ),
                    ),
                  );
                },
              ),
            ),
          };
        },
      ),
    );
  }
}

final class _HistoryOverviewHeader extends StatelessWidget {
  const _HistoryOverviewHeader({required this.page});

  final PronunciationAttemptPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final averageScore = _averageScore(page.items);
    final latestAttempt = page.items.isEmpty
        ? null
        : page.items
              .map((attempt) => attempt.createdAt)
              .reduce(
                (value, element) => value.isAfter(element) ? value : element,
              );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.large),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryDark, AppColors.primary],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  child: const Icon(Icons.history_rounded, color: Colors.white),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.assessmentHistory,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.historyOverviewSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.80),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                _HistoryStatPill(
                  icon: Icons.stacked_bar_chart_rounded,
                  label: l10n.historyTotalAttempts,
                  value: '${page.totalItems}',
                ),
                _HistoryStatPill(
                  icon: Icons.speed_rounded,
                  label: l10n.historyAverageScore,
                  value: averageScore == null ? '-' : '$averageScore',
                ),
                _HistoryStatPill(
                  icon: Icons.calendar_today_rounded,
                  label: l10n.historyLatestAttempt,
                  value: latestAttempt == null
                      ? '-'
                      : _formatCompactDate(context, latestAttempt),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.historyPageIndicator(page.page, page.totalPages),
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.74),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _HistoryStatPill extends StatelessWidget {
  const _HistoryStatPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.74),
            ),
          ),
        ],
      ),
    );
  }
}

int? _averageScore(List<PronunciationAttemptSummary> attempts) {
  final scores = attempts
      .map((attempt) => attempt.score)
      .whereType<int>()
      .toList(growable: false);
  if (scores.isEmpty) {
    return null;
  }
  return (scores.reduce((value, element) => value + element) / scores.length)
      .round();
}

String _formatCompactDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.MMMd(locale).format(value.toLocal());
}
