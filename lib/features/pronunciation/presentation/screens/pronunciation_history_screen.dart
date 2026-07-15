import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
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
      create: (_) => getIt<PronunciationHistoryBloc>()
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
            PronunciationHistoryInitial() ||
            PronunciationHistoryLoading() =>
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
                onRetry: () => context
                    .read<PronunciationHistoryBloc>()
                    .add(const PronunciationHistoryRequested()),
              ),
            PronunciationHistoryLoaded(:final page) => RefreshIndicator(
                onRefresh: () async {
                  context
                      .read<PronunciationHistoryBloc>()
                      .add(const PronunciationHistoryRefreshed());
                  await context.read<PronunciationHistoryBloc>().stream.first;
                },
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount:
                      page.items.length + (page.page < page.totalPages ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    if (index == page.items.length) {
                      return Center(
                        child: IconButton.filledTonal(
                          onPressed: () =>
                              context.read<PronunciationHistoryBloc>().add(
                                    const PronunciationHistoryNextPageRequested(),
                                  ),
                          icon: const Icon(Icons.arrow_forward),
                          tooltip:
                              MaterialLocalizations.of(context).nextPageTooltip,
                        ),
                      );
                    }
                    final attempt = page.items[index];
                    return AttemptSummaryTile(
                      attempt: attempt,
                      onTap: () => context.push(
                        AppRoutes.pronunciationAttemptDetail(
                          attempt.attemptId,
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
