import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import '../../domain/entities/review_session.dart';
import '../../domain/repositories/review_repository.dart';
import '../bloc/review_session_cubit.dart';
import '../bloc/vocabulary_audio_cubit.dart';
import '../widgets/review_exercise_view.dart';
import '../widgets/review_rating_controls.dart';
import '../widgets/vocabulary_route_scope.dart';
import '../widgets/vocabulary_widgets.dart';

String reviewFailureText(BuildContext context, AppFailure failure) =>
    switch (failure.cause) {
      ReviewProblem.missing => context.l10n.reviewV2Missing,
      ReviewProblem.ended => context.l10n.reviewV2Ended,
      ReviewProblem.position => context.l10n.reviewV2Position,
      ReviewProblem.hint => context.l10n.reviewV2HintError,
      ReviewProblem.answer => context.l10n.reviewV2AnswerError,
      ReviewProblem.alreadyKnown => context.l10n.reviewV2AlreadyKnown,
      _ => context.l10n.reviewV2Error,
    };

final class ReviewSessionPage extends StatefulWidget {
  const ReviewSessionPage({
    required this.repository,
    required this.playbackRepository,
    this.store,
    this.topicId,
    this.knownWordId,
    super.key,
  });
  final ReviewRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final ReviewRecoveryStore? store;
  final int? topicId, knownWordId;
  @override
  State<ReviewSessionPage> createState() => _ReviewSessionPageState();
}

