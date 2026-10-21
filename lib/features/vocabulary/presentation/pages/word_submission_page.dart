import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/entities/word_assignment.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../bloc/round_read_cubit.dart';
import '../bloc/vocabulary_audio_cubit.dart';
import '../widgets/vocabulary_route_scope.dart';
import '../widgets/vocabulary_widgets.dart';
import '../widgets/word_round_widgets.dart';
import 'round_words_page.dart';

final class WordSubmissionPage extends StatefulWidget {
  const WordSubmissionPage({
    required this.repository,
    required this.courseId,
    required this.assignmentId,
    required this.playbackRepository,
    super.key,
  });
  final MinigameRepository repository;
  final int courseId, assignmentId;
  final AudioPlaybackRepository playbackRepository;
  @override
  State<WordSubmissionPage> createState() => _WordSubmissionPageState();
}

final class _WordSubmissionPageState extends State<WordSubmissionPage> {
  late final cubit = RoundReadCubit(
    () => widget.repository.submission(widget.courseId, widget.assignmentId),
  )..load();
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
    child: Scaffold(
      appBar: nexLingoAppBar(
        context,
        title: Text(context.l10n.roundSubmission),
      ),
      body: VocabularyBody(
        child:
            BlocConsumer<
              RoundReadCubit<WordSubmission>,
              RoundReadState<WordSubmission>
            >(
              bloc: cubit,
              listener: (context, state) {
                if ({
                  9005,
                  9007,
                  9008,
                }.contains(roundErrorCode(state.failure))) {
                  AppNotification.showError(
                    message: roundErrorMessage(context, state.failure),
                  );
                  context.go(RoundLocations.assignments);
                }
              },
              builder: (context, state) {
                final l = context.l10n, code = roundErrorCode(state.failure);
                return AppErrorFeedback(
                  message: state.failure == null || code == 9006
                      ? null
                      : roundErrorMessage(context, state.failure),
                  errorIdentity: state.failure,
                  child: RefreshIndicator(
                    onRefresh: cubit.load,
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      children: [
                        if (state.data == null && state.loading)
                          const NexLingoSkeleton(rows: 4),
                        if (code == 9006) Text(l.roundNotSubmitted),
                        if (code == 9013)
                          TextButton(
                            onPressed: () => context.push('/premium'),
                            child: Text(l.roundUpgrade),
                          ),
                        if (state.data == null &&
                            !state.loading &&
                            code != 9006)
                          TextButton(
                            onPressed: cubit.load,
                            child: Text(l.vocabRetry),
                          ),
                        if (state.data case final s?) ...[
                          Text(
                            roundSubmissionStatus(context, s.status),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (s.submittedAt != null)
                            Text(roundDate(context, s.submittedAt!)),
                          if (s.averageScore ?? s.overallScore
                              case final score?)
                            Text('${l.roundAverageScore}: $score/100'),
                          if (s.durationSeconds != null)
                            Text('${l.vocabDuration}: ${s.durationSeconds}s'),
                          if (s.wordCount != null)
                            Text(l.vocabWordCount(s.wordCount!)),
                          if (s.status == 'GRADED') ...[
                            const SizedBox(height: AppSpacing.space5),
                            Text(
                              l.roundTeacherFeedback,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (s.teacherScore != null)
                              Text('${s.teacherScore}/100'),
                            if (s.teacherComment != null)
                              Text(s.teacherComment!),
                            if (s.commentedAt != null)
                              Text(roundDate(context, s.commentedAt!)),
                            if (s.teacherAudioUrl != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: VocabularyAudioButton(
                                  audio: audio,
                                  actionKey: 'teacherAudio',
                                  label: l.vocabPlay,
                                  url: s.teacherAudioUrl,
                                ),
                              ),
                          ],
                          const SizedBox(height: AppSpacing.space4),
                          for (final word in s.words ?? <SubmittedWord>[])
                            Card(
                              child: ListTile(
                                title: Text(word.word),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${l.roundAttempts}: ${word.attempts}',
                                    ),
                                    if (word.completedAt != null)
                                      Text(
                                        roundDate(context, word.completedAt!),
                                      ),
                                    if (word.wrongGameTypes.isNotEmpty)
                                      Text(
                                        word.wrongGameTypes
                                            .map((type) {
                                              final game = MiniGameType.values
                                                  .where(
                                                    (g) =>
                                                        g.backendValue == type,
                                                  )
                                                  .firstOrNull;
                                              return game == null
                                                  ? type
                                                  : vocabularyGameLabel(
                                                      context,
                                                      game,
                                                    );
                                            })
                                            .join(', '),
                                      ),
                                  ],
                                ),
                                trailing: Text('${word.score}/100'),
                                onTap: () => context.push(
                                  RoundLocations.round(word.roundId),
                                ),
                              ),
                            ),
                        ],
                        VocabularyAudioFailure(audio: audio),
                      ],
                    ),
                  ),
                );
              },
            ),
      ),
    ),
  );
}
