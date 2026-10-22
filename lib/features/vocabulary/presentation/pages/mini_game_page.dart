import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_controls.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_question_view.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_reaction.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_stage.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_game_card.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_games_app_bar.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';

final class VocabularyGamesPage extends StatelessWidget {
  const VocabularyGamesPage({this.topicId, super.key});
  final int? topicId;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: vocabularyGamesAppBar(
      context,
      context.l10n.vocabGames,
      action: IconButton(
        key: const Key('vocabGameHistoryAction'),
        tooltip: context.l10n.vocabHistory,
        onPressed: () => context.push(AppRoutes.vocabularyGameHistory),
        icon: const Icon(Icons.history_rounded),
      ),
    ),
    body: VocabularyBody(
      child: ListView(
        padding: ContentConstraints.pagePadding(
          MediaQuery.sizeOf(context).width,
        ),
        children: [
          for (final type in MiniGameType.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: VocabularyGameCard(
                key: ValueKey('vocabGame-${type.name}'),
                type: type,
                onTap: () => context.push(
                  Uri(
                    path: AppRoutes.vocabularyGame(type.backendValue),
                    queryParameters: {
                      if (topicId != null) 'topicId': '$topicId',
                    },
                  ).toString(),
                ),
              ),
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
  bool _showingInfo = false;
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cubit.reducedMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<MiniGameCubit, MiniGameState>(
    bloc: cubit,
    buildWhen: (previous, current) =>
        previous.current != current.current ||
        _stage(previous) != _stage(current),
    listenWhen: (previous, current) =>
        previous.answerCount != current.answerCount,
    listener: (context, state) {
      unawaited(audio.stop());
    },
    builder: (context, state) => VocabularySessionFrame(
      title: vocabularyGameLabel(context, widget.gameType),
      fallbackRoute: _gamesLocation,
      audio: audio,
      active: state.current != null && state.status != MiniGameStatus.complete,
      pending: false,
      onPause: cubit.pause,
      onResume: _resume,
      overlay: MiniGameReaction(cubit: cubit),
      scrollResetKey: state.current,
      header: state.current != null && state.status != MiniGameStatus.complete
          ? Padding(
              padding: ContentConstraints.pagePadding(
                MediaQuery.sizeOf(context).width,
              ).copyWith(bottom: 0),
              child: MiniGameProgress(cubit: cubit),
            )
          : null,
      footer: _footer(context, state),
      child: _content(context, state),
    ),
  );

  MiniGameStatus _stage(MiniGameState state) =>
      state.status == MiniGameStatus.feedback
      ? MiniGameStatus.ready
      : state.status;

  Widget? _footer(BuildContext context, MiniGameState state) {
    if (state.status == MiniGameStatus.complete) {
      return MiniGameFooter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              key: const Key('vocabSessionAgain'),
              onPressed: cubit.load,
              icon: const Icon(Icons.replay),
              label: Text(
                context.l10n.vocabPlayAgain,
                textAlign: TextAlign.center,
              ),
            ),
            TextButton(
              key: const Key('vocabSessionBack'),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(_gamesLocation);
                }
              },
              child: Text(
                context.l10n.vocabBackToGames,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }
    if (state.current is! WordScrambleQuestion) return null;
    return MiniGameFooter(
      child: BlocBuilder<MiniGameCubit, MiniGameState>(
        bloc: cubit,
        builder: (context, state) {
          final question = state.current;
          return MiniGameScrambleActions(
            canReset: state.canAnswer && state.tileIndices.isNotEmpty,
            canCheck:
                state.canAnswer &&
                question is WordScrambleQuestion &&
                state.tileIndices.length == question.tiles.length,
            onReset: cubit.resetTiles,
            onCheck: cubit.check,
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, MiniGameState state) {
    if (state.status == MiniGameStatus.initial ||
        state.status == MiniGameStatus.loading) {
      return MiniGameLoading(type: widget.gameType);
    }
    if (state.status == MiniGameStatus.complete) {
      return MiniGameResult(state: state);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(vocabularyGameDescription(context, widget.gameType)),
            ),
            if (question.target.definitionVi != null ||
                question is FillContextQuestion)
              IconButton(
                key: const Key('miniGameInfo'),
                tooltip: context.l10n.miniGameInfo,
                onPressed: () => _showInfo(question),
                icon: const Icon(Icons.info_outline),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.space5),
        TweenAnimationBuilder<double>(
          key: ValueKey(question),
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMetrics.questionChange,
          builder: (context, value, child) => Transform.translate(
            offset: Offset(0, 8 * (1 - value)),
            child: Opacity(opacity: value, child: child),
          ),
          child: BlocBuilder<MiniGameCubit, MiniGameState>(
            bloc: cubit,
            builder: (context, state) => MiniGameQuestionView(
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
              showActions: false,
              audioControl: question is ListenChooseQuestion
                  ? BlocBuilder<VocabularyAudioCubit, VocabularyAudioState>(
                      bloc: audio,
                      builder: (context, audioState) => MiniGameAudioControl(
                        busy:
                            audioState.status == VocabularyAudioStatus.loading,
                        playing:
                            audioState.status == VocabularyAudioStatus.playing,
                        onReplay: state.canAnswer
                            ? () => audio.play(
                                'vocabGame-${question.target.id}',
                                question.audioUrl,
                              )
                            : null,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showInfo(MiniGameQuestion question) async {
    if (_showingInfo) return;
    _showingInfo = true;
    cubit.pause();
    unawaited(audio.stop());
    try {
      await showNexLingoBottomSheet<void>(
        context: context,
        builder: (context) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        question.target.word,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    CloseButton(onPressed: () => Navigator.of(context).pop()),
                  ],
                ),
                if (question is FillContextQuestion)
                  Text(question.originalSentence),
                if (question.target.definitionVi case final meaning?) ...[
                  const SizedBox(height: AppSpacing.space3),
                  Text(meaning),
                ],
              ],
            ),
          ),
        ),
      );
    } finally {
      _showingInfo = false;
      if (mounted) _resume();
    }
  }

  void _resume() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!_showingInfo &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed)) {
      cubit.resume();
    }
  }
}
