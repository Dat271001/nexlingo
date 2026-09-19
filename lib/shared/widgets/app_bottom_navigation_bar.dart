import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

final class AppBottomNavigationItem {
  const AppBottomNavigationItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.semanticLabel,
  });
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final String? semanticLabel;
}

final class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  }) : assert(items.length > 1),
       assert(selectedIndex >= 0 && selectedIndex < items.length);
  final List<AppBottomNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelSmall!.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.15,
    );
    return DecoratedBox(
      key: const Key('appShellBottomBar'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth / items.length;
            var labelHeight = 0.0;
            for (final item in items) {
              final painter = TextPainter(
                text: TextSpan(text: item.label, style: labelStyle),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: math.max(1, width - 8));
              labelHeight = math.max(labelHeight, painter.height);
              painter.dispose();
            }
            return SizedBox(
              height: math.max(72, 44 + labelHeight),
              child: FocusTraversalGroup(
                policy: OrderedTraversalPolicy(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < items.length; index++)
                      Expanded(
                        child: KeyedSubtree(
                          key: Key('appShellNavItem-$index'),
                          child: FocusTraversalOrder(
                            order: NumericFocusOrder(index.toDouble()),
                            child: Semantics(
                              sortKey: OrdinalSortKey(index.toDouble()),
                              button: true,
                              selected: selectedIndex == index,
                              label:
                                  items[index].semanticLabel ??
                                  items[index].label,
                              onTap: () => onSelected(index),
                              excludeSemantics: true,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => onSelected(index),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 6,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        AnimatedContainer(
                                          duration:
                                              MediaQuery.disableAnimationsOf(
                                                context,
                                              )
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 140,
                                                ),
                                          width: 48,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: selectedIndex == index
                                                ? theme
                                                      .colorScheme
                                                      .primaryContainer
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: Icon(
                                            selectedIndex == index
                                                ? items[index].selectedIcon ??
                                                      items[index].icon
                                                : items[index].icon,
                                            size: 24,
                                            color: selectedIndex == index
                                                ? theme.colorScheme.primary
                                                : theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          items[index].label,
                                          textAlign: TextAlign.center,
                                          style: labelStyle.copyWith(
                                            fontWeight: selectedIndex == index
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: selectedIndex == index
                                                ? theme.colorScheme.primary
                                                : theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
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
            );
          },
        ),
      ),
    );
  }
}
