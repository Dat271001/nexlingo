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
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

import '../../domain/entities/word_assignment.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../bloc/round_read_cubit.dart';
import '../bloc/vocabulary_audio_cubit.dart';
import '../widgets/vocabulary_route_scope.dart';
import '../widgets/vocabulary_widgets.dart';
import '../widgets/word_round_widgets.dart';
import '../widgets/word_submission_report.dart';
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
                  child: NexLingoRefreshIndicator(
                    onRefresh: cubit.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      children: [
                        if (state.data == null && state.loading)
                          const WordSubmissionSkeleton(),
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
                        if (state.data case final s?)
                          WordSubmissionReport(
                            submission: s,
                            audio: audio,
                            onOpenRound: (id) => context.push(
                              RoundLocations.round(
                                id,
                                showGreeting: false,
                                resultEntry: true,
                              ),
                            ),
                          ),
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
