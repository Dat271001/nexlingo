import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_state.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationDialogueListScreen extends StatelessWidget {
  const PronunciationDialogueListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PronunciationDialogueListBloc>(
      create: (_) =>
          getIt<PronunciationDialogueListBloc>()
            ..add(const PronunciationDialogueListStarted()),
      child: const _DialogueListView(),
    );
  }
}

final class _DialogueListView extends StatelessWidget {
  const _DialogueListView();

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(AppRoutes.practice);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.go(AppRoutes.practice),
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          ),
          title: const Text('Luyện theo hội thoại'),
          actions: <Widget>[
            IconButton(
              onPressed: () => context.push(_legacyPronunciationHistoryRoute),
              icon: const Icon(Icons.history_rounded),
              tooltip: 'Lịch sử',
            ),
          ],
        ),
        body:
            BlocBuilder<
              PronunciationDialogueListBloc,
              PronunciationDialogueListState
            >(
              builder: (context, state) {
                return switch (state) {
                  PronunciationDialogueListInitial() ||
                  PronunciationDialogueListLoading() =>
                    const AppLoadingIndicator(label: 'Đang tải hội thoại...'),
                  PronunciationDialogueListEmpty() => const AppEmptyState(
                    icon: Icons.forum_outlined,
                    title: 'Chưa có hội thoại',
                    message: 'Backend chưa trả về chủ đề hội thoại nào.',
                  ),
                  PronunciationDialogueListFailure(:final failure) =>
                    AppErrorState(
                      title: 'Không tải được hội thoại',
                      message: failure.message,
                      retryLabel: 'Thử lại',
                      onRetry: () => context
                          .read<PronunciationDialogueListBloc>()
                          .add(const PronunciationDialogueListStarted()),
                    ),
                  PronunciationDialogueListData(:final page) => RefreshIndicator(
                    onRefresh: () async {
                      context.read<PronunciationDialogueListBloc>().add(
                        const PronunciationDialogueListRefreshed(),
                      );
                      await context
                          .read<PronunciationDialogueListBloc>()
                          .stream
                          .first;
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemBuilder: (context, index) {
                        if (index == page.items.length) {
                          return Center(
                            child: TextButton.icon(
                              onPressed: () => context
                                  .read<PronunciationDialogueListBloc>()
                                  .add(
                                    const PronunciationDialogueListLoadMoreRequested(),
                                  ),
                              icon: const Icon(Icons.expand_more_rounded),
                              label: const Text('Tải thêm'),
                            ),
                          );
                        }
                        final dialogue = page.items[index];
                        return _DialogueCard(
                          dialogue: dialogue,
                          onTap: () => context.push(
                            AppRoutes.pronunciationDialogueDetail(dialogue.id),
                          ),
                        );
                      },
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemCount:
                          page.items.length +
                          (page.items.length < page.total ? 1 : 0),
                    ),
                  ),
                };
              },
            ),
      ),
    );
  }
}

final class _DialogueCard extends StatelessWidget {
  const _DialogueCard({required this.dialogue, required this.onTap});

  final PronunciationDialogue dialogue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = dialogue.progressPercent.clamp(0, 100) / 100;
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.xLarge),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      dialogue.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink900,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                dialogue.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  _Chip(label: dialogue.difficulty),
                  _Chip(label: '${dialogue.turnCount} lượt'),
                  _Chip(label: '${dialogue.estimatedMinutes} phút'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: progress.toDouble(),
                  minHeight: 8,
                  backgroundColor: AppColors.primaryLight,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${dialogue.completedTurnCount}/${dialogue.turnCount} lượt hoàn thành',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.ink500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

const String _legacyPronunciationHistoryRoute =
    '/practice/pronunciation/history';
