import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/round_read_cubit.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';
import 'exercise_presentation.dart';
import 'exercise_result_view.dart';

final class ExerciseResultPage extends StatefulWidget {
  const ExerciseResultPage({
    required this.repository,
    required this.attemptId,
    super.key,
  });
  final SkillExerciseRepository repository;
  final int attemptId;
  @override
  State<ExerciseResultPage> createState() => _ExerciseResultPageState();
}

final class _ExerciseResultPageState extends State<ExerciseResultPage> {
  late final cubit = RoundReadCubit<ExerciseResult>(
    () => widget.repository.result(widget.attemptId),
  )..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        RoundReadCubit<ExerciseResult>,
        RoundReadState<ExerciseResult>
      >(
        bloc: cubit,
        builder: (context, state) => Scaffold(
          appBar: nexLingoAppBar(
            context,
            title: Text(context.l10n.rlgResults),
            leading: BackButton(
              onPressed: () => closeExercise(context, skill: state.data?.skill),
            ),
          ),
          bottomNavigationBar: state.data == null
              ? null
              : SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.readableMaxWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => context.pushReplacement(
                                  ExerciseLocations.attempt(
                                    state.data!.exerciseId,
                                    skill: state.data!.skill,
                                  ),
                                ),
                                icon: const Icon(Icons.replay_rounded),
                                label: Text(context.l10n.rlgReplay),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => closeExercise(
                                  context,
                                  skill: state.data!.skill,
                                ),
                                child: Text(context.l10n.rlgDone),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.readableMaxWidth,
              ),
              child: AppErrorFeedback(
                message: state.failure == null
                    ? null
                    : exerciseError(context, state.failure),
                errorIdentity: state.failure,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: [
                    if (state.data == null && state.loading)
                      const ExerciseResultSkeleton(),
                    if (state.failure != null)
                      TextButton(
                        onPressed:
                            state.failure?.cause is ExerciseFailure &&
                                (state.failure!.cause! as ExerciseFailure)
                                    .invalidatesAttempt
                            ? () => closeExercise(context)
                            : cubit.load,
                        child: Text(
                          state.failure?.cause is ExerciseFailure &&
                                  (state.failure!.cause! as ExerciseFailure)
                                      .invalidatesAttempt
                              ? context.l10n.rlgCatalog
                              : context.l10n.tryAgain,
                        ),
                      ),
                    if (state.data case final result?)
                      ExerciseResultView(result: result),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
