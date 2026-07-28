import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationDialogueDetailScreen extends StatelessWidget {
  const PronunciationDialogueDetailScreen({
    required this.dialogueId,
    super.key,
  });

  final String dialogueId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PronunciationDialogueDetailBloc>(
      create: (_) =>
          getIt<PronunciationDialogueDetailBloc>()
            ..add(PronunciationDialogueDetailStarted(dialogueId)),
      child: _DialogueDetailView(dialogueId: dialogueId),
    );
  }
}

final class _DialogueDetailView extends StatelessWidget {
  const _DialogueDetailView({required this.dialogueId});

  final String dialogueId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết hội thoại')),
      body:
          BlocBuilder<
            PronunciationDialogueDetailBloc,
            PronunciationDialogueDetailState
          >(
            builder: (context, state) {
              return switch (state) {
                PronunciationDialogueDetailInitial() ||
                PronunciationDialogueDetailLoading() =>
                  const AppLoadingIndicator(label: 'Đang tải hội thoại...'),
                PronunciationDialogueDetailFailure(:final failure) =>
                  AppErrorState(
                    title: 'Không tải được hội thoại',
                    message: failure.message,
                    retryLabel: 'Thử lại',
                    onRetry: () => context
                        .read<PronunciationDialogueDetailBloc>()
                        .add(PronunciationDialogueDetailStarted(dialogueId)),
                  ),
                PronunciationDialogueDetailData(:final detail) => _DialogueBody(
                  detail: detail,
                ),
              };
            },
          ),
    );
  }
}

final class _DialogueBody extends StatelessWidget {
  const _DialogueBody({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      children: <Widget>[
        _Header(detail: detail),
        const SizedBox(height: AppSpacing.lg),
        for (final turn in detail.turns) ...<Widget>[
          _TurnBubble(
            turn: turn,
            onPractice: () => context.push(
              AppRoutes.pronunciationDialogueTurnPractice(detail.id, turn.id),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

final class _Header extends StatelessWidget {
  const _Header({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = detail.progressPercent.clamp(0, 100) / 100;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            detail.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(detail.description),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: progress.toDouble(),
            backgroundColor: AppColors.white,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${detail.completedTurnCount}/${detail.totalTurnCount} lượt đã đạt',
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

final class _TurnBubble extends StatelessWidget {
  const _TurnBubble({required this.turn, required this.onPractice});

  final PronunciationDialogueTurn turn;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alignRight = turn.speakerKey.toUpperCase() == 'B';
    final statusLabel = turn.isCompleted ? 'Đã đạt' : 'Chưa đạt';
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: alignRight ? AppColors.primaryLight : AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.xLarge),
            border: Border.all(
              color: turn.isCompleted ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${turn.orderIndex}. ${turn.speakerDisplayName}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    turn.isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: turn.isCompleted
                        ? AppColors.primary
                        : AppColors.ink300,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                turn.targetText,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink900,
                ),
              ),
              if (turn.translation case final translation?) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  translation,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      turn.bestScore == null
                          ? statusLabel
                          : '$statusLabel · tốt nhất ${turn.bestScore}',
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: onPractice,
                    icon: const Icon(Icons.mic_rounded),
                    label: Text(
                      turn.isCompleted ? 'Luyện lại' : 'Luyện câu này',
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
