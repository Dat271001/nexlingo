import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/game_history_widgets.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

final class GameHistoryBody extends StatelessWidget {
  const GameHistoryBody({
    required this.state,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onPlay,
    super.key,
  });
  final VocabularyPageState<MiniGameHistoryItem> state;
  final Future<void> Function() onRefresh, onLoadMore;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => NexLingoRefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.builder(
      key: const PageStorageKey('vocabularyPagedList'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: ContentConstraints.pagePadding(MediaQuery.sizeOf(context).width),
      itemCount: state.items.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          if (state.items.isEmpty) {
            if (state.loading) return const GameHistorySkeleton();
            if (state.failure != null) {
              return AppErrorState(
                title: context.l10n.vocabHistoryErrorTitle,
                message: context.l10n.vocabHistoryErrorMessage,
                retryLabel: context.l10n.vocabRetry,
                retryButtonKey: const Key('gameHistoryRetry'),
                onRetry: onRefresh,
              );
            }
            return AppEmptyState(
              title: context.l10n.vocabEmptyHistory,
              message: context.l10n.vocabHistoryEmptyMessage,
              icon: Icons.sports_esports_outlined,
              action: FilledButton.icon(
                key: const Key('gameHistoryPlay'),
                onPressed: onPlay,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(context.l10n.vocabPlayNow),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GameHistorySummary(
                totalCount: state.totalElements,
                loadedCount: state.items.length,
              ),
              if (state.loading) const LinearProgressIndicator(),
              if (state.failure != null)
                VocabularyNotice(
                  message: context.l10n.vocabLoadError,
                  error: true,
                  onRetry: onRefresh,
                ),
            ],
          );
        }
        if (index <= state.items.length) {
          final item = state.items[index - 1];
          return GameHistoryItemCard(
            key: ValueKey('gameHistory-${item.id}'),
            item: item,
          );
        }
        if (state.loadingMore) return const AppLoadingIndicator();
        if (state.moreFailure != null) {
          return VocabularyNotice(
            message: context.l10n.vocabLoadError,
            error: true,
            onRetry: onLoadMore,
          );
        }
        if (state.hasMore) {
          return TextButton.icon(
            onPressed: onLoadMore,
            icon: const Icon(Icons.expand_more),
            label: Text(context.l10n.vocabLoadMore),
          );
        }
        return const SizedBox(height: AppSpacing.space6);
      },
    ),
  );
}
