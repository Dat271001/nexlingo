import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/word_assignment.dart';
import '../../domain/entities/word_round.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../bloc/round_read_cubit.dart';
import '../widgets/assignment_summary.dart';
import '../widgets/vocabulary_widgets.dart';
import '../widgets/word_round_widgets.dart';
import 'round_words_page.dart';

/// Deep links carry assignment identity, not necessarily the module type.
final class AssignmentEntryPage extends StatefulWidget {
  const AssignmentEntryPage({
    required this.repository,
    required this.courseId,
    required this.assignmentId,
    this.initial,
    super.key,
  });
  final MinigameRepository repository;
  final int courseId, assignmentId;
  final WordAssignment? initial;
  @override
  State<AssignmentEntryPage> createState() => _AssignmentEntryPageState();
}

final class _AssignmentEntryPageState extends State<AssignmentEntryPage> {
  late final cubit = RoundReadCubit<WordAssignment>(_read)..load();
  Future<Result<WordAssignment>> _read() async {
    final initial = widget.initial;
    if (initial != null &&
        initial.id == widget.assignmentId &&
        initial.courseId == widget.courseId) {
      return Result.success(initial);
    }
    var page = 0;
    while (mounted) {
      final result = await widget.repository.assignments(page: page);
      if (result.failureOrNull case final failure?) {
        return Result.failure(failure);
      }
      final data = result.dataOrNull!;
      final assignment = data.items
          .where(
            (a) => a.id == widget.assignmentId && a.courseId == widget.courseId,
          )
          .firstOrNull;
      if (assignment != null) return Result.success(assignment);
      if (!data.hasMore || data.page != page) break;
      page++;
    }
    return const Result.failure(
      AppFailure(
        code: AppErrorCode.server,
        message: 'Assignment unavailable',
        cause: RoundFailureDetails(9005),
      ),
    );
  }

  Future<void> _open(WordAssignment assignment) async {
    final refId = assignment.refId;
    if (refId == null) return;
    final location = switch (assignment.moduleType) {
      'SPEAKING' => Uri(
        path: '/practice/speaking',
        queryParameters: {
          'scenarioId': '$refId',
          'courseId': '${assignment.courseId}',
          'assignmentId': '${assignment.id}',
          'assignmentStatus': assignment.submissionStatus ?? '',
        },
      ).toString(),
      'PRONUNCIATION' => Uri(
        path: '/practice/pronunciation/ipa/$refId',
        queryParameters: {
          'courseId': '${assignment.courseId}',
          'assignmentId': '${assignment.id}',
          'assignmentStatus': assignment.submissionStatus ?? '',
        },
      ).toString(),
      _ => null,
    };
    if (location != null) await context.push<void>(location);
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        RoundReadCubit<WordAssignment>,
        RoundReadState<WordAssignment>
      >(
        bloc: cubit,
        builder: (context, state) {
          final assignment = state.data;
          if (assignment?.moduleType == 'VOCABULARY') {
            return RoundWordsPage(
              repository: widget.repository,
              courseId: widget.courseId,
              assignmentId: widget.assignmentId,
            );
          }
          final l = context.l10n;
          final isSupported =
              assignment?.moduleType == 'SPEAKING' ||
              assignment?.moduleType == 'PRONUNCIATION';
          return Scaffold(
            appBar: nexLingoAppBar(
              context,
              title: Text(
                assignmentModuleLabel(
                  context,
                  assignment?.moduleType ?? 'VOCABULARY',
                ),
              ),
            ),
            bottomNavigationBar:
                assignment != null && isSupported && assignment.refId != null
                ? RoundFooter(
                    child: FilledButton.icon(
                      key: const Key('assignmentStartModule'),
                      onPressed: () => _open(assignment),
                      icon: Icon(
                        assignment.moduleType == 'SPEAKING'
                            ? Icons.mic_none_rounded
                            : Icons.record_voice_over_outlined,
                      ),
                      label: Text(
                        assignment.moduleType == 'SPEAKING'
                            ? l.roundStartSpeaking
                            : l.roundStartPronunciation,
                      ),
                    ),
                  )
                : null,
            body: VocabularyBody(
              child: AppErrorFeedback(
                message: state.failure == null
                    ? null
                    : roundErrorMessage(context, state.failure),
                errorIdentity: state.failure,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: [
                    if (state.loading && assignment == null)
                      const NexLingoSkeleton(rows: 4),
                    if (state.failure != null)
                      TextButton(
                        onPressed: cubit.load,
                        child: Text(l.vocabRetry),
                      ),
                    if (assignment != null) ...[
                      AssignmentSummary(
                        title: assignment.title,
                        moduleType: assignment.moduleType,
                        courseName: assignment.courseName,
                        description: assignment.description,
                        deadline: assignment.deadlineAt,
                        status: assignment.submissionStatus,
                      ),
                      if (!isSupported) Text(l.roundUnsupportedAssignment),
                      if (assignment.submissionStatus != null)
                        TextButton.icon(
                          onPressed: () => context.push(
                            RoundLocations.submission(
                              widget.courseId,
                              widget.assignmentId,
                            ),
                          ),
                          icon: const Icon(Icons.assignment_outlined),
                          label: Text(l.roundSubmission),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );
}
