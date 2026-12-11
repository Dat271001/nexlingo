import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_review_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/srs_review_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/word_session_state.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_result_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_detail_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/flashcard_view.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/review_rating_controls.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class FlashcardPage extends StatefulWidget {
  const FlashcardPage({
    required this.repository,
    required this.playbackRepository,
    this.review = false,
    this.topicId,
    this.wordId,
    super.key,
  });
  final VocabularyRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final bool review;
  final int? topicId, wordId;
  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

final class _FlashcardPageState extends State<FlashcardPage> {
  final _contentKey = GlobalKey();
  final _answer = TextEditingController();
  bool? _answerMatches;
  int _revealRequest = 0;
  late final cubit = SrsReviewCubit(
    repository: widget.repository,
    topicId: widget.topicId,
    wordId: widget.wordId,
    mode: widget.review
        ? VocabularyFlashcardMode.review
        : VocabularyFlashcardMode.learning,
  );
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() => cubit.load();
  void _onCardChanged() {
    unawaited(audio.stop());
    _answer.clear();
    _answerMatches = null;
    _revealRequest = 0;
    final content = _contentKey.currentContext;
    if (content != null) Scrollable.maybeOf(content)?.position.jumpTo(0);
  }

  @override
  void dispose() {
    _answer.dispose();
    unawaited(cubit.close());
    unawaited(audio.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SrsReviewCubit, WordSessionState>(
        bloc: cubit,
        listenWhen: (previous, current) =>
            previous.index != current.index ||
            current.status == WordSessionStatus.submitting,
        listener: (_, state) {
          if (state.status == WordSessionStatus.submitting) {
            unawaited(audio.stop());
          } else {
            _onCardChanged();
          }
        },
        builder: (context, state) => state.status == WordSessionStatus.complete
            ? FlashcardResultPage(
                count: state.reviewed,
                xp: state.hasXp ? state.earnedXp : null,
                review: widget.review,
                audio: audio,
                onAgain: _load,
              )
            : VocabularySessionFrame(
                title: widget.review
                    ? context.l10n.vocabReviewTitle
                    : context.l10n.vocabFlashcards,
                audio: audio,
                useBackButton: widget.review,
                centerContent:
                    widget.review &&
                    state.status == WordSessionStatus.ready &&
                    state.current == null &&
                    state.failure == null &&
                    state.dueCount == 0,
                active:
                    state.current != null &&
                    state.status != WordSessionStatus.complete,
                pending:
                    state.status == WordSessionStatus.submitting ||
                    (state.status == WordSessionStatus.failure &&
                        state.current != null),
                onPause: cubit.pause,
                onResume: cubit.resume,
                onRefresh: state.current == null ? _load : null,
                child: _content(context, state),
              ),
      );
  Widget _content(BuildContext context, WordSessionState state) {
    if (state.status == WordSessionStatus.initial ||
        state.status == WordSessionStatus.loading) {
      return const NexLingoSkeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkeletonLine(fraction: .3),
            SizedBox(height: AppSpacing.space5),
            SkeletonBox(height: 280),
            SizedBox(height: AppSpacing.space5),
            SkeletonLine(),
          ],
        ),
      );
    }
    final word = state.current;
    if (word == null) {
      if (state.failure == null && widget.review && state.dueCount == 0) {
        return AppEmptyState(
          icon: Icons.task_alt_rounded,
          title: context.l10n.vocabEmptyReview,
        );
      }
      return VocabularyNotice(
        message: state.failure != null
            ? context.l10n.vocabLoadError
            : widget.review
            ? context.l10n.vocabEmptyReview
            : context.l10n.vocabEmptyWords,
        error: state.failure != null,
      );
    }
    final ready =
        state.status == WordSessionStatus.ready ||
        state.status == WordSessionStatus.failure;
    final answerColor = switch (_answerMatches) {
      true => context.appColors.success,
      false => Theme.of(context).colorScheme.error,
      null => null,
    };
    final answerBorder = answerColor == null
        ? null
        : (Theme.of(context).inputDecorationTheme.enabledBorder ??
                  const OutlineInputBorder())
              .copyWith(borderSide: BorderSide(color: answerColor, width: 1.5));
    return Column(
      key: _contentKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.vocabSessionProgress(
                  state.index + 1,
                  state.words.length,
                ),
              ),
            ),
            if (state.receipt?.newStatus ?? word.progress?.status
                case final status?)
              Flexible(
                child: Text(
                  vocabularyStatusLabel(context, status),
                  textAlign: TextAlign.end,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.space3),
        LinearProgressIndicator(value: state.index / state.words.length),
        const SizedBox(height: AppSpacing.space5),
        TweenAnimationBuilder<double>(
          key: ValueKey((word.id, state.index)),
          tween: Tween(begin: state.index == 0 ? 1 : 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMetrics.questionChange,
          builder: (_, value, child) => Opacity(opacity: value, child: child),
          child: FlashcardView(
            word: word.word,
            ipa: word.ipaTranscription,
            partsOfSpeech: word.partsOfSpeech,
            imageUrl: word.imageUrl,
            showImage: false,
            definition: word.definitionVi,
            revealed: state.revealed,
            revealRequest: _revealRequest,
            onReveal: ready ? cubit.reveal : null,
            audioActions: [
              Semantics(
                label: context.l10n.vocabAudioUs,
                child: VocabularyAudioButton(
                  audio: audio,
                  actionKey: 'vocabFlashcardUs',
                  showLabel: true,
                  label: 'US',
                  url: word.audioUsUrl,
                ),
              ),
              Semantics(
                label: context.l10n.vocabAudioUk,
                child: VocabularyAudioButton(
                  audio: audio,
                  actionKey: 'vocabFlashcardUk',
                  showLabel: true,
                  label: 'UK',
                  url: word.audioUkUrl,
                ),
              ),
            ],
            contextContent: [VocabularyContextContent(word: word)],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                liveRegion: _answerMatches != null,
                value: switch (_answerMatches) {
                  true => context.l10n.vocabCorrect,
                  false => context.l10n.vocabIncorrect,
                  null => null,
                },
                child: TextField(
                  key: const Key('vocabRecallInput'),
                  controller: _answer,
                  enabled: ready,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() => _answerMatches = null),
                  decoration: InputDecoration(
                    hintText: context.l10n.vocabRecallInput,
                    enabledBorder: answerBorder,
                    focusedBorder: answerBorder,
                    disabledBorder: answerBorder,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            FilledButton(
              key: const Key('vocabCheckRecall'),
              onPressed: ready && _answer.text.trim().isNotEmpty
                  ? _check
                  : null,
              child: Text(context.l10n.vocabCheckRecall),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        ReviewRatingControls(
          selected: ready ? null : state.selectedRating,
          loading: state.status == WordSessionStatus.submitting,
          onSelected: ready ? cubit.rate : null,
        ),
        AppErrorFeedback(
          message: state.status != WordSessionStatus.failure
              ? null
              : switch (state.failure?.cause) {
                  VocabularyReviewFailure.progressMissing =>
                    context.l10n.vocabProgressMissing,
                  VocabularyReviewFailure.unconfirmedAttempt =>
                    context.l10n.vocabUnconfirmedRating(
                      reviewRatingLabel(context, state.selectedRating!),
                    ),
                  _ => context.l10n.vocabSubmitError,
                },
          errorIdentity: state.failure,
        ),
      ],
    );
  }

  void _check() {
    final state = cubit.state;
    if (_answer.text.trim().isEmpty ||
        state.current == null ||
        (state.status != WordSessionStatus.ready &&
            state.status != WordSessionStatus.failure)) {
      return;
    }
    final meaning = state.current!.definitionVi?.trim() ?? '';
    FocusManager.instance.primaryFocus?.unfocus();
    cubit.reveal();
    setState(() {
      _answerMatches = meaning.isEmpty
          ? null
          : _matchesMeaning(_answer.text, meaning);
      _revealRequest++;
    });
  }

  static String _normalizeAnswer(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static bool _matchesMeaning(String answer, String meaning) {
    final normalized = _normalizeAnswer(answer);
    return normalized == _normalizeAnswer(meaning) ||
        meaning
            .split(RegExp(r'[,;/\n]+'))
            .any((alternative) => _normalizeAnswer(alternative) == normalized);
  }
}
