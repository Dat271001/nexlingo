import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class NexLingoFilterMenu<T> extends StatelessWidget {
  const NexLingoFilterMenu({
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelected,
    this.enabled = true,
    this.optionKey,
    super.key,
  });

  final String title;
  final T selected;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;
  final bool enabled;
  final Key Function(T)? optionKey;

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
        style: const ButtonStyle(
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
        ),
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
                key:
                    optionKey?.call(entry.key) ??
                    ValueKey('$title-option-${entry.key}'),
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
