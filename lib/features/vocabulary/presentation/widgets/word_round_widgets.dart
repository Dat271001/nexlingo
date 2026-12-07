import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/entities/word_round.dart';
import '../bloc/round_read_cubit.dart';
import 'vocabulary_widgets.dart';

int? roundErrorCode(AppFailure? failure) =>
    failure?.cause is RoundFailureDetails
    ? (failure!.cause! as RoundFailureDetails).code
    : null;
String roundErrorMessage(BuildContext context, AppFailure? failure) =>
    switch (roundErrorCode(failure)) {
      9014 => context.l10n.roundMissingWords,
      9015 => context.l10n.roundUnavailable,
      9007 || 9008 || 9013 => context.l10n.roundAccessLost,
      8001 || 8003 || 8010 || 8016 => context.l10n.vocabNotFound,
      _ => context.l10n.vocabLoadError,
    };
String roundDate(BuildContext context, DateTime date) => DateFormat.yMd(
  Localizations.localeOf(context).toLanguageTag(),
).add_Hm().format(date);
String roundWordStatus(BuildContext context, WordPlayStatus status) =>
    switch (status) {
      WordPlayStatus.notStarted => context.l10n.roundNotStarted,
      WordPlayStatus.inProgress => context.l10n.roundInProgress,
      WordPlayStatus.replayNeeded => context.l10n.roundReplayNeeded,
      WordPlayStatus.completed => context.l10n.roundCompleted,
    };
String roundSubmissionStatus(BuildContext context, String? status) =>
    switch (status) {
      'SUBMITTED' => context.l10n.roundSubmitted,
      'LATE' => context.l10n.roundLate,
      'GRADED' => context.l10n.roundGraded,
      _ => context.l10n.roundNotSubmitted,
    };

final class RoundSpinner extends StatelessWidget {
  const RoundSpinner({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    widthFactor: 1,
    heightFactor: 1,
    child: SizedBox.square(
      dimension: 16,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}

Color roundFeedbackColor(BuildContext context, bool correct) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return correct
      ? (dark ? AppColors.darkSuccess : AppColors.success)
      : Theme.of(context).colorScheme.error;
}

Color roundFeedbackBackground(BuildContext context, bool correct) {
  if (Theme.of(context).brightness == Brightness.dark) {
    return correct
        ? AppColors.darkSecondarySurface
        : AppColors.darkErrorSurface;
  }
  return correct ? AppColors.successBackground : AppColors.errorBackground;
}

final class RoundFooter extends StatelessWidget {
  const RoundFooter({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: child,
        ),
      ),
    ),
  );
}

final class RoundReportMetric extends StatelessWidget {
  const RoundReportMetric({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: AppSpacing.space2),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.titleMedium),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ],
  );
}

final class RoundTopicProgress extends StatelessWidget {
  const RoundTopicProgress(this.topic, {super.key});
  final RoundTopic topic;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          Localizations.localeOf(context).languageCode == 'vi'
              ? topic.nameVi
              : topic.nameEn,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.space3),
        Text('${context.l10n.roundCompleted}: ${topic.done}/${topic.total}'),
        const SizedBox(height: AppSpacing.space2),
        LinearProgressIndicator(
          value: topic.total == 0 ? 0 : topic.done / topic.total,
        ),
        if (topic.mastered != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space2),
            child: Text(
              context.l10n.vocabMasteryCount(topic.mastered!, topic.total),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    ),
  );
}

final class RoundPagedView<T> extends StatelessWidget {
  const RoundPagedView({
    required this.cubit,
    required this.itemBuilder,
    required this.empty,
    this.header,
    super.key,
  });
  final RoundPageCubit<T> cubit;
  final Widget Function(BuildContext, T) itemBuilder;
  final String empty;
  final Widget? header;
  @override
  Widget build(BuildContext context) => VocabularyBody(
    child: BlocBuilder<RoundPageCubit<T>, RoundPageState<T>>(
      bloc: cubit,
      builder: (context, state) => AppErrorFeedback(
        message: state.failure == null
            ? null
            : roundErrorMessage(context, state.failure),
        errorIdentity: state.failure,
        child: NexLingoRefreshIndicator(
          onRefresh: () => cubit.load(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.space4),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.items.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) return header ?? const SizedBox.shrink();
              if (index <= state.items.length) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                  child: itemBuilder(context, state.items[index - 1]),
                );
              }
              if (state.loading) return const NexLingoSkeleton(rows: 3);
              return Column(
                children: [
                  if (state.items.isEmpty && state.failure == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space12,
                      ),
                      child: Text(empty, textAlign: TextAlign.center),
                    ),
                  if (state.hasMore)
                    TextButton.icon(
                      onPressed: () => cubit.load(),
                      icon: Icon(
                        state.failure == null
                            ? Icons.expand_more
                            : Icons.refresh,
                      ),
                      label: Text(
                        state.failure == null
                            ? context.l10n.vocabShowMore
                            : context.l10n.vocabRetry,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
