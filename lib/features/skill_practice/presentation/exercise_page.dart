import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../domain/exercise_audio.dart';
import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';
import 'exercise_cubit.dart';
import 'exercise_presentation.dart';
import 'exercise_question.dart';
import 'exercise_question_picker.dart';
import 'exercise_result_view.dart';
import 'listening_controls.dart';
import 'listening_cubit.dart';

final class ExercisePageView extends StatefulWidget {
  const ExercisePageView({
    required this.repository,
    required this.store,
    required this.exerciseId,
    required this.createAudio,
    this.assignment,
    this.initialSkill,
    this.onCompleted,
    super.key,
  });
  final SkillExerciseRepository repository;
  final ExerciseDraftStore store;
  final int exerciseId;
  final ExerciseAssignment? assignment;
  final ExerciseSkill? initialSkill;
  final ExerciseAudio Function() createAudio;
  final VoidCallback? onCompleted;
  @override
  State<ExercisePageView> createState() => _ExercisePageViewState();
}

final class _ExercisePageViewState extends State<ExercisePageView> {
  late final cubit = ExerciseCubit(
    widget.repository,
    widget.store,
    widget.exerciseId,
    assignment: widget.assignment,
  )..load();
  ListeningCubit? audio;
  int? audioAttempt;
  bool confirming = false;
  bool pickingQuestion = false;

  void selectQuestion(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    cubit.select(index);
  }

