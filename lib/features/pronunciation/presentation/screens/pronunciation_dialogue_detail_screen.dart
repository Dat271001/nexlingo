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
      key: PageStorageKey<String>('pronunciation-dialogue-detail-${detail.id}'),
      primary: false,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      children: <Widget>[
        _Header(detail: detail),
        if (detail.completionSummary.isCompleted) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          _CompletionSummaryCard(detail: detail),
        ],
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

final class _CompletionSummaryCard extends StatelessWidget {
  const _CompletionSummaryCard({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = detail.completionSummary;
    final average = summary.averageBestScore;
    final firstTurnId = detail.turns.isEmpty ? null : detail.turns.first.id;
    final weakTurnId = summary.needsPracticeTurns.isEmpty
        ? null
        : summary.needsPracticeTurns.first.turnId;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Hoàn thành hội thoại',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${summary.completedTurnCount}/${summary.totalTurnCount} lượt đã đạt',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Điểm trung bình tốt nhất',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  average == null
                      ? 'Chưa có điểm hợp lệ'
                      : average.toStringAsFixed(1),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.ink900,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          if (summary.strongestTurns.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            _SummaryTurnList(
              title: 'Lượt mạnh nhất',
              turns: summary.strongestTurns,
              icon: Icons.trending_up_rounded,
            ),
          ],
          if (summary.needsPracticeTurns.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            _SummaryTurnList(
              title: 'Cần luyện thêm',
              turns: summary.needsPracticeTurns,
              icon: Icons.tips_and_updates_rounded,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              if (firstTurnId != null)
                FilledButton.icon(
                  onPressed: () => context.push(
                    AppRoutes.pronunciationDialogueTurnPractice(
                      detail.id,
                      firstTurnId,
                    ),
                  ),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Luyện lại hội thoại'),
                ),
              if (weakTurnId != null)
                FilledButton.tonalIcon(
                  onPressed: () => context.push(
                    AppRoutes.pronunciationDialogueTurnPractice(
                      detail.id,
                      weakTurnId,
                    ),
                  ),
                  icon: const Icon(Icons.flag_rounded),
                  label: const Text('Luyện câu cần cải thiện'),
                ),
              OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.pronunciationDialogues),
                icon: const Icon(Icons.list_alt_rounded),
                label: const Text('Quay lại danh sách chủ đề'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _SummaryTurnList extends StatelessWidget {
  const _SummaryTurnList({
    required this.title,
    required this.turns,
    required this.icon,
  });

  final String title;
  final List<PronunciationDialogueCompletionTurn> turns;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: AppSpacing.xs),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.ink900,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final turn in turns) ...<Widget>[
          _SummaryTurnTile(turn: turn),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

final class _SummaryTurnTile extends StatelessWidget {
  const _SummaryTurnTile({required this.turn});

  final PronunciationDialogueCompletionTurn turn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = turn.bestScore;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              '${turn.orderIndex}. ${turn.targetText}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.ink700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (score != null) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$score',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final sideInset = availableWidth >= 620
            ? availableWidth - 620
            : availableWidth * 0.12;
        return Padding(
          padding: EdgeInsets.only(
            left: alignRight ? sideInset : 0,
            right: alignRight ? 0 : sideInset,
          ),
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
                Text(
                  turn.bestScore == null
                      ? statusLabel
                      : '$statusLabel · tốt nhất ${turn.bestScore}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: onPractice,
                    icon: const Icon(Icons.mic_rounded),
                    label: Text(
                      turn.isCompleted ? 'Luyện lại' : 'Luyện câu này',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
