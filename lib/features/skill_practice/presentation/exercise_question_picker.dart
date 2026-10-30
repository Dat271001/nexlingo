import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class ExerciseQuestionPicker extends StatelessWidget {
  const ExerciseQuestionPicker({
    required this.positions,
    required this.unanswered,
    required this.selected,
    super.key,
  });

  final List<int> positions;
  final Set<int> unanswered;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          0,
          AppSpacing.space4,
          AppSpacing.space6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.rlgQuestions,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final extent = (40 * scale).clamp(
                    AppMetrics.touchTarget,
                    double.infinity,
                  );
                  final columns =
                      ((constraints.maxWidth + AppSpacing.space2) /
                              (extent + AppSpacing.space2))
                          .floor()
                          .clamp(1, 12);
                  return GridView.builder(
                    shrinkWrap: true,
                    itemCount: positions.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisExtent: extent,
                      crossAxisSpacing: AppSpacing.space2,
                      mainAxisSpacing: AppSpacing.space2,
                    ),
                    itemBuilder: (context, index) {
                      final answered = !unanswered.contains(index);
                      return Semantics(
                        button: true,
                        selected: index == selected,
                        label: l.rlgQuestion(positions[index]),
                        value: answered
                            ? l.rlgQuestionAnswered
                            : l.rlgQuestionNotAnswered,
                        child: ExcludeSemantics(
                          child: OutlinedButton(
                            key: ValueKey('question-nav-$index'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              backgroundColor: answered
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.surface,
                              foregroundColor: answered
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                              side: BorderSide(
                                color: index == selected || answered
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant,
                                width: index == selected ? 2 : 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.medium,
                                ),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(index),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${positions[index]}'),
                                if (index == selected) ...[
                                  const SizedBox(width: AppSpacing.space1),
                                  const Icon(Icons.circle, size: 6),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
