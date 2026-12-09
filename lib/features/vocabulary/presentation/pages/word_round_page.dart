import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/word_round.dart';
import '../../domain/repositories/game_feedback_repository.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../bloc/game_feedback_cubit.dart';
import '../bloc/vocabulary_audio_cubit.dart';
import '../bloc/word_round_cubit.dart';
import '../widgets/game_feedback_widgets.dart';
import '../widgets/mini_game_controls.dart';
import '../widgets/vocabulary_session_frame.dart';
import '../widgets/vocabulary_widgets.dart';
import '../widgets/word_round_report.dart';
import '../widgets/word_round_widgets.dart';

final class WordRoundPage extends StatefulWidget {
  const WordRoundPage({
    required this.repository,
    required this.playbackRepository,
    required this.feedbackRepository,
    this.vocabularyId,
    this.roundId,
    this.showGreeting = true,
    this.resultEntry = false,
    super.key,
  });
  final MinigameRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final GameFeedbackRepository feedbackRepository;
  final int? vocabularyId, roundId;
  final bool showGreeting;
  final bool resultEntry;
  @override
  State<WordRoundPage> createState() => _WordRoundPageState();
}

final class _WordRoundPageState extends State<WordRoundPage> {
  late final cubit = WordRoundCubit(
    repository: widget.repository,
    vocabularyId: widget.vocabularyId,
    roundId: widget.roundId,
  )..load();
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  late final feedback = GameFeedbackCubit(widget.feedbackRepository)..load();
  StreamSubscription<VocabularyAudioState>? _audioSubscription;
  final input = TextEditingController();
  void _backspace() {
    if (!cubit.state.canEdit || input.text.isEmpty) return;
    final value = input.value, selection = value.selection;
    final end = selection.isValid ? selection.end : value.text.length;
    final start = selection.isValid && !selection.isCollapsed
        ? selection.start
        : end - 1;
    if (start < 0) return;
    final range = CharacterRange.at(value.text, start, end);
    setState(() {
      input.value = TextEditingValue(
        text: range.stringBefore + range.stringAfter,
        selection: TextSelection.collapsed(offset: range.stringBeforeLength),
      );
    });
  }

  final tiles = <int>[];
  final played = <int>{};
  int? selectedQuestion;
  bool greeted = false;
  bool routeActive = false;
  @override
  void initState() {
    super.initState();
    _audioSubscription = audio.stream.listen((state) {
      if (state.status == VocabularyAudioStatus.loading) feedback.clear();
    });
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(audio.close());
    unawaited(_audioSubscription?.cancel());
    unawaited(feedback.close());
    input.dispose();
    super.dispose();
  }

  void _listen(BuildContext context, WordRoundState state) {
    if (state.phase == WordRoundPhase.invalid) {
      feedback.clear();
      AppNotification.showError(
        message: roundErrorMessage(context, state.failure),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/learning/vocabulary/games');
      }
      return;
    }
    final q = state.question;
    if (q?.id != selectedQuestion) {
      feedback.clear();
      selectedQuestion = q?.id;
      tiles.clear();
      input.clear();
      unawaited(audio.stop());
    }
    _autoPlay(state);
    if (!greeted &&
        routeActive &&
        state.phase == WordRoundPhase.ready &&
        widget.showGreeting &&
        !widget.resultEntry) {
      greeted = true;
      feedback.greet();
    }
    if (state.phase == WordRoundPhase.feedback && state.feedback != null) {
      unawaited(
        feedback.answer(
          roundId: state.round!.id,
          questionId: state.feedback!.answered.id,
          correct: state.feedback!.answered.correct,
          correctStreak: state.correctStreak,
          wrongStreak: state.wrongStreak,
          stopLessonAudio: audio.stop,
        ),
      );
    }
    if (state.failure != null) feedback.clear();
  }

  void _autoPlay(WordRoundState state) {
    final q = state.question;
    if (routeActive &&
        state.phase == WordRoundPhase.ready &&
        q != null &&
        q.prompt is ListeningPrompt &&
        played.add(q.id)) {
      unawaited(
        audio.play(
          'roundAudio-${q.id}',
          (q.prompt as ListeningPrompt).audioUrl,
        ),
      );
    }
  }

