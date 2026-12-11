import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/word_round.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../bloc/round_words_cubit.dart';
import '../widgets/assignment_summary.dart';
import '../widgets/vocabulary_widgets.dart';
import '../widgets/word_round_widgets.dart';

abstract final class RoundLocations {
  static const games = '/learning/vocabulary/games';
  static const assignments = '/learning/assignments';
  static String words(int topic) => '$games/topic/$topic';
  static String play(int word) => '$games/word/$word';
  static String round(
    int id, {
    bool showGreeting = true,
    bool resultEntry = false,
  }) => Uri(
    path: '$games/round/$id',
    queryParameters: showGreeting && !resultEntry
        ? null
        : {
            if (!showGreeting) 'showGreeting': 'false',
            if (resultEntry) 'view': 'result',
          },
  ).toString();
  static String assignment(int course, int id) => '$assignments/$course/$id';
  static String submission(int course, int id) =>
      '${assignment(course, id)}/submission';
  static String history({int? topic, int? word}) => Uri(
    path: '$games/history',
    queryParameters: {
      if (topic != null) 'topicId': '$topic',
      if (word != null) 'wordId': '$word',
    },
  ).toString();
  static String topicHistory(int id) => '$games/topic/$id/history';
}

final class RoundWordsPage extends StatefulWidget {
  const RoundWordsPage({
    required this.repository,
    this.topicId,
    this.courseId,
    this.assignmentId,
    super.key,
  });
  final MinigameRepository repository;
  final int? topicId, courseId, assignmentId;
  @override
  State<RoundWordsPage> createState() => _RoundWordsPageState();
}

final class _RoundWordsPageState extends State<RoundWordsPage> {
  late final cubit = RoundWordsCubit(
    widget.repository,
    topicId: widget.topicId,
    courseId: widget.courseId,
    assignmentId: widget.assignmentId,
  )..load();
  final keys = <int, GlobalKey>{};
  bool opening = false;
  int? openingWord;
  int submitted = 0;
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  Future<void> _play(int id) async {
    if (opening || !cubit.state.canPlay) return;
    setState(() {
      opening = true;
      openingWord = id;
    });
    await context.push<int>(RoundLocations.play(id));
    if (!mounted) return;
    await cubit.load();
    if (mounted) {
      setState(() {
        opening = false;
        openingWord = null;
      });
    }
  }

