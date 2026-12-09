import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

import 'mini_game_controls.dart';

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
    this.audioControl,
    this.showActions = true,
    super.key,
  });
  final MiniGameQuestion question;
  final ValueChanged<int> onChoose,
      onSelectTile,
      onRemoveTile,
      onSelectWord,
      onSelectMeaning;
  final VoidCallback onReset, onCheck;
  final VoidCallback? onReplay;
  final int? selectedOptionId, selectedWordId, selectedMeaningId;
  final List<int> selectedTileIndices;
  final Set<int> matchedWordIds;
  final bool locked, audioBusy, showActions;
  final bool? isCorrect;
  final Widget? audioControl;

  @override
  Widget build(BuildContext context) {
    final q = question;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (q is ListenChooseQuestion) ...[
          ..._options(context, q.options, images: true),
          const SizedBox(height: AppSpacing.space3),
          audioControl ??
              MiniGameAudioControl(busy: audioBusy, onReplay: onReplay),
        ],
        if (q is FillContextQuestion) ...[
          _sentence(context, q),
          const SizedBox(height: AppSpacing.space6),
          ..._options(context, q.options),
        ],
        if (q is WordScrambleQuestion) ...[
          Row(
            children: [
              if (q.target.imageUrl?.isNotEmpty == true) ...[
                AppNetworkImage(
                  url: q.target.imageUrl,
                  width: 80,
                  height: 80,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                const SizedBox(width: AppSpacing.space3),
              ],
              if (q.target.definitionVi?.isNotEmpty == true)
                Expanded(
                  child: Text(q.target.definitionVi!, style: text.titleMedium),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space6),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.miniGameYourWord,
                  style: text.labelLarge,
                ),
              ),
              MiniGameBackspace(
                onPressed: !locked && selectedTileIndices.isNotEmpty
                    ? () => onRemoveTile(selectedTileIndices.length - 1)
                    : null,
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: _answerTiles(context, q),
          ),
          const SizedBox(height: AppSpacing.space3),
          Visibility(
            visible: isCorrect == false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              '${context.l10n.vocabCorrectAnswer}: ${q.target.word}',
              key: const Key('miniGameCorrectAnswer'),
              style: text.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.space5),
          Text(context.l10n.miniGameLetters, style: text.labelLarge),
          const SizedBox(height: AppSpacing.space3),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              for (var i = 0; i < q.tiles.length; i++)
                _letter(
                  context,
                  letter: q.tiles[i],
                  key: Key('vocabTile-$i'),
                  label: context.l10n.vocabSelectLetter(q.tiles[i]),
                  used: selectedTileIndices.contains(i),
                  onTap: locked || selectedTileIndices.contains(i)
                      ? null
                      : () => onSelectTile(i),
                ),
            ],
          ),
          if (showActions) ...[
            const SizedBox(height: AppSpacing.space6),
            MiniGameScrambleActions(
              canReset: !locked && selectedTileIndices.isNotEmpty,
              canCheck: !locked && selectedTileIndices.length == q.tiles.length,
              onReset: onReset,
              onCheck: onCheck,
            ),
          ],
        ],
        if (q is MatchingFlashQuestion) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.vocabWordColumn,
                  style: text.labelLarge,
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Text(
                  context.l10n.vocabMeaningColumn,
                  style: text.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          for (var i = 0; i < q.pairs.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _choice(
                      context,
                      key: 'vocabWord-${q.pairs[i].id}',
                      text: q.pairs[i].word,
                      selected: selectedWordId == q.pairs[i].id,
                      matched: matchedWordIds.contains(q.pairs[i].id),
                      onTap: () => onSelectWord(q.pairs[i].id),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: _choice(
                      context,
                      key: 'vocabMeaning-${q.meaningOrder[i].id}',
                      text: q.meaningOrder[i].definitionVi!,
                      selected: selectedMeaningId == q.meaningOrder[i].id,
                      correctAnswer:
                          isCorrect != null &&
                          selectedWordId == q.meaningOrder[i].id,
                      matched: matchedWordIds.contains(q.meaningOrder[i].id),
                      onTap: () => onSelectMeaning(q.meaningOrder[i].id),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _sentence(BuildContext context, FillContextQuestion q) {
    final theme = Theme.of(context);
    final selected = q.options
        .where((word) => word.id == selectedOptionId)
        .firstOrNull;
    final spans = <InlineSpan>[];
    var end = 0;
    for (final blank in RegExp(r'_{4,}').allMatches(q.sentence)) {
      spans.add(TextSpan(text: q.sentence.substring(end, blank.start)));
      spans.add(
        TextSpan(
          text: selected?.word ?? blank.group(0),
          style: TextStyle(
            color: isCorrect == false
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationThickness: 2,
          ),
        ),
      );
      end = blank.end;
    }
    spans.add(TextSpan(text: q.sentence.substring(end)));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(selectedOptionId),
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMetrics.stateChange,
          builder: (context, value, child) =>
              Opacity(opacity: .7 + .3 * value, child: child),
          child: Text.rich(
            TextSpan(children: spans),
            key: const Key('miniGameSentence'),
            style: theme.textTheme.titleLarge?.copyWith(height: 1.5),
          ),
        ),
      ),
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
        return _letter(
          context,
          letter: '${index + 1}',
          key: Key('vocabEmptyTile-$index'),
          label: context.l10n.miniGameLetterSlot(index + 1),
          empty: true,
        );
      }
      final letter = q.tiles[selectedTileIndices[index]];
      return _letter(
        context,
        letter: letter,
        key: Key('vocabAnswerTile-$index'),
        label: context.l10n.vocabRemoveLetter(letter),
        assembled: true,
        onTap: locked ? null : () => onRemoveTile(index),
      );
    }).toList();
  }

  Widget _letter(
    BuildContext context, {
    required String letter,
    required Key key,
    required String label,
    VoidCallback? onTap,
    bool empty = false,
    bool used = false,
    bool assembled = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final size = math.max(
      AppMetrics.touchTarget,
      MediaQuery.textScalerOf(context).scale(20) + AppSpacing.space6,
    );
    final success =
        theme.extension<AppColorScheme>()?.success ?? colors.primary;
    final accent = assembled && isCorrect != null
        ? (isCorrect! ? success : colors.error)
        : colors.primary;
    return MiniGamePress(
      enabled: onTap != null,
      child: Semantics(
        label: label,
        button: !empty,
        enabled: onTap != null,
        excludeSemantics: true,
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: FilledButton.tonal(
            key: key,
            onPressed: onTap,
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.square(size),
              maximumSize: Size.square(size),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: assembled
                  ? colors.primaryContainer
                  : colors.surfaceContainerLow,
              foregroundColor: colors.onSurface,
              disabledForegroundColor: empty || used
                  ? colors.onSurfaceVariant
                  : accent,
              disabledBackgroundColor: assembled && isCorrect != null
                  ? Color.alphaBlend(
                      accent.withValues(alpha: .1),
                      colors.surface,
                    )
                  : colors.surfaceContainerLow,
              side: BorderSide(
                color: assembled ? accent : colors.outlineVariant,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMetrics.stateChange,
              child: used
                  ? const Icon(
                      Icons.check,
                      key: ValueKey('used'),
                      size: AppMetrics.iconSmall,
                    )
                  : Text(
                      letter,
                      key: ValueKey(letter),
                      style: empty
                          ? theme.textTheme.labelSmall
                          : theme.textTheme.titleMedium,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _options(
    BuildContext context,
    List<VocabularyWord> words, {
    bool images = false,
  }) => [
    for (var i = 0; i < words.length; i++)
      _choice(
        context,
        key: 'vocabOption-${words[i].id}',
        text: words[i].word,
        selected: selectedOptionId == words[i].id,
        correctAnswer: isCorrect != null && question.target.id == words[i].id,
        ordinal: i,
        imageUrl: images ? words[i].imageUrl : null,
        onTap: () => onChoose(words[i].id),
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
    int? ordinal,
    String? imageUrl,
  }) => MiniGameChoice(
    controlKey: Key(key),
    text: text,
    selected: selected,
    matched: matched,
    correct: correctAnswer || (selected && isCorrect == true),
    wrong: selected && isCorrect == false,
    ordinal: ordinal,
    imageUrl: imageUrl,
    onTap: locked || matched ? null : onTap,
  );
}
