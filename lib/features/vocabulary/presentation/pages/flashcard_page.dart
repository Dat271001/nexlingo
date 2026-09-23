import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/flashcard_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/srs_review_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_detail_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/flashcard_view.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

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
  late final FlashcardCubit? flashcards = widget.review
      ? null
      : FlashcardCubit(
          repository: widget.repository,
          topicId: widget.topicId,
          wordId: widget.wordId,
        );
  late final SrsReviewCubit? review = widget.review
      ? SrsReviewCubit(repository: widget.repository, topicId: widget.topicId)
      : null;
  late final Cubit<WordSessionState> cubit = review ?? flashcards!;
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() => review?.load() ?? flashcards!.load();
  void _reveal() {
    if (review != null) {
      review!.reveal();
    } else {
      flashcards!.reveal();
    }
  }

  void _next() {
    unawaited(audio.stop());
    final content = _contentKey.currentContext;
    if (content != null) Scrollable.maybeOf(content)?.position.jumpTo(0);
    if (review != null) {
      review!.next();
    } else {
      flashcards!.next();
    }
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(audio.close());
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<Cubit<WordSessionState>, WordSessionState>(
    bloc: cubit,
    builder: (context, state) => VocabularySessionFrame(
      title: widget.review
          ? context.l10n.vocabReviewTitle
          : context.l10n.vocabFlashcards,
      audio: audio,
      active:
          state.current != null && state.status != WordSessionStatus.complete,
      pending:
          state.status == WordSessionStatus.submitting ||
          (state.status == WordSessionStatus.failure && state.current != null),
      onPause: review?.pause,
      onResume: review?.resume,
      child: _content(context, state),
    ),
  );
  Widget _content(BuildContext context, WordSessionState state) {
    if (state.status == WordSessionStatus.initial ||
        state.status == WordSessionStatus.loading) {
      return const AppLoadingIndicator();
    }
    if (state.status == WordSessionStatus.complete) {
      return VocabularySessionResult(
        count: state.reviewed,
        xp: state.hasXp ? state.earnedXp : null,
        review: widget.review,
        onAgain: _load,
      );
    }
    final word = state.current;
    if (word == null) {
      return VocabularyNotice(
        message: state.failure != null
            ? context.l10n.vocabLoadError
            : widget.review
            ? context.l10n.vocabEmptyReview
            : context.l10n.vocabEmptyWords,
        error: state.failure != null,
        onRetry: _load,
      );
    }
    final ready = state.status == WordSessionStatus.ready;
    return Column(
      key: _contentKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.vocabSessionProgress(
            state.index + 1,
            state.words.length,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        LinearProgressIndicator(value: state.index / state.words.length),
        const SizedBox(height: AppSpacing.space5),
        FlashcardView(
          key: ValueKey((word.id, state.index)),
          word: word.word,
          ipa: word.ipaTranscription,
          imageUrl: word.imageUrl,
          definition: word.definitionVi,
          revealed: state.revealed,
          onReveal: ready ? _reveal : null,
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
        const SizedBox(height: AppSpacing.space5),
        if (widget.review && state.revealed)
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              for (final rating in ReviewRating.values)
                OutlinedButton(
                  key: Key('vocabRate-${rating.backendValue}'),
                  onPressed: ready ? () => review!.rate(rating) : null,
                  child: Text(switch (rating) {
                    ReviewRating.again => context.l10n.vocabAgain,
                    ReviewRating.hard => context.l10n.vocabHard,
                    ReviewRating.fair => context.l10n.vocabFair,
                    ReviewRating.good => context.l10n.vocabGood,
                    ReviewRating.easy => context.l10n.vocabEasy,
                  }),
                ),
            ],
          ),
        if (state.status == WordSessionStatus.submitting) ...[
          const LinearProgressIndicator(),
          Semantics(
            liveRegion: true,
            child: Text(context.l10n.vocabSubmitting),
          ),
        ],
        if (state.status == WordSessionStatus.failure)
          VocabularyNotice(
            message: context.l10n.vocabSubmitError,
            error: true,
            onRetry: review?.retry,
          ),
        if (state.receipt case final receipt?)
          Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.vocabSaved),
                if (receipt.xpEarned != null)
                  Text(context.l10n.vocabEarnedXp(receipt.xpEarned!)),
                if (receipt.newStatus != null)
                  Text(vocabularyStatusLabel(context, receipt.newStatus!)),
                if (receipt.nextReviewAt != null)
                  Text(
                    '${context.l10n.vocabNextReview}: ${MaterialLocalizations.of(context).formatMediumDate(receipt.nextReviewAt!.toLocal())}',
                  ),
              ],
            ),
          ),
        if ((!widget.review && state.revealed) ||
            state.status == WordSessionStatus.submitted)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space4),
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