  Future<void> pickQuestion() async {
    if (pickingQuestion || cubit.state.sending) return;
    final state = cubit.state, attempt = cubit.state.draft?.attempt;
    if (attempt == null || state.result != null) return;
    pickingQuestion = true;
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final index = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: BoxConstraints(
          maxWidth: ContentConstraints.readableMaxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        builder: (_) => ExerciseQuestionPicker(
          positions: [for (final item in attempt.items) item.position],
          unanswered: state.unanswered.toSet(),
          selected: state.index,
        ),
      );
      if (mounted &&
          index != null &&
          cubit.state.draft?.attempt.id == attempt.id) {
        selectQuestion(index);
      }
    } finally {
      pickingQuestion = false;
    }
  }

  @override
  void dispose() {
    unawaited(audio?.close());
    unawaited(cubit.close());
    super.dispose();
  }

  Future<void> confirm() async {
    if (confirming || !cubit.state.canSubmit) return;
    confirming = true;
    FocusManager.instance.primaryFocus?.unfocus();
    await audio?.pause();
    if (!mounted) return;
    final l = context.l10n;
    try {
      final answer = await showNexLingoDialog(
        context: context,
        title: l.rlgSubmitTitle,
        message: widget.assignment == null
            ? l.rlgSubmitBody
            : '${l.rlgFirstAttempt}\n${l.rlgSubmitBody}',
        primaryLabel: l.rlgSubmit,
        secondaryLabel: l.rlgCancel,
        icon: Icons.send_outlined,
        primaryKey: const Key('confirmExerciseSubmit'),
      );
      if (answer == NexLingoDialogResult.primary && mounted) {
        await cubit.submit();
      }
    } finally {
      confirming = false;
    }
  }

  int? completedAttempt;
  void changed(ExerciseState state) {
    final attempt = state.draft?.attempt;
    if (attempt != null &&
        attempt.id != audioAttempt &&
        attempt.skill == ExerciseSkill.listening &&
        attempt.audioUrl != null) {
      unawaited(audio?.close());
      audioAttempt = attempt.id;
      audio = ListeningCubit(
        widget.createAudio(),
        attempt.audioUrl!,
        cubit.recordListen,
      );
    }
    if (state.result != null && completedAttempt != state.result!.attemptId) {
      completedAttempt = state.result!.attemptId;
      unawaited(audio?.pause());
      widget.onCompleted?.call();
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<ExerciseCubit, ExerciseState>(
    bloc: cubit,
    listener: (_, state) => changed(state),
    builder: (context, state) {
      final l = context.l10n,
          theme = Theme.of(context),
          draft = state.draft,
          result = state.result;
      final attempt = draft?.attempt;
      final skill = attempt?.skill ?? widget.initialSkill;
      final assignment = draft?.assignment ?? widget.assignment;
      final busy = state.sending || state.linking;
      return PopScope(
        canPop: !busy,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && busy) {
            AppNotification.showError(message: l.rlgBusyExit);
          }
        },
        child: Scaffold(
          appBar: nexLingoAppBar(
            context,
            leading: BackButton(
              onPressed: () {
                if (busy) {
                  AppNotification.showError(message: l.rlgBusyExit);
                } else {
                  closeExercise(context, skill: skill);
                }
              },
            ),
            title: Text(
              result != null
                  ? l.rlgResults
                  : skill == null
                  ? l.practiceTitle
                  : exerciseSkillLabel(context, skill),
            ),
          ),
          bottomNavigationBar: attempt == null && result == null
              ? null
              : SafeArea(
                  top: false,
                  child: _width(
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (result != null) ...[
                            if (assignment != null && !state.linked) ...[
                              Text(
                                l.rlgLinkPending,
                                style: theme.textTheme.bodySmall,
                              ),
                              TextButton(
                                onPressed: busy ? null : cubit.linkAssignment,
                                child: Text(l.rlgLinkRetry),
                              ),
                            ],
                            Row(
                              children: [
                                if (assignment == null ||
                                    state.linked ||
                                    state.assignmentAttemptRejected)
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: busy ? null : cubit.restart,
                                      icon: const Icon(Icons.replay_rounded),
                                      label: Text(l.rlgReplay),
                                    ),
                                  ),
                                if (assignment == null ||
                                    state.linked ||
                                    state.assignmentAttemptRejected)
                                  const SizedBox(width: AppSpacing.space3),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: busy
                                        ? null
                                        : () => closeExercise(
                                            context,
                                            skill:
                                                attempt?.skill ?? result.skill,
                                          ),
                                    child: Text(l.rlgDone),
                                  ),
                                ),
                              ],
                            ),
                          ] else if (state.invalidated) ...[
                            if (state.failure?.cause case ExerciseFailure(
                              code: 9208 || 9205,
                            ))
                              FilledButton(
                                onPressed: cubit.restart,
                                child: Text(l.rlgReplay),
                              ),
                            TextButton(
                              onPressed: () =>
                                  closeExercise(context, skill: attempt?.skill),
                              child: Text(l.rlgCatalog),
                            ),
                          ] else
                            FilledButton(
                              key: const Key('exerciseSubmit'),
                              onPressed: state.loading || state.sending
                                  ? null
                                  : draft!.frozen != null
                                  ? cubit.retry
                                  : state.canSubmit
                                  ? confirm
                                  : null,
                              child: state.sending
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      draft!.frozen == null
                                          ? l.rlgSubmit
                                          : l.rlgRetrySubmit,
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
          body: _width(
            AppErrorFeedback(
              message: state.storageFailure != null
                  ? l.rlgStorageError
                  : state.failure == null
                  ? null
                  : exerciseError(context, state.failure),
              errorIdentity: state.storageFailure ?? state.failure,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(AppSpacing.space4),
                children: [
                  if (state.loading && attempt == null)
                    const NexLingoSkeleton(rows: 5),
                  if (attempt == null && result == null && !state.loading) ...[
                    if (state.invalidated)
                      Text(exerciseError(context, state.failure)),
                    if (state.invalidated && assignment == null)
                      FilledButton(
                        onPressed: cubit.restart,
                        child: Text(l.rlgReplay),
                      ),
                    TextButton(
                      onPressed: state.invalidated
                          ? () => closeExercise(context, skill: attempt?.skill)
                          : cubit.retry,
                      child: Text(
                        state.invalidated ? l.rlgCatalog : l.tryAgain,
                      ),
                    ),
                  ],
                  if (result != null)
                    ExerciseResultView(result: result)
                  else if (attempt != null) ...[
                    if (state.invalidated)
                      Text(exerciseError(context, state.failure))
                    else if (draft!.frozen != null) ...[
                      Text(l.rlgPending),
                      const SizedBox(height: AppSpacing.space3),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            attempt.title,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space3,
                            vertical: AppSpacing.space1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppRadius.small,
                            ),
                          ),
                          child: Text(
                            attempt.cefr,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (attempt.grammarPoint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.space2),
                        child: Text(
                          attempt.grammarPoint!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    if (audio != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.space4),
                        child: ListeningControls(
                          cubit: audio!,
                          listenCount: draft!.listenCount,
                          recommended: attempt.maxListens ?? 2,
                          durationSeconds: attempt.audioSeconds,
                          enabled: state.editable,
                        ),
                      ),
                    if (assignment != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.space2),
                        child: Text(
                          l.rlgFirstAttempt,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.space4),
                    LinearProgressIndicator(
                      key: const Key('exerciseProgress'),
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      semanticsLabel: l.rlgAnswered(
                        attempt.items.length - state.unanswered.length,
                        attempt.items.length,
                      ),
                      value:
                          (attempt.items.length - state.unanswered.length) /
                          attempt.items.length,
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    if (attempt.skill != ExerciseSkill.listening &&
                        attempt.passage != null)
                      ExpansionTile(
                        key: ValueKey('passage-${attempt.id}'),
                        initiallyExpanded: true,
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space4,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          AppSpacing.space4,
                          0,
                          AppSpacing.space4,
                          AppSpacing.space4,
                        ),
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: .04,
                        ),
                        collapsedBackgroundColor: theme.colorScheme.primary
                            .withValues(alpha: .04),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.large),
                        ),
                        collapsedShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.large),
                        ),
                        clipBehavior: Clip.antiAlias,
                        title: Text(
                          attempt.skill == ExerciseSkill.grammar
                              ? l.rlgRule
                              : l.rlgPassage,
                          style: theme.textTheme.titleSmall,
                        ),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SelectableText(
                              attempt.passage!,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (attempt.skill != ExerciseSkill.listening &&
                        attempt.passage != null)
                      const SizedBox(height: AppSpacing.space4),
                    ExerciseQuestion(
                      key: ValueKey(attempt.items[state.index].id),
                      item: attempt.items[state.index],
                      skill: attempt.skill,
                      answer: draft!.answers[attempt.items[state.index].id],
                      enabled: state.editable,
                      navigation: TextButton.icon(
                        key: const Key('exerciseQuestionPicker'),
                        onPressed: busy ? null : pickQuestion,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space2,
                          ),
                        ),
                        icon: const Icon(Icons.grid_view_rounded, size: 18),
                        label: Text(l.rlgQuestions),
                      ),
                      onChanged: (answer) =>
                          cubit.answer(attempt.items[state.index].id, answer),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).previousPageTooltip,
                          onPressed: state.index > 0
                              ? () => selectQuestion(state.index - 1)
                              : null,
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).nextPageTooltip,
                          onPressed: state.index + 1 < attempt.items.length
                              ? () => selectQuestion(state.index + 1)
                              : null,
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget _width(Widget child) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ContentConstraints.readableMaxWidth,
      ),
      child: child,
    ),
  );
}
