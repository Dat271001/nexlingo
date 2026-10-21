import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

/// Single-selection filters, shared with the vocabulary dictionary.
class AppFilterBar<T> extends StatelessWidget {
  const AppFilterBar({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.optionKey,
    super.key,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final Key Function(T)? optionKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          for (final option in options.entries)
            ChoiceChip(
              key: optionKey?.call(option.key),
              label: Text(option.value),
              selected: selected == option.key,
              onSelected: (_) {
                if (selected != option.key) onSelected(option.key);
              },
              showCheckmark: true,
              checkmarkColor: colors.primary,
              iconTheme: const IconThemeData(size: 16),
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: selected == option.key
                    ? colors.primary
                    : colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
