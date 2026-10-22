import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class MiniGameProgress extends StatelessWidget {
  const MiniGameProgress({required this.cubit, super.key});
  final MiniGameCubit cubit;
  @override
  Widget build(
    BuildContext context,
  ) => BlocSelector<MiniGameCubit, MiniGameState, (int, int, int)>(
    bloc: cubit,
    selector: (state) =>
        (state.index, state.questions.length, state.correctCount),
    builder: (context, value) {
      final (index, total, correct) = value;
      final colors = Theme.of(context).colorScheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSpacing.space20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.vocabSessionProgress(index + 1, total),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: AppMetrics.iconSmall,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Flexible(
                        child: Text(
                          context.l10n.miniGameCorrectCount(correct),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: total == 0 ? 0 : index / total),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMetrics.questionChange,
            builder: (context, value, _) => LinearProgressIndicator(
              key: const Key('miniGameProgress'),
              value: value,
              minHeight: 6,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              backgroundColor: colors.primaryContainer,
              semanticsLabel: context.l10n.vocabSessionProgress(
                index + 1,
                total,
              ),
            ),
          ),
        ],
      );
    },
  );
}

final class MiniGameLoading extends StatelessWidget {
  const MiniGameLoading({required this.type, super.key});
  final MiniGameType type;
  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    key: const Key('miniGameLoading'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.space5),
        const SkeletonLine(fraction: .35),
        const SizedBox(height: AppSpacing.space5),
        const SkeletonBox(height: 6),
        const SizedBox(height: AppSpacing.space6),
        const SkeletonBox(height: 96),
        const SizedBox(height: AppSpacing.space6),
        if (type == MiniGameType.wordScramble)
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: List.generate(
              8,
              (_) => const SkeletonBox(width: 48, height: 48),
            ),
          )
        else if (type == MiniGameType.matchingFlash)
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.space3),
              child: Row(
                children: [
                  Expanded(child: SkeletonBox(height: 64)),
                  SizedBox(width: AppSpacing.space3),
                  Expanded(child: SkeletonBox(height: 64)),
                ],
              ),
            )
        else
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.space3),
              child: SkeletonBox(height: 56),
            ),
      ],
    ),
  );
}

final class MiniGameResult extends StatelessWidget {
  const MiniGameResult({required this.state, super.key});
  final MiniGameState state;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 80),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.vocabSessionComplete,
                style: theme.textTheme.titleLarge,
                semanticsLabel: l.vocabSessionComplete,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        Icon(
          Icons.verified_outlined,
          size: AppSpacing.space12,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.space5),
        Text(
          '${state.correctCount} / ${state.answerCount}',
          key: const Key('miniGameScore'),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          l.vocabCorrect,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.space8),
        NexLingoCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Column(
              children: [
                Text(
                  l.vocabAnswerCount(state.answerCount),
                  style: theme.textTheme.titleSmall,
                ),
                if (state.answerCount > 0) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    '${l.vocabAccuracy}: ${(state.correctCount / state.answerCount * 100).round()}%',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class MiniGameFooter extends StatelessWidget {
  const MiniGameFooter({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(
        top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space5,
              vertical: AppSpacing.space3,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
