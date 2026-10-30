import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../domain/skill_exercise.dart';

final class ExerciseQuestion extends StatelessWidget {
  const ExerciseQuestion({
    required this.item,
    required this.skill,
    required this.answer,
    required this.enabled,
    required this.onChanged,
    this.navigation,
    super.key,
  });
  final ExerciseItem item;
  final ExerciseSkill skill;
  final ExerciseAnswer? answer;
  final bool enabled;
  final ValueChanged<ExerciseAnswer> onChanged;
  final Widget? navigation;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final current = answer ?? ExerciseAnswer();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.rlgQuestion(item.position),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            ?navigation,
          ],
        ),
        const SizedBox(height: AppSpacing.space3),
        if (item.prompt.isNotEmpty)
          SelectableText(item.prompt, style: theme.textTheme.titleMedium),
        if (item.hint != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space2),
            child: Text(item.hint!, style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: AppSpacing.space4),
        switch (item.type) {
          ExerciseItemType.multipleChoice ||
          ExerciseItemType.trueFalse => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space2,
            children: [
              for (final option
                  in item.type == ExerciseItemType.multipleChoice
                      ? item.options
                      : [
                          ExerciseOption('TRUE', l.rlgTrue),
                          ExerciseOption('FALSE', l.rlgFalse),
                          if (skill == ExerciseSkill.reading)
                            ExerciseOption('NOT_GIVEN', l.rlgNotGiven),
                        ])
                Semantics(
                  selected: current.text == option.key,
                  child: OutlinedButton(
                    key: ValueKey('answer-${item.id}-${option.key}'),
                    onPressed: enabled
                        ? () => onChanged(ExerciseAnswer(text: option.key))
                        : null,
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      backgroundColor: current.text == option.key
                          ? theme.colorScheme.primaryContainer
                          : null,
                      side: BorderSide(
                        color: current.text == option.key
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Text(option.text),
                  ),
                ),
            ],
          ),
          ExerciseItemType.fillBlank ||
          ExerciseItemType.errorCorrection => TextFormField(
            key: ValueKey('text-${item.id}'),
            initialValue: current.text,
            enabled: enabled,
            maxLength: 500,
            minLines: 1,
            maxLines: 4,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            onChanged: (v) => onChanged(ExerciseAnswer(text: v)),
            decoration: InputDecoration(
              labelText: item.type == ExerciseItemType.errorCorrection
                  ? l.rlgCorrectionHint
                  : l.rlgAnswerHint,
            ),
          ),
          ExerciseItemType.ordering => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.rlgOrdering, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.space2),
              Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.all(AppSpacing.space3),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    for (final i in current.order)
                      InputChip(
                        key: ValueKey('placed-${item.id}-$i'),
                        label: Text(item.tokens[i]),
                        onDeleted: enabled
                            ? () => onChanged(
                                ExerciseAnswer(
                                  order: current.order
                                      .where((n) => n != i)
                                      .toList(),
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  for (var i = 0; i < item.tokens.length; i++)
                    if (!current.order.contains(i))
                      ActionChip(
                        key: ValueKey('token-${item.id}-$i'),
                        label: Text(item.tokens[i]),
                        onPressed: enabled
                            ? () => onChanged(
                                ExerciseAnswer(order: [...current.order, i]),
                              )
                            : null,
                      ),
                ],
              ),
            ],
          ),
          ExerciseItemType.matching => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.rlgMatching, style: theme.textTheme.labelLarge),
              for (final left in item.left)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.space3),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey((item.id, left.key, current.pairs[left.key])),
                    initialValue: current.pairs[left.key],
                    isExpanded: true,
                    itemHeight: null,
                    decoration: InputDecoration(
                      label: Text(left.text, maxLines: 3),
                    ),
                    items: [
                      for (final right in item.right)
                        DropdownMenuItem(
                          value: right.key,
                          child: Text(
                            right.text,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: enabled
                        ? (v) {
                            final pairs = {...current.pairs}
                              ..removeWhere(
                                (k, value) => k == left.key || value == v,
                              );
                            if (v != null) pairs[left.key] = v;
                            onChanged(ExerciseAnswer(pairs: pairs));
                          }
                        : null,
                  ),
                ),
            ],
          ),
        },
      ],
    );
  }
}
