import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/assignment_deadline_range.dart';
import '../../domain/entities/vocabulary_models.dart';
import '../../domain/entities/word_assignment.dart';
import '../../domain/entities/word_round.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../../domain/use_cases/read_assignment_page.dart';
import '../bloc/round_read_cubit.dart';
import '../bloc/vocabulary_list_cubit.dart';
import '../widgets/assignment_date_filter.dart';
import '../widgets/assignment_status_filter.dart';
import '../widgets/assignment_summary.dart';
import '../widgets/vocabulary_widgets.dart';
import '../widgets/word_round_widgets.dart';
import 'round_words_page.dart';

final class RoundCatalogPage extends StatefulWidget {
  const RoundCatalogPage({required this.catalog, super.key});
  final VocabularyRepository catalog;
  @override
  State<RoundCatalogPage> createState() => _RoundCatalogPageState();
}

final class _RoundCatalogPageState extends State<RoundCatalogPage> {
  late final cubit = VocabularyTopicsCubit(repository: widget.catalog)..load();
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(
      context,
      title: Text(context.l10n.vocabGames),
      actions: [
        IconButton(
          tooltip: context.l10n.vocabHistory,
          icon: const Icon(Icons.history),
          onPressed: () => context.push(RoundLocations.history()),
        ),
      ],
    ),
    body: VocabularyPagedBody<VocabularyTopic>(
      cubit: cubit,
      emptyMessage: context.l10n.vocabEmptyTopics,
      header: VocabularySearchField(
        controller: search,
        onChanged: cubit.search,
        label: context.l10n.vocabSearchTopics,
      ),
      itemBuilder: (context, topic) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space4),
        child: VocabularyTopicTile(
          topic: topic,
          onTap: () => context.push(RoundLocations.words(topic.id)),
        ),
      ),
    ),
  );
}

final class RoundHistoryPage extends StatefulWidget {
  const RoundHistoryPage({
    required this.repository,
    this.topicId,
    this.wordId,
    super.key,
  });
  final MinigameRepository repository;
  final int? topicId, wordId;
  @override
  State<RoundHistoryPage> createState() => _RoundHistoryPageState();
}

final class _RoundHistoryPageState extends State<RoundHistoryPage> {
  late final cubit = RoundPageCubit<WordRound>(
    (page) => widget.repository.history(
      page: page,
      topicId: widget.topicId,
      vocabularyId: widget.wordId,
    ),
  )..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(context, title: Text(context.l10n.vocabHistory)),
    body: RoundPagedView(
      cubit: cubit,
      empty: context.l10n.vocabEmptyHistory,
      itemBuilder: (context, round) => RoundHistoryTile(
        round: round,
        onTap: () async {
          await context.push(RoundLocations.round(round.id));
          if (mounted) await cubit.load(refresh: true);
        },
      ),
    ),
  );
}

