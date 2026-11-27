import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../../domain/entities/review_session.dart';
import '../bloc/review_session_cubit.dart';
import '../bloc/vocabulary_audio_cubit.dart';
import 'vocabulary_widgets.dart';

String reviewInstruction(BuildContext context, ReviewExerciseType type) {
  final l = context.l10n;
  return switch (type) {
    ReviewExerciseType.listenPickWord => l.reviewV2ListenWord,
    ReviewExerciseType.listenPickMeaning => l.reviewV2ListenMeaning,
    ReviewExerciseType.imagePickWord => l.reviewV2ImageWord,
    ReviewExerciseType.pickIpa => l.reviewV2Ipa,
    ReviewExerciseType.matchPairs => l.reviewV2Match,
    ReviewExerciseType.scramble => l.reviewV2Scramble,
    ReviewExerciseType.clozePick => l.reviewV2ClozePick,
    ReviewExerciseType.collocationPick => l.reviewV2Collocation,
    ReviewExerciseType.dialogueFill => l.reviewV2Dialogue,
    ReviewExerciseType.pickCorrectUsage => l.reviewV2Usage,
    ReviewExerciseType.typeFromMeaning => l.reviewV2Type,
    ReviewExerciseType.dictation => l.reviewV2Dictation,
    ReviewExerciseType.clozeType => l.reviewV2ClozeType,
    ReviewExerciseType.unknown => l.reviewV2Unavailable,
  };
}

final class ReviewExerciseView extends StatefulWidget {
  const ReviewExerciseView({
    required this.cubit,
    required this.audio,
    super.key,
  });
  final ReviewSessionCubit cubit;
  final VocabularyAudioCubit audio;
  @override
  State<ReviewExerciseView> createState() => _ReviewExerciseViewState();
}