final class _ReviewSessionPageState extends State<ReviewSessionPage> {
  final _feedbackKey = GlobalKey();
  late final cubit = ReviewSessionCubit(
    widget.repository,
    store: widget.store,
    topicId: widget.topicId,
    knownWordId: widget.knownWordId,
  )..start();
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(audio.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    audio: audio,
    child: MultiBlocListener(
      listeners: [
        BlocListener<ReviewSessionCubit, ReviewState>(
          bloc: cubit,
          listenWhen: (a, b) =>
              a.phase != ReviewPhase.feedback &&
              b.phase == ReviewPhase.feedback,
          listener: (_, _) => WidgetsBinding.instance.addPostFrameCallback((_) {
            final feedback = _feedbackKey.currentContext;
            if (!mounted || feedback == null) return;
            unawaited(
              Scrollable.ensureVisible(
                feedback,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
              ),
            );
          }),
        ),
        BlocListener<ReviewSessionCubit, ReviewState>(
          bloc: cubit,
          listenWhen: (a, b) =>
              a.session?.id != b.session?.id ||
              a.exercise?.position != b.exercise?.position,
          listener: (_, _) => unawaited(audio.stop()),
        ),
        BlocListener<VocabularyAudioCubit, VocabularyAudioState>(
          bloc: audio,
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
          listener: (context, s) =>
              AppNotification.showError(message: context.l10n.reviewV2Media),
        ),
        BlocListener<ReviewSessionCubit, ReviewState>(
          bloc: cubit,
          listener: (context, s) {
            if (s.failure != null) {
              AppNotification.showError(
                message: reviewFailureText(context, s.failure!),
              );
            }
            if (s.phase != ReviewPhase.exercise) {
              FocusScope.of(context).unfocus();
              unawaited(audio.stop());
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(context.l10n.reviewV2Title),
        ),
        body: VocabularyBody(
          child: BlocBuilder<ReviewSessionCubit, ReviewState>(
            bloc: cubit,
            buildWhen: (a, b) =>
                a.phase != b.phase ||
                a.exercise != b.exercise ||
                a.busy != b.busy ||
                a.failure != b.failure ||
                a.result != b.result ||
                a.summary != b.summary,
            builder: (context, s) {
              final l = context.l10n;
              if (s.phase == ReviewPhase.loading ||
                  s.phase == ReviewPhase.initial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.phase == ReviewPhase.summary) {
                return _Summary(summary: s.summary!);
              }
              if (s.phase == ReviewPhase.empty ||
                  s.phase == ReviewPhase.unavailable) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          s.phase == ReviewPhase.empty
                              ? Icons.event_available_outlined
                              : Icons.menu_book_outlined,
                          size: 48,
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        Text(
                          s.phase == ReviewPhase.empty
                              ? l.reviewV2Empty
                              : l.reviewV2Unavailable,
                          textAlign: TextAlign.center,
                        ),
                        if (s.phase != ReviewPhase.empty)
                          TextButton.icon(
                            onPressed: s.busy ? null : cubit.retry,
                            icon: const Icon(Icons.refresh),
                            label: Text(l.vocabRetry),
                          ),
                      ],
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  if (s.exercise != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Column(
                        children: [
                          Text(
                            l.reviewV2Progress(
                              s.exercise!.position,
                              s.session!.exerciseCount,
                            ),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          LinearProgressIndicator(
                            value: s.session!.exerciseCount > 0
                                ? ((s.exercise!.position - 1) /
                                          s.session!.exerciseCount)
                                      .clamp(0, 1)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      key: ValueKey('review-content-${s.exercise?.position}'),
                      padding: const EdgeInsets.all(AppSpacing.space5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (s.exercise != null)
                            ReviewExerciseView(
                              key: ValueKey((
                                s.session!.id,
                                s.exercise!.position,
                              )),
                              cubit: cubit,
                              audio: audio,
                            ),
                          if (s.result != null &&
                              s.phase != ReviewPhase.exercise) ...[
                            const SizedBox(height: AppSpacing.space5),
                            KeyedSubtree(
                              key: _feedbackKey,
                              child: _Feedback(
                                exercise: s.exercise!,
                                result: s.result!,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  BlocBuilder<ReviewSessionCubit, ReviewState>(
                    bloc: cubit,
                    builder: (context, state) => Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('review-primary'),
                          onPressed: state.busy
                              ? null
                              : state.frozen ||
                                    state.phase == ReviewPhase.completing
                              ? cubit.retry
                              : state.phase == ReviewPhase.feedback
                              ? () {
                                  unawaited(audio.stop());
                                  cubit.next();
                                }
                              : state.canSubmit
                              ? cubit.submit
                              : null,
                          child: state.busy
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  state.frozen ||
                                          state.phase == ReviewPhase.completing
                                      ? l.vocabRetry
                                      : state.phase == ReviewPhase.feedback
                                      ? (cubit.hasNext
                                            ? l.reviewV2Continue
                                            : l.reviewV2Finish)
                                      : l.reviewV2Submit,
                                ),
                        ),
                      ),
                    ),
                  ),
                  if (s.failure != null &&
                      !s.frozen &&
                      s.phase == ReviewPhase.exercise)
                    TextButton.icon(
                      onPressed: s.busy ? null : cubit.retry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l.vocabRetry),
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

final class _Feedback extends StatelessWidget {
  const _Feedback({required this.exercise, required this.result});
  final ReviewExercise exercise;
  final ReviewAnswerResult result;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = result.correct
        ? context.appColors.success
        : Theme.of(context).colorScheme.error;
    final expected = exercise.type.choice
        ? exercise.question.options
              .where((o) => o.key == result.expectedAnswer)
              .firstOrNull
              ?.text
        : result.expectedAnswer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              result.correct ? Icons.check_circle_outline : Icons.info_outline,
              color: color,
            ),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: Text(
                result.correct ? l.reviewV2Correct : l.reviewV2Incorrect,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
        if (expected != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space3),
            child: Text(l.reviewV2Expected(expected)),
          ),
        if (result.rating != null || result.xpEarned != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space3),
            child: Text(
              [
                if (result.rating != null)
                  reviewRatingLabel(context, result.rating!),
                if (result.xpEarned != null)
                  '${result.xpEarned} ${l.reviewV2Xp}',
              ].join(' · '),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        for (final p in result.pairs)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  p.correct ? Icons.check_circle_outline : Icons.info_outline,
                  size: 20,
                  color: p.correct
                      ? context.appColors.success
                      : Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${exercise.question.words.where((w) => w.id == p.vocabularyId).firstOrNull?.word ?? ''} → ${exercise.question.options.where((o) => o.key == p.answeredKey).firstOrNull?.text ?? ''}',
                      ),
                      if (!p.correct && p.expectedKey != null)
                        Text(
                          l.reviewV2Expected(
                            exercise.question.options
                                    .where((o) => o.key == p.expectedKey)
                                    .firstOrNull
                                    ?.text ??
                                '',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        for (final word in result.wordResults) _WordResult(word: word),
      ],
    );
  }
}

final class _WordResult extends StatelessWidget {
  const _WordResult({required this.word});
  final ReviewWordResult word;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(word.word),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${vocabularyStatusLabel(context, word.statusBefore)} → ${vocabularyStatusLabel(context, word.statusAfter)}',
        ),
        if (word.nextReviewAt != null)
          Text(
            context.l10n.reviewV2NextReview(
              DateFormat.yMd(
                Localizations.localeOf(context).toLanguageTag(),
              ).format(word.nextReviewAt!),
            ),
          ),
        if (word.bonusXp != null && word.bonusXp! > 0)
          Text(
            '+${word.bonusXp} ${context.l10n.reviewV2Xp}',
            style: Theme.of(context).textTheme.labelMedium,
          ),
      ],
    ),
  );
}

final class _Summary extends StatelessWidget {
  const _Summary({required this.summary});
  final ReviewSummary summary;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.space5),
      children: [
        Icon(
          summary.status == ReviewSessionStatus.expired
              ? Icons.schedule
              : Icons.task_alt,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          summary.status == ReviewSessionStatus.expired
              ? l.reviewV2Expired
              : l.reviewV2Summary,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.space5),
        for (final (label, value) in [
          (
            l.reviewV2Correct,
            '${summary.correctCount}/${summary.answeredCount}',
          ),
          (l.reviewV2Xp, '${summary.xpEarned}'),
          (l.reviewV2Remembered, '${summary.rememberedWords}'),
          (l.reviewV2Forgotten, '${summary.forgottenWords}'),
          (l.reviewV2Unfinished, '${summary.unfinishedWords}'),
          (l.reviewV2LevelUps, '${summary.levelUps}'),
          (l.reviewV2LevelDowns, '${summary.levelDowns}'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
            child: Row(
              children: [
                Expanded(child: Text(label)),
                Text(value, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        if (summary.unfinishedWords > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
            child: Text(l.reviewV2UnfinishedNote),
          ),
        const Divider(),
        for (final word in summary.words) _WordResult(word: word),
        const SizedBox(height: AppSpacing.space4),
        FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(l.reviewV2Done),
        ),
      ],
    );
  }
}
