import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import 'exercise_catalog_cubit.dart';

final class GrammarCatalogFilters extends StatelessWidget {
  const GrammarCatalogFilters({
    required this.state,
    required this.onLevel,
    required this.onTopic,
    super.key,
  });

  final ExerciseCatalogState state;
  final ValueChanged<String?> onLevel;
  final ValueChanged<int?> onTopic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final vietnamese = Localizations.localeOf(context).languageCode == 'vi';
    final level = _FilterMenu<String?>(
      key: const Key('grammarLevelFilter'),
      title: l.rlgLevelFilter,
      selected: state.cefr,
      options: {
        null: l.rlgAllLevels,
        for (final value in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) value: value,
      },
      onSelected: onLevel,
    );
    final topic = _FilterMenu<int?>(
      key: const Key('grammarTopicFilter'),
      title: l.rlgGrammarFilter,
      selected: state.grammarPointId,
      enabled: !state.loading && state.points.isNotEmpty,
      options: {
        null: l.rlgAllGrammar,
        for (final point in state.points)
          point.id: vietnamese ? point.nameVi : point.nameEn,
      },
      onSelected: onTopic,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        if (constraints.maxWidth < 280 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              level,
              const SizedBox(height: AppSpacing.space2),
              topic,
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 2, child: level),
            const SizedBox(width: AppSpacing.space2),
            Expanded(flex: 3, child: topic),
          ],
        );
      },
    );
  }
}

final class _FilterMenu<T> extends StatelessWidget {
  const _FilterMenu({
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final String title;
  final T selected;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = selected != null;
    final label = active ? options[selected] ?? title : title;
    final foreground = active
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return LayoutBuilder(
      builder: (context, constraints) => PopupMenuButton<MapEntry<T, String>>(
        tooltip: '$title: ${options[selected] ?? label}',
        enabled: enabled,
        position: PopupMenuPosition.under,
        offset: const Offset(0, AppSpacing.space1),
        constraints: BoxConstraints(
          minWidth: constraints.maxWidth,
          maxWidth: constraints.maxWidth,
          maxHeight: 280,
        ),
        color: theme.colorScheme.surface,
        elevation: 3,
        shadowColor: theme.colorScheme.primary.withValues(alpha: .16),
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        menuPadding: const EdgeInsets.all(AppSpacing.space1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        onSelected: (entry) {
          if (entry.key != selected) onSelected(entry.key);
        },
        itemBuilder: (context) => [
          for (final entry in options.entries)
            PopupMenuItem(
              value: entry,
              padding: EdgeInsets.zero,
              child: Container(
                key: ValueKey('$title-option-${entry.key}'),
                constraints: const BoxConstraints(
                  minHeight: AppMetrics.touchTarget,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: AppSpacing.space2,
                ),
                decoration: BoxDecoration(
                  color: entry.key == selected
                      ? theme.colorScheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.value,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: entry.key == selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                          fontWeight: entry.key == selected
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ),
                    if (entry.key == selected) ...[
                      const SizedBox(width: AppSpacing.space2),
                      Icon(
                        Icons.check_rounded,
                        size: AppMetrics.iconSmall,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
        child: Container(
          constraints: const BoxConstraints(minHeight: AppMetrics.touchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space3,
            vertical: AppSpacing.space2,
          ),
          decoration: BoxDecoration(
            color: active
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surface,
            border: Border.all(
              color: active
                  ? theme.colorScheme.primary.withValues(alpha: .25)
                  : theme.colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space1),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: AppMetrics.iconSmall,
                color: foreground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
