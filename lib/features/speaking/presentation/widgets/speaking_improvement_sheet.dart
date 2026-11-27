import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/entities/speaking_models.dart';

typedef _Improvement = ({String? original, String suggestion, String? reason});

List<_Improvement> _improvements(SpeakingTurn turn) => [
  for (final item in turn.grammarErrors)
    if (_actionable(item.original, item.correction))
      (
        original: item.original,
        suggestion: item.correction!.trim(),
        reason: item.explanation,
      ),
  for (final item in turn.vocabularySuggestions)
    if (_actionable(item.original, item.suggestion))
      (
        original: item.original,
        suggestion: item.suggestion!.trim(),
        reason: item.reason,
      ),
];

bool _actionable(String? original, String? suggestion) =>
    suggestion?.trim().isNotEmpty == true &&
    suggestion!.trim() != original?.trim();

bool hasSpeakingImprovements(SpeakingTurn turn) =>
    turn.evaluationStatus == SpeakingEvaluationStatus.completed &&
    _improvements(turn).isNotEmpty;

final class SpeakingImprovementAction extends StatelessWidget {
  const SpeakingImprovementAction({required this.turn, super.key});
  final SpeakingTurn turn;

  @override
  Widget build(BuildContext context) {
    if (turn.evaluationStatus != SpeakingEvaluationStatus.completed) {
      return const SizedBox.shrink();
    }
    final items = _improvements(turn);
    if (items.isEmpty) return const SizedBox.shrink();
    final color = Theme.of(context).colorScheme.onPrimary;
    return Align(
      alignment: Alignment.centerRight,
      child: OutlinedButton(
        key: ValueKey('speakingImprove-${turn.id}'),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          backgroundColor: Colors.transparent,
          side: BorderSide(color: color.withValues(alpha: .65)),
          minimumSize: const Size(0, AppSpacing.space8),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
          textStyle: Theme.of(context).textTheme.labelMedium,
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (context) => _ImprovementSheet(items: items),
        ),
        child: Text(context.l10n.speakingImprove),
      ),
    );
  }
}

final class _ImprovementSheet extends StatelessWidget {
  const _ImprovementSheet({required this.items});
  final List<_Improvement> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
              ),
              child: Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Text(
                      l.speakingImproveSentence,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                key: const Key('speakingImprovementSheet'),
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.space6),
                      if (items[i].original?.trim().isNotEmpty == true) ...[
                        Text(
                          l.speakingYouSaid,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        SelectableText(
                          items[i].original!,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.space4),
                      ],
                      Text(
                        l.speakingSuggestedPhrase,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      SelectableText(
                        items[i].suggestion,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (items[i].reason?.trim().isNotEmpty == true) ...[
                        const SizedBox(height: AppSpacing.space3),
                        Text(
                          items[i].reason!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