  void _listen(BuildContext context, RoundWordsState state) {
    if (state.submitted > submitted) {
      submitted = state.submitted;
      unawaited(
        context.push(
          RoundLocations.submission(widget.courseId!, widget.assignmentId!),
        ),
      );
    }
    final code = roundErrorCode(state.failure);
    if ({8001, 9005, 9007, 9008}.contains(code)) {
      AppNotification.showError(
        message: roundErrorMessage(context, state.failure),
      );
      context.go(
        widget.assignmentId == null
            ? RoundLocations.games
            : RoundLocations.assignments,
      );
      return;
    }
    if (state.missing.isNotEmpty && !state.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final id = state.data?.words
            .where((w) => state.missing.contains(w.id))
            .firstOrNull
            ?.id;
        final target = keys[id]?.currentContext;
        if (target != null) {
          unawaited(
            Scrollable.ensureVisible(
              target,
              alignment: .15,
              duration: AppMotion.duration(context, AppMotion.component),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<RoundWordsCubit, RoundWordsState>(
    bloc: cubit,
    listener: _listen,
    builder: (context, state) {
      final l = context.l10n, data = state.data, a = data?.assignment;
      return Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(
            widget.assignmentId == null
                ? l.roundWords
                : l.roundVocabularyModule,
          ),
          actions: [
            if (data != null)
              IconButton(
                tooltip: l.vocabHistory,
                icon: const Icon(Icons.history),
                onPressed: () =>
                    context.push(RoundLocations.topicHistory(data.topic.id)),
              ),
          ],
        ),
        bottomNavigationBar:
            data == null && roundErrorCode(state.failure) != 9013
            ? null
            : RoundFooter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (a == null && data?.nextVocabularyId != null)
                      FilledButton.icon(
                        key: const Key('roundNextWord'),
                        onPressed: opening
                            ? null
                            : () => _play(data!.nextVocabularyId!),
                        icon: opening
                            ? const RoundSpinner()
                            : const Icon(Icons.play_arrow),
                        label: Text(l.roundNextWord),
                      ),
                    if (a != null) ...[
                      if (a.submissionStatus != null)
                        TextButton.icon(
                          onPressed: state.submitting
                              ? null
                              : () => context.push(
                                  RoundLocations.submission(
                                    widget.courseId!,
                                    widget.assignmentId!,
                                  ),
                                ),
                          icon: const Icon(Icons.fact_check_outlined),
                          label: Text(l.roundSubmission),
                        ),
                      FilledButton.icon(
                        key: const Key('roundSubmitAssignment'),
                        onPressed: state.canSubmit && !opening
                            ? cubit.submit
                            : null,
                        icon: state.submitting
                            ? const RoundSpinner()
                            : const Icon(Icons.send_outlined),
                        label: Text(
                          a.submissionStatus == null
                              ? l.roundSubmit
                              : l.roundResubmit,
                        ),
                      ),
                    ],
                    if (roundErrorCode(state.failure) == 9013)
                      TextButton(
                        onPressed: () => context.push('/premium'),
                        child: Text(l.roundUpgrade),
                      ),
                  ],
                ),
              ),
        body: VocabularyBody(
          child: AppErrorFeedback(
            message: state.failure == null
                ? null
                : roundErrorMessage(context, state.failure),
            errorIdentity: state.failure,
            child: NexLingoRefreshIndicator(
              onRefresh: cubit.load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (data == null && state.loading)
                      const NexLingoSkeleton(rows: 5),
                    if (data == null && !state.loading)
                      TextButton.icon(
                        onPressed: cubit.load,
                        icon: const Icon(Icons.refresh),
                        label: Text(l.vocabRetry),
                      ),
                    if (data != null) ...[
                      if (a != null) ...[
                        AssignmentSummary(
                          title: a.title,
                          deadline: a.deadlineAt,
                          status: a.submissionStatus,
                        ),
                        if (data.topic.replayNeeded != null &&
                            data.topic.replayNeeded! > 0)
                          Text(
                            '${l.roundReplayNeeded}: ${data.topic.replayNeeded}',
                          ),
                        if (!a.available)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.space3,
                            ),
                            child: Text(l.roundUnavailable),
                          ),
                        const SizedBox(height: AppSpacing.space4),
                      ],
                      RoundTopicProgress(data.topic),
                      if (data.words.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.space12,
                          ),
                          child: Text(
                            l.vocabEmptyWords,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      for (final word in data.words)
                        Card(
                          key: keys.putIfAbsent(word.id, GlobalKey.new),
                          color: state.missing.contains(word.id)
                              ? Theme.of(context).colorScheme.errorContainer
                              : null,
                          child: ListTile(
                            key: ValueKey('roundWord-${word.id}'),
                            leading: SizedBox.square(
                              dimension: 48,
                              child: VocabularyImage(
                                url: word.imageUrl,
                                aspectRatio: 1,
                              ),
                            ),
                            title: Text(word.word),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                VocabularyWordTypes(
                                  partsOfSpeech: word.partsOfSpeech,
                                ),
                                Text(roundWordStatus(context, word.status)),
                                if (word.lastScore != null)
                                  Text(l.vocabGameScore(word.lastScore!)),
                                if (word.status == WordPlayStatus.replayNeeded)
                                  Text(l.roundReplayReason),
                              ],
                            ),
                            trailing: openingWord == word.id
                                ? const RoundSpinner()
                                : const Icon(Icons.chevron_right),
                            onTap:
                                state.canPlay && !opening && !state.submitting
                                ? () => _play(word.id)
                                : null,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
