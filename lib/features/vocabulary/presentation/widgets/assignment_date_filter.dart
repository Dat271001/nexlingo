import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/entities/assignment_deadline_range.dart';

final class AssignmentDateFilter extends StatefulWidget {
  const AssignmentDateFilter({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final AssignmentDeadlineRange? selected;
  final ValueChanged<AssignmentDeadlineRange?> onChanged;

  @override
  State<AssignmentDateFilter> createState() => _AssignmentDateFilterState();
}

final class _AssignmentDateFilterState extends State<AssignmentDateFilter> {
  bool _opening = false;

  Future<void> _pick() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final range = widget.selected;
      final selected = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100, 12, 31),
        initialDateRange: range == null
            ? null
            : DateTimeRange(start: range.start, end: range.end),
        helpText: context.l10n.assignmentDateRangeTitle,
      );
      if (!mounted || selected == null) return;
      if (selected.start == range?.start && selected.end == range?.end) return;
      widget.onChanged(AssignmentDeadlineRange(selected.start, selected.end));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final selected = widget.selected;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dates = selected == null
        ? null
        : (selected.start.year == DateTime.now().year &&
              selected.end.year == DateTime.now().year)
        ? DateFormat.Md(locale)
        : DateFormat.yMd(locale);
    final label = selected == null
        ? l.roundDeadline
        : '${dates!.format(selected.start)} – ${dates.format(selected.end)}';
    final tooltip = selected == null
        ? l.assignmentDateRangeTitle
        : '${l.roundDeadline}: ${DateFormat.yMd(locale).format(selected.start)}'
              ' – ${DateFormat.yMd(locale).format(selected.end)}';
    final color = selected == null
        ? theme.colorScheme.onSurface
        : theme.colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: tooltip,
          child: Semantics(
            selected: selected != null,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const Key('assignmentDatePicker'),
                onTap: _opening ? null : _pick,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                    ),
                    decoration: BoxDecoration(
                      color: selected == null
                          ? null
                          : theme.colorScheme.primary.withValues(alpha: .06),
                      border: Border.all(
                        color: selected == null
                            ? theme.colorScheme.outlineVariant
                            : theme.colorScheme.primary.withValues(alpha: .4),
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.date_range_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Text(
                          label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (selected != null)
          IconButton(
            key: const Key('assignmentClearDates'),
            tooltip: l.assignmentClearDateRange,
            onPressed: _opening ? null : () => widget.onChanged(null),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
      ],
    );
  }
}
