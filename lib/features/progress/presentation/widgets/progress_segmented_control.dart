import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';

/// Equal-width options with one moving selection surface.
final class ProgressSegmentedControl<T> extends StatelessWidget {
  const ProgressSegmentedControl({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.icons = const {},
    this.optionKey,
    this.pill = false,
    super.key,
  });

  final Map<T, String> options;
  final Map<T, IconData> icons;
  final T selected;
  final ValueChanged<T> onSelected;
  final Key Function(T)? optionKey;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final entries = options.entries.toList();
    final index = entries.indexWhere((entry) => entry.key == selected);
    final radius = BorderRadius.circular(
      pill ? AppRadius.pill : AppRadius.large,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pill ? colors.primary.withValues(alpha: .08) : colors.surface,
        borderRadius: radius,
        border: Border.all(color: colors.primary.withValues(alpha: .1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Stack(
          children: [
            if (index >= 0)
              Positioned.fill(
                child: AnimatedAlign(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  alignment: AlignmentDirectional(
                    entries.length == 1
                        ? 0
                        : -1 + 2 * index / (entries.length - 1),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / entries.length,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pill
                            ? colors.surface
                            : Color.alphaBlend(
                                colors.primary.withValues(alpha: .08),
                                colors.surface,
                              ),
                        borderRadius: radius,
                        border: Border.all(
                          color: colors.primary.withValues(alpha: .1),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries)
                    Expanded(
                      child: Semantics(
                        selected: entry.key == selected,
                        button: true,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: optionKey?.call(entry.key),
                            borderRadius: radius,
                            onTap: () {
                              if (entry.key != selected) onSelected(entry.key);
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                child: Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 6,
                                    runSpacing: 2,
                                    children: [
                                      if (icons[entry.key] case final icon?)
                                        ExcludeSemantics(
                                          child: Icon(
                                            icon,
                                            size: 18,
                                            color: entry.key == selected
                                                ? colors.primary
                                                : colors.onSurfaceVariant,
                                          ),
                                        ),
                                      Text(
                                        entry.value,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: entry.key == selected
                                                  ? colors.primary
                                                  : colors.onSurfaceVariant,
                                              fontWeight: entry.key == selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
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
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