  void _done(WordRound round) {
    if (context.canPop()) {
      context.pop(round.id);
    } else {
      context.go('/learning/vocabulary/games');
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<WordRoundCubit, WordRoundState>(
    bloc: cubit,
    listener: _listen,
    builder: (context, state) {
      final l = context.l10n, q = state.question;
      final finished =
          state.round?.completed == true &&
          (state.phase == WordRoundPhase.completed ||
              state.phase == WordRoundPhase.loading);
      final awaitingResult = widget.resultEntry && state.round == null;
      return VocabularySessionFrame(
        title: finished || awaitingResult ? l.vocabResultTitle : l.roundWords,
        useBackButton: true,
        active: !finished && !awaitingResult,
        pending: state.pending != null,
        audio: audio,
        onPause: () {
          routeActive = false;
          cubit.pause();
          feedback.setActive(false);
          unawaited(audio.stop());
        },
        onResume: () {
          routeActive = true;
          feedback.setActive(true);
          cubit.resume();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _autoPlay(cubit.state);
          });
        },
        scrollResetKey: finished || awaitingResult ? 'result' : q?.id,
        header: q == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            vocabularyGameLabel(context, q.type),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text('${q.position}/4'),
                        GameSoundButton(feedback: feedback),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    LinearProgressIndicator(
                      value:
                          (q.position - (state.feedback == null ? 1 : 0)) / 4,
                    ),
                    GameFeedbackNotice(feedback: feedback),
                  ],
                ),
              ),
        footer:
            (awaitingResult && state.busy) ||
                q != null &&
                    q.options.isNotEmpty &&
                    state.feedback == null &&
                    state.failure == null &&
                    (state.phase == WordRoundPhase.ready ||
                        state.phase == WordRoundPhase.sending)
            ? null
            : RoundFooter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (finished) ...[
                      OutlinedButton.icon(
                        key: const Key('roundReplay'),
                        onPressed: state.busy ? null : cubit.replay,
                        icon: state.busy
                            ? const RoundSpinner()
                            : const Icon(Icons.replay),
                        label: Text(l.vocabPlayAgain),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('roundPrimary'),
                        onPressed: state.busy
                            ? null
                            : finished
                            ? () => _done(state.round!)
                            : state.phase == WordRoundPhase.failure
                            ? cubit.retry
                            : state.phase == WordRoundPhase.feedback
                            ? cubit.advance
                            : state.pending != null
                            ? cubit.retry
                            : q?.prompt is ContextPrompt &&
                                  input.text.trim().isNotEmpty
                            ? () => cubit.submit(input.text)
                            : q?.prompt is ScramblePrompt &&
                                  tiles.length ==
                                      (q!.prompt as ScramblePrompt)
                                          .letters
                                          .length
                            ? () => cubit.submit(
                                (q.prompt as ScramblePrompt).compose(tiles),
                              )
                            : null,
                        icon: state.busy && !finished
                            ? const RoundSpinner()
                            : Icon(
                                finished ? Icons.check : Icons.arrow_forward,
                              ),
                        label: Text(
                          finished
                              ? l.vocabDone
                              : state.failure != null
                              ? l.vocabRetry
                              : state.phase == WordRoundPhase.feedback
                              ? l.vocabNext
                              : l.vocabCheckAnswer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        child: AppErrorFeedback(
          message: state.failure == null
              ? null
              : roundErrorMessage(context, state.failure),
          errorIdentity: state.failure,
          child: finished
              ? _result(context, state.round!)
              : q == null
              ? state.busy
                    ? awaitingResult
                          ? const WordRoundReportSkeleton()
                          : const NexLingoSkeleton(rows: 4)
                    : const SizedBox.shrink()
              : _question(context, state, q),
        ),
      );
    },
  );
  Widget _question(
    BuildContext context,
    WordRoundState state,
    RoundQuestion q,
  ) {
    final l = context.l10n;
    final feedback = state.feedback?.answered;
    final correct = feedback?.correct;
    final feedbackColor = correct == null
        ? null
        : roundFeedbackColor(context, correct);
    final feedbackBackground = correct == null
        ? null
        : roundFeedbackBackground(context, correct);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (q.prompt) {
          MeaningPrompt(:final word, :final ipa, :final imageUrl) => Column(
            children: [
              if (imageUrl != null)
                SizedBox(height: 130, child: VocabularyImage(url: imageUrl)),
              const SizedBox(height: AppSpacing.space3),
              VocabularyWordTitle(word: word),
              if (ipa != null) Text(ipa),
              const SizedBox(height: AppSpacing.space3),
              Text(l.roundMatchMeaning),
            ],
          ),
          ListeningPrompt() => const SizedBox.shrink(),
          ScramblePrompt(
            :final definition,
            :final letters,
            :final wordLengths,
          ) =>
            Semantics(
              liveRegion: correct != null,
              label: correct == null
                  ? null
                  : (correct ? l.vocabCorrect : l.vocabIncorrect),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    definition,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Wrap(
                    spacing: AppSpacing.space3,
                    runSpacing: AppSpacing.space2,
                    children: [
                      for (var group = 0; group < wordLengths.length; group++)
                        Wrap(
                          spacing: AppSpacing.space1,
                          runSpacing: AppSpacing.space1,
                          children: [
                            for (
                              var local = 0;
                              local < wordLengths[group];
                              local++
                            )
                              Builder(
                                builder: (context) {
                                  final index =
                                      wordLengths
                                          .take(group)
                                          .fold(0, (a, b) => a + b) +
                                      local;
                                  return SizedBox.square(
                                    dimension: 48,
                                    child: OutlinedButton(
                                      key: ValueKey('roundSlot-$index'),
                                      style: OutlinedButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        backgroundColor:
                                            feedbackBackground ??
                                            Theme.of(
                                              context,
                                            ).colorScheme.surfaceContainerLow,
                                        disabledBackgroundColor:
                                            feedbackBackground ??
                                            Theme.of(
                                              context,
                                            ).colorScheme.surfaceContainerLow,
                                        side: BorderSide(
                                          color:
                                              feedbackColor ??
                                              Theme.of(
                                                context,
                                              ).colorScheme.outline,
                                        ),
                                      ),
                                      onPressed:
                                          !state.canEdit ||
                                              index >= tiles.length
                                          ? null
                                          : () => setState(
                                              () => tiles.removeAt(index),
                                            ),
                                      child: Text(
                                        index < tiles.length
                                            ? letters[tiles[index]]
                                            : '_',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                            ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    children: [
                      for (var i = 0; i < letters.length; i++)
                        SizedBox.square(
                          dimension: 48,
                          child: OutlinedButton(
                            key: ValueKey('roundTile-$i'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: !state.canEdit || tiles.contains(i)
                                ? null
                                : () => setState(() => tiles.add(i)),
                            child: Text(letters[i]),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      MiniGameBackspace(
                        onPressed: state.canEdit && tiles.isNotEmpty
                            ? () => setState(tiles.removeLast)
                            : null,
                      ),
                      IconButton(
                        tooltip: l.vocabReset,
                        icon: const Icon(Icons.restart_alt),
                        onPressed: state.canEdit && tiles.isNotEmpty
                            ? () => setState(tiles.clear)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ContextPrompt(:final sentence, :final translation) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        sentence,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (translation != null) ...[
                        const SizedBox(height: AppSpacing.space3),
                        Text(translation),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                key: const Key('roundTextAnswer'),
                controller: input,
                enabled: state.canEdit,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                inputFormatters: [LengthLimitingTextInputFormatter(255)],
                decoration: InputDecoration(
                  hintText: l.roundTypeAnswer,
                  filled: correct != null,
                  fillColor: feedbackBackground,
                  disabledBorder: correct == null
                      ? null
                      : OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: feedbackColor!,
                            width: 1.5,
                          ),
                        ),
                  suffixIcon: correct == null
                      ? MiniGameBackspace(
                          onPressed: state.canEdit && input.text.isNotEmpty
                              ? _backspace
                              : null,
                        )
                      : Icon(
                          correct
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          color: feedbackColor,
                          semanticLabel: correct
                              ? l.vocabCorrect
                              : l.vocabIncorrect,
                        ),
                ),
              ),
            ],
          ),
        },
        if (q.options.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space4),
          for (final option in q.options)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: Semantics(
                liveRegion: feedback?.answer == option.key,
                label: feedback?.answer == option.key
                    ? (correct == true ? l.vocabCorrect : l.vocabIncorrect)
                    : null,
                child: OutlinedButton(
                  key: ValueKey('roundOption-${option.key}'),
                  style: feedback?.answer != option.key
                      ? null
                      : OutlinedButton.styleFrom(
                          disabledForegroundColor: Theme.of(
                            context,
                          ).colorScheme.onSurface,
                          disabledBackgroundColor: feedbackBackground,
                          side: BorderSide(color: feedbackColor!, width: 1.5),
                        ),
                  onPressed: state.canEdit
                      ? () => cubit.submit(option.key)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space3,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child:
                              state.phase == WordRoundPhase.sending &&
                                  state.pending?.answer == option.key
                              ? const RoundSpinner()
                              : Text(option.key),
                        ),
                        Expanded(child: Text(option.text)),
                        if (feedback?.answer == option.key)
                          Icon(
                            correct == true
                                ? Icons.check_circle_outline
                                : Icons.cancel_outlined,
                            color: feedbackColor,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
        if (q.prompt case ListeningPrompt(:final audioUrl))
          Align(
            alignment: Alignment.center,
            child: VocabularyAudioButton(
              audio: audio,
              actionKey: 'roundAudio-${q.id}',
              label: l.vocabPlay,
              url: audioUrl,
              tonal: true,
            ),
          ),
      ],
    );
  }

  Widget _result(BuildContext context, WordRound round) =>
      WordRoundReport(round: round);
}
