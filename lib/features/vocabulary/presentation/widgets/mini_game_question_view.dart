import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';

final class MiniGameQuestionView extends StatelessWidget {
  const MiniGameQuestionView({
    required this.question,
    required this.onChoose,
    required this.onSelectTile,
    required this.onRemoveTile,
    required this.onReset,
    required this.onCheck,
    required this.onSelectWord,
    required this.onSelectMeaning,
    this.onReplay,
    this.selectedOptionId,
    this.selectedTileIndices = const [],
    this.selectedWordId,
    this.selectedMeaningId,
    this.matchedWordIds = const {},
    this.locked = false,
    this.audioBusy = false,
    this.isCorrect,
    super.key,
  });

  final MiniGameQuestion question;
  final ValueChanged<int> onChoose;
  final ValueChanged<int> onSelectTile;
  final ValueChanged<int> onRemoveTile;
  final VoidCallback onReset;
  final VoidCallback onCheck;
  final ValueChanged<int> onSelectWord;
  final ValueChanged<int> onSelectMeaning;
  final VoidCallback? onReplay;
  final int? selectedOptionId;
  final List<int> selectedTileIndices;
  final int? selectedWordId;
  final int? selectedMeaningId;
  final Set<int> matchedWordIds;
  final bool locked;
  final bool audioBusy;
  final bool? isCorrect;

  @override
  Widget build(BuildContext context) {
    final q = question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (q is ListenChooseQuestion) ...[
          FilledButton.tonalIcon(
            key: const Key('vocabReplay'),
            onPressed: audioBusy ? null : onReplay,
            icon: const Icon(Icons.volume_up_outlined),
            label: Text(context.l10n.vocabReplay),
          ),
          const SizedBox(height: AppSpacing.space5),
          ..._options(context, q.options),
        ],
        if (q is FillContextQuestion) ...[
          Text(q.sentence, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.space5),
          ..._options(context, q.options),
        ],
        if (q is WordScrambleQuestion) ...[
          if (q.target.imageUrl != null)
            VocabularyImage(url: q.target.imageUrl),
          if (q.target.definitionVi != null)
            Text(
              q.target.definitionVi!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          const SizedBox(height: AppSpacing.space5),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: _answerTiles(context, q),
          ),
          Visibility(
            visible: isCorrect == false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              '${context.l10n.vocabCorrectAnswer}: ${q.target.word}',
              key: const Key('miniGameCorrectAnswer'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const Divider(height: AppSpacing.space8),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              for (var i = 0; i < q.tiles.length; i++)
                Semantics(
                  label: context.l10n.vocabSelectLetter(q.tiles[i]),
                  excludeSemantics: true,
                  button: true,
                  enabled: !locked && !selectedTileIndices.contains(i),
                  onTap: locked || selectedTileIndices.contains(i)
                      ? null
                      : () => onSelectTile(i),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      fixedSize: const Size.square(48),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                    ),
                    key: Key('vocabTile-$i'),
                    onPressed: locked || selectedTileIndices.contains(i)
                        ? null
                        : () => onSelectTile(i),
                    child: Text(q.tiles[i]),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space4),
          Wrap(
            spacing: AppSpacing.space3,
            children: [
              IconButton(
                key: const Key('vocabReset'),
                tooltip: context.l10n.vocabReset,
                onPressed: locked || selectedTileIndices.isEmpty
                    ? null
                    : onReset,
                icon: const Icon(Icons.restart_alt),
              ),
              FilledButton.icon(
                key: const Key('vocabCheckAnswer'),
                onPressed:
                    locked || selectedTileIndices.length != q.tiles.length
                    ? null
                    : onCheck,
                icon: const Icon(Icons.check),
                label: Text(context.l10n.vocabCheckAnswer),
              ),
            ],
          ),
        ],
        if (q is MatchingFlashQuestion)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.vocabWordColumn,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    for (final word in q.pairs)
                      _choice(
                        context,
                        key: 'vocabWord-${word.id}',
                        text: word.word,
                        selected: selectedWordId == word.id,
                        matched: matchedWordIds.contains(word.id),
                        onTap: () => onSelectWord(word.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.vocabMeaningColumn,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    for (final word in q.meaningOrder)
                      _choice(
                        context,
                        key: 'vocabMeaning-${word.id}',
                        text: word.definitionVi!,
                        selected: selectedMeaningId == word.id,
                        correctAnswer:
                            isCorrect != null && selectedWordId == word.id,
                        matched: matchedWordIds.contains(word.id),
                        onTap: () => onSelectMeaning(word.id),
                      ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  List<Widget> _answerTiles(BuildContext context, WordScrambleQuestion q) {
    var position = 0;
    return q.layout.map((literal) {
      if (literal != null) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
          child: Text(literal),
        );
      }
      final index = position++;
      if (index >= selectedTileIndices.length) {
        return const SizedBox(
          width: 48,
          height: 48,
          child: Center(child: Text('_')),
        );
      }
      final letter = q.tiles[selectedTileIndices[index]];
      return Semantics(
        label: context.l10n.vocabRemoveLetter(letter),
        excludeSemantics: true,
        button: true,
        enabled: !locked,
        onTap: locked ? null : () => onRemoveTile(index),
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            disabledBackgroundColor: isCorrect == null
                ? null
                : isCorrect!
                ? Theme.of(
                        context,
                      ).extension<AppColorScheme>()?.successSurface ??
                      Theme.of(context).colorScheme.secondaryContainer
                : Theme.of(context).colorScheme.errorContainer,
            disabledForegroundColor: Theme.of(context).colorScheme.onSurface,
            minimumSize: const Size.square(48),
            fixedSize: const Size.square(48),
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
          ),
          key: Key('vocabAnswerTile-$index'),
          onPressed: locked ? null : () => onRemoveTile(index),
          child: Text(letter),
        ),
      );
    }).toList();
  }

  List<Widget> _options(BuildContext context, List<VocabularyWord> words) => [
    for (final word in words)
      _choice(
        context,
        key: 'vocabOption-${word.id}',
        text: word.word,
        selected: selectedOptionId == word.id,
        correctAnswer: isCorrect != null && question.target.id == word.id,
        onTap: () => onChoose(word.id),
      ),
  ];

  Widget _choice(
    BuildContext context, {
    required String key,
    required String text,
    required VoidCallback onTap,
    bool selected = false,
    bool matched = false,
    bool correctAnswer = false,
  }) {
    final theme = Theme.of(context);
    final success =
        theme.extension<AppColorScheme>()?.success ?? theme.colorScheme.primary;
    final feedback = selected && isCorrect != null;
    final wrong = feedback && !isCorrect!;
    final good = matched || correctAnswer || (feedback && isCorrect!);
    final color = wrong
        ? theme.colorScheme.error
        : good
        ? success
        : theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: Semantics(
        selected: selected,
        child: OutlinedButton(
          key: Key(key),
          onPressed: locked || matched ? null : onTap,
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            side: BorderSide(
              color: selected || good
                  ? color
                  : theme.colorScheme.outlineVariant,
            ),
            disabledForegroundColor: theme.colorScheme.onSurface,
            backgroundColor: selected || good
                ? color.withValues(alpha: .1)
                : null,
            padding: const EdgeInsets.all(AppSpacing.space4),
          ),
          child: Row(
            children: [
              Expanded(child: Text(text)),
              if (good || wrong)
                Icon(
                  wrong ? Icons.close : Icons.check,
                  color: color,
                  semanticLabel: matched
                      ? context.l10n.vocabMatched
                      : wrong
                      ? context.l10n.vocabIncorrect
                      : context.l10n.vocabCorrect,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
