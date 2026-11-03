import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/use_cases/read_assignment_page.dart';

class AssignmentStatusDropdown extends StatelessWidget {
  const AssignmentStatusDropdown({
    required this.selected,
    required this.onSelected,
    this.compact = false,
    super.key,
  });

  final AssignmentStatusFilter selected;
  final ValueChanged<AssignmentStatusFilter> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final labels = {
      AssignmentStatusFilter.all: l.roundAll,
      AssignmentStatusFilter.todo: l.roundTodo,
      AssignmentStatusFilter.submitted: l.roundSubmitted,
      AssignmentStatusFilter.graded: l.roundGraded,
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: PopupMenuButton<AssignmentStatusFilter>(
          key: const Key('assignmentStatusMenu'),
          tooltip: l.vocabFilters,
          initialValue: selected,
          position: PopupMenuPosition.under,
          color: theme.colorScheme.surface,
          elevation: 2,
          shadowColor: theme.colorScheme.shadow.withValues(alpha: .12),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          onSelected: onSelected,
          itemBuilder: (context) => [
            for (final option in labels.entries)
              PopupMenuItem(
                value: option.key,
                child: Row(
                  children: [
                    Expanded(child: Text(option.value)),
                    const SizedBox(width: AppSpacing.space2),
                    SizedBox.square(
                      dimension: 20,
                      child: option.key == selected
                          ? Icon(
                              Icons.check,
                              size: 20,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
          ],
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 6 : 0),
            child: Container(
              key: const Key('assignmentStatusOutline'),
              constraints: BoxConstraints(minHeight: compact ? 36 : 48),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space3,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Flexible(
                    child: Text(
                      labels[selected]!,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  const Icon(Icons.expand_more, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