final class _ReviewExerciseViewState extends State<ReviewExerciseView> {
  late final _text = TextEditingController(text: widget.cubit.state.answer);
  int? _selectedWord;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ReviewSessionCubit, ReviewState>(
    bloc: widget.cubit,
    builder: (context, state) {
      final e = state.exercise!, q = e.question, l = context.l10n;
      final theme = Theme.of(context);
      if (!e.supported) {
        return Column(
          children: [
            const Icon(Icons.extension_off_outlined, size: 40),
            const SizedBox(height: AppSpacing.space4),
            Text(l.reviewV2Unavailable),
            TextButton.icon(
              onPressed: state.busy ? null : widget.cubit.retry,
              icon: const Icon(Icons.refresh),
              label: Text(l.vocabRetry),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            reviewInstruction(context, e.type),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.space5),
          if (e.type.listening)
            Center(
              child: VocabularyAudioButton(
                audio: widget.audio,
                actionKey: 'review-audio-${e.position}',
                label: l.reviewV2Listen,
                url: q.audioUrl,
                showLabel: true,
              ),
            ),
          if (e.type.listening && q.audioUrl == null) ...[
            Text(l.reviewV2Media),
            TextButton.icon(
              onPressed: state.busy ? null : widget.cubit.retry,
              icon: const Icon(Icons.refresh),
              label: Text(l.vocabRetry),
            ),
          ],
          if (e.type == ReviewExerciseType.imagePickWord) ...[
            VocabularyImage(url: q.imageUrl, aspectRatio: 16 / 9),
            const SizedBox(height: AppSpacing.space4),
          ],
          for (final text in [
            if (e.type == ReviewExerciseType.pickIpa ||
                e.type == ReviewExerciseType.pickCorrectUsage)
              q.word,
            if (e.type == ReviewExerciseType.typeFromMeaning ||
                e.type == ReviewExerciseType.scramble)
              q.definitionVi,
            if (e.type == ReviewExerciseType.clozePick ||
                e.type == ReviewExerciseType.clozeType)
              q.sentence,
            if (e.type == ReviewExerciseType.collocationPick) q.phrase,
          ])
            if (text != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                child: Text(text, style: theme.textTheme.headlineSmall),
              ),
          for (final line in q.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (line.speaker != null)
                      TextSpan(
                        text: '${line.speaker}: ',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    TextSpan(text: line.text),
                  ],
                ),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          for (final text in [q.translationVi, q.meaningVi])
            if (text != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space4),
                child: Text(text, style: theme.textTheme.bodyMedium),
              ),
          if (e.type.choice)
            for (final option in q.options)
              if (state.hint?.removedKeys.contains(option.key) != true)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                  child: _Option(
                    key: ValueKey('review-option-${option.key}'),
                    text: option.text,
                    selected: state.answer == option.key,
                    onTap: state.editable
                        ? () => widget.cubit.choose(option.key)
                        : null,
                  ),
                ),
          if (e.type.typing)
            TextField(
              key: const Key('review-answer'),
              controller: _text,
              enabled: state.editable,
              maxLength: 500,
              minLines: 1,
              maxLines: 3,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l.reviewV2Answer),
              onChanged: widget.cubit.edit,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
            ),
          if (e.type == ReviewExerciseType.scramble) ...[
            Semantics(
              label: l.reviewV2Answer,
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.all(AppSpacing.space3),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: Text(
                  state.answer.isEmpty ? '\u2014' : state.answer,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (var i = 0; i < q.letters.length; i++)
                  FilterChip(
                    key: ValueKey('review-letter-$i'),
                    label: Text(q.letters[i]),
                    selected: state.tiles.contains(i),
                    onSelected: state.editable
                        ? (_) => widget.cubit.tile(i)
                        : null,
                  ),
              ],
            ),
          ],
          if (e.type == ReviewExerciseType.matchPairs)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (final word in q.words)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.space3,
                          ),
                          child: _Option(
                            key: ValueKey('review-word-${word.id}'),
                            text: _matchLabel(word, state.pairs),
                            selected: _selectedWord == word.id,
                            onTap: state.editable
                                ? () => setState(
                                    () =>
                                        _selectedWord = _selectedWord == word.id
                                        ? null
                                        : word.id,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    children: [
                      for (final option in q.options)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.space3,
                          ),
                          child: _Option(
                            key: ValueKey('review-meaning-${option.key}'),
                            text: '${option.key}. ${option.text}',
                            selected: state.pairs.any(
                              (p) => p.key == option.key,
                            ),
                            onTap: state.editable && _selectedWord != null
                                ? () {
                                    widget.cubit.pair(
                                      _selectedWord!,
                                      option.key,
                                    );
                                    setState(() => _selectedWord = null);
                                  }
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          if (state.hint case final hint?) ...[
            const SizedBox(height: AppSpacing.space3),
            if (hint.firstLetter != null)
              Text(
                l.reviewV2FirstLetter(
                  hint.firstLetter!,
                  hint.wordLengths.join(', '),
                ),
              ),
            Text(l.reviewV2HintEffect, style: theme.textTheme.bodySmall),
          ] else if (e.hintAvailable &&
              !e.hintProvided &&
              state.session?.mode != ReviewMode.knownCheck &&
              state.phase == ReviewPhase.exercise)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('review-hint'),
                onPressed: state.editable ? widget.cubit.hint : null,
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(l.reviewV2Hint),
              ),
            ),
        ],
      );
    },
  );
}

String _matchLabel(ReviewMatchWord word, List<ReviewPair> pairs) {
  final pair = pairs.where((p) => p.vocabularyId == word.id).firstOrNull;
  return pair == null ? word.word : '${word.word} · ${pair.key}';
}

final class _Option extends StatelessWidget {
  const _Option({
    required this.text,
    required this.selected,
    this.onTap,
    super.key,
  });
  final String text;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(AppSpacing.space4),
          backgroundColor: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
          side: BorderSide(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            if (selected) ...[
              const Icon(Icons.check_circle_outline, size: 20),
              const SizedBox(width: AppSpacing.space2),
            ],
            Expanded(child: Text(text)),
          ],
        ),
      ),
    ),
  );
}