final class RoundHistoryTile extends StatelessWidget {
  const RoundHistoryTile({required this.round, required this.onTap, super.key});
  final WordRound round;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    round.word,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space3,
              runSpacing: AppSpacing.space2,
              children: [
                if (round.score != null)
                  Text(
                    '${round.score}/100',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                Text(
                  round.completed
                      ? context.l10n.roundCompleted
                      : context.l10n.roundInProgress,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: round.completed
                        ? roundFeedbackColor(context, true)
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (round.completedAt ?? round.startedAt case final date?)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.space2),
                child: Text(
                  roundDate(context, date),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.space2),
              child: Divider(height: 1),
            ),
            Wrap(
              spacing: AppSpacing.space4,
              runSpacing: AppSpacing.space2,
              children: [
                RoundReportMetric(
                  icon: Icons.check_circle_outline,
                  label: context.l10n.vocabAccuracy,
                  value: '${round.correctCount}/4',
                ),
                RoundReportMetric(
                  icon: Icons.timer_outlined,
                  label: context.l10n.vocabDuration,
                  value: '${round.durationSeconds}s',
                ),
                RoundReportMetric(
                  icon: Icons.bolt_outlined,
                  label: 'XP',
                  value: '+${round.xpEarned}',
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

final class RoundTopicHistoryPage extends StatefulWidget {
  const RoundTopicHistoryPage({
    required this.repository,
    required this.topicId,
    super.key,
  });
  final MinigameRepository repository;
  final int topicId;
  @override
  State<RoundTopicHistoryPage> createState() => _RoundTopicHistoryPageState();
}

final class _RoundTopicHistoryPageState extends State<RoundTopicHistoryPage> {
  late final cubit = RoundReadCubit(
    () => widget.repository.topicHistory(widget.topicId),
  )..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(
      context,
      title: Text(context.l10n.roundTopicHistory),
    ),
    body: VocabularyBody(
      child:
          BlocConsumer<
            RoundReadCubit<RoundTopicHistory>,
            RoundReadState<RoundTopicHistory>
          >(
            bloc: cubit,
            listener: (context, state) {
              if (roundErrorCode(state.failure) == 8001) {
                AppNotification.showError(
                  message: roundErrorMessage(context, state.failure),
                );
                context.go(RoundLocations.games);
              }
            },
            builder: (context, state) => AppErrorFeedback(
              message: state.failure == null
                  ? null
                  : roundErrorMessage(context, state.failure),
              errorIdentity: state.failure,
              child: NexLingoRefreshIndicator(
                onRefresh: cubit.load,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: [
                    if (state.data == null && state.loading)
                      const NexLingoSkeleton(rows: 4),
                    if (state.data == null && !state.loading)
                      TextButton(
                        onPressed: cubit.load,
                        child: Text(context.l10n.vocabRetry),
                      ),
                    if (state.data case final data?) ...[
                      RoundTopicProgress(data.topic),
                      if (data.averageScore != null)
                        Text(
                          '${context.l10n.roundAverageScore}: ${data.averageScore!.toStringAsFixed(1)}/100',
                        ),
                      Text(context.l10n.vocabEarnedXp(data.totalXp)),
                      if (data.frequentlyWrongWords.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.space4),
                        Text(
                          context.l10n.roundWrongWords,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        for (final word in data.frequentlyWrongWords)
                          ListTile(
                            title: Text(word.word),
                            trailing: Text('${word.wrongAnswers}'),
                            onTap: () async {
                              await context.push(RoundLocations.play(word.id));
                              if (mounted) await cubit.load();
                            },
                          ),
                      ],
                      const SizedBox(height: AppSpacing.space4),
                      for (final round in data.recentRounds)
                        RoundHistoryTile(
                          round: round,
                          onTap: () =>
                              context.push(RoundLocations.round(round.id)),
                        ),
                      TextButton.icon(
                        onPressed: () => context.push(
                          RoundLocations.history(topic: widget.topicId),
                        ),
                        icon: const Icon(Icons.history),
                        label: Text(context.l10n.vocabHistory),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
    ),
  );
}

final class WordAssignmentsPage extends StatefulWidget {
  const WordAssignmentsPage({
    required this.repository,
    this.courseId,
    this.embedded = false,
    this.onRequestExtension,
    super.key,
  });
  final MinigameRepository repository;
  final int? courseId;
  final bool embedded;
  final Future<bool> Function(BuildContext, WordAssignment)? onRequestExtension;
  @override
  State<WordAssignmentsPage> createState() => _WordAssignmentsPageState();
}

final class _WordAssignmentsPageState extends State<WordAssignmentsPage> {
  AssignmentStatusFilter filter = AssignmentStatusFilter.all;
  AssignmentDeadlineRange? deadlineRange;
  late final cubit = RoundPageCubit<WordAssignment>(
    (page) => ReadAssignmentPage(widget.repository)(
      page: page,
      filter: filter,
      courseId: widget.courseId,
      deadlineRange: deadlineRange,
    ),
  )..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final statusFilter = AssignmentStatusDropdown(
      key: const Key('assignmentStatusFilter'),
      compact: widget.embedded,
      selected: filter,
      onSelected: (selected) {
        if (filter == selected) return;
        setState(() => filter = selected);
        unawaited(cubit.reset());
      },
    );
    return Scaffold(
      appBar: widget.embedded
          ? null
          : nexLingoAppBar(context, title: Text(l.roundAssignments)),
      backgroundColor: widget.embedded ? Colors.transparent : null,
      body: RoundPagedView(
        cubit: cubit,
        empty: deadlineRange == null
            ? l.roundNoAssignments
            : l.assignmentNoDateMatches,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space3),
          child: widget.courseId == null
              ? statusFilter
              : SingleChildScrollView(
                  key: const Key('assignmentFiltersRow'),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      statusFilter,
                      const SizedBox(width: AppSpacing.space2),
                      AssignmentDateFilter(
                        selected: deadlineRange,
                        onChanged: (value) {
                          setState(() => deadlineRange = value);
                          unawaited(cubit.reset());
                        },
                      ),
                    ],
                  ),
                ),
        ),
        itemBuilder: (context, a) => AssignmentCard(
          assignment: a,
          compact: widget.embedded,
          onRequestExtension: widget.onRequestExtension == null
              ? null
              : () async {
                  final ok = await widget.onRequestExtension!(context, a);
                  if (ok && mounted) await cubit.load(refresh: true);
                },
          onTap: () async {
            await context.push(
              a.submissionStatus == 'GRADED'
                  ? RoundLocations.submission(a.courseId, a.id)
                  : RoundLocations.assignment(a.courseId, a.id),
              extra: a,
            );
            if (mounted) await cubit.load(refresh: true);
          },
        ),
      ),
    );
  }
}
