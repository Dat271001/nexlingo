import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_question_view.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

final class VocabularyGamesPage extends StatelessWidget {
  const VocabularyGamesPage({this.topicId, super.key});
  final int? topicId;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.vocabGames)),
    body: VocabularyBody(
      child: ListView(
        padding: ContentConstraints.pagePadding(
          MediaQuery.sizeOf(context).width,
        ),
        children: [
          for (final type in MiniGameType.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(vocabularyGameIcon(type)),
              title: Text(vocabularyGameLabel(context, type)),
              subtitle: Text(vocabularyGameDescription(context, type)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                Uri(
                  path: AppRoutes.vocabularyGame(type.backendValue),
                  queryParameters: {if (topicId != null) 'topicId': '$topicId'},
                ).toString(),
              ),
            ),
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.vocabularyGameHistory),
            icon: const Icon(Icons.history),
            label: Text(context.l10n.vocabHistory),
          ),
        ],
      ),
    ),
  );
}

final class MiniGamePage extends StatefulWidget {
  const MiniGamePage({
    required this.repository,
    required this.playbackRepository,
    required this.gameType,
    this.topicId,
    this.wordId,
    super.key,
  });
  final VocabularyRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final MiniGameType gameType;
  final int? topicId, wordId;
  @override
  State<MiniGamePage> createState() => _MiniGamePageState();
}

final class _MiniGamePageState extends State<MiniGamePage> {
  late final cubit = MiniGameCubit(
    repository: widget.repository,
    gameType: widget.gameType,
    topicId: widget.topicId,
    wordId: widget.wordId,
  )..load();
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  final announcedResults = <int>{};
  String get _gamesLocation => Uri(
    path: AppRoutes.vocabularyGames,
    queryParameters: {
      if (widget.topicId != null) 'topicId': '${widget.topicId}',
    },
  ).toString();
  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(audio.close());
    super.dispose();
  }

  void _next() {
    unawaited(audio.stop());
    cubit.next();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<MiniGameCubit, MiniGameState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.receipt?.levelUp == true &&
              announcedResults.add(state.answerCount)) {
            unawaited(
              showNexLingoDialog(
                context: context,
                title: context.l10n.vocabLevelUp,
                message: context.l10n.vocabLevelUpMessage,
                primaryLabel: context.l10n.vocabDone,
              ),
            );
          }
        },
        builder: (context, state) => VocabularySessionFrame(
          title: vocabularyGameLabel(context, widget.gameType),
          fallbackRoute: _gamesLocation,
          audio: audio,
          active:
              state.current != null && state.status != MiniGameStatus.complete,
          pending:
              state.status == MiniGameStatus.submitting ||
              (state.status == MiniGameStatus.failure && state.current != null),
          onPause: cubit.pause,
          onResume: cubit.resume,
          child: _content(context, state),
        ),
      );
  Widget _content(BuildContext context, MiniGameState state) {
    if (state.status == MiniGameStatus.initial ||
        state.status == MiniGameStatus.loading) {
      return const AppLoadingIndicator();
    }
    if (state.status == MiniGameStatus.complete) {
      return VocabularySessionResult(
        count: state.answerCount,
        backLabel: context.l10n.vocabBackToGames,
        fallbackRoute: _gamesLocation,
        xp: state.hasXp ? state.earnedXp : null,
        accuracy: state.answerCount == 0
            ? null
            : state.correctCount / state.answerCount,
        onAgain: () {
          announcedResults.clear();
          unawaited(cubit.load());
        },
      );
    }
    final question = state.current;
    if (question == null) {
      return VocabularyNotice(
        message: state.failure == null
            ? context.l10n.vocabEmptyGame
            : context.l10n.vocabLoadError,
        error: state.failure != null,
        onRetry: cubit.load,
      );
    }
    final answer = question is MatchingFlashQuestion
        ? question.pairs.where((w) => w.id == state.selectedWordId).firstOrNull
        : question.target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.vocabSessionProgress(
            state.index + 1,
            state.questions.length,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        LinearProgressIndicator(value: state.index / state.questions.length),
        const SizedBox(height: AppSpacing.space5),
        Text(vocabularyGameDescription(context, widget.gameType)),
        const SizedBox(height: AppSpacing.space5),
        BlocBuilder<VocabularyAudioCubit, VocabularyAudioState>(
          bloc: audio,
          builder: (context, audioState) => AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: MiniGameQuestionView(
              key: ValueKey(question),
              question: question,
              locked: !state.canAnswer,
              selectedOptionId: state.selectedOptionId,
              selectedTileIndices: state.tileIndices,
              selectedWordId: state.selectedWordId,
              selectedMeaningId: state.selectedMeaningId,
              matchedWordIds: state.matched,
              isCorrect: state.isCorrect,
              onChoose: cubit.choose,
              onSelectTile: cubit.selectTile,
              onRemoveTile: cubit.removeTile,
              onReset: cubit.resetTiles,
              onCheck: cubit.check,
              onSelectWord: cubit.selectWord,
              onSelectMeaning: cubit.selectMeaning,
              audioBusy: audioState.status == VocabularyAudioStatus.loading,
              onReplay: question is ListenChooseQuestion
                  ? () => audio.play(
                      'vocabGame-${question.target.id}',
                      question.audioUrl,
                    )
                  : null,
            ),
          ),
        ),
        if (state.isCorrect != null) ...[
          const SizedBox(height: AppSpacing.space5),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  state.isCorrect!
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isCorrect!
                            ? context.l10n.vocabCorrect
                            : context.l10n.vocabIncorrect,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (!state.isCorrect! && answer != null)
                        Text(
                          '${context.l10n.vocabCorrectAnswer}: ${answer.word}${question is MatchingFlashQuestion ? ' - ${answer.definitionVi}' : ''}',
                        ),
                      if (answer?.definitionVi != null &&
                          question is! MatchingFlashQuestion)
                        Text(answer!.definitionVi!),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.status == MiniGameStatus.submitting) ...[
          const SizedBox(height: AppSpacing.space3),
          const LinearProgressIndicator(),
          Text(context.l10n.vocabSubmitting),
        ],
        if (state.status == MiniGameStatus.failure)
          VocabularyNotice(
            message: context.l10n.vocabSubmitError,
            error: true,
            onRetry: cubit.retry,
          ),
        if (state.receipt?.xpEarned != null)
          Text(context.l10n.vocabEarnedXp(state.receipt!.xpEarned!)),
        if (state.receipt?.currentStreak != null)
          Text(context.l10n.vocabStreakDays(state.receipt!.currentStreak!)),
        if (state.receipt?.newVocabularyStatus != null)
          Text(
            vocabularyStatusLabel(context, state.receipt!.newVocabularyStatus!),
          ),
        if (state.status == MiniGameStatus.submitted)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space5),
            child: FilledButton.icon(
              key: const Key('vocabNext'),
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward),
              label: Text(context.l10n.vocabNext),
            ),
          ),
      ],
    );
  }
}
