import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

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
    final colors = theme.colorScheme;
    // Compact labels retain full semantics; page text scaling is unchanged.
    final labelScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 1.5);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMetrics.navigationChange;
    final labelStyle = theme.textTheme.labelSmall!.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.15,
    );
    // Only the pill's decorative edge may extend into the home-indicator inset.
    // The buttons stay entirely above it.
    final ios = theme.platform == TargetPlatform.iOS;
    final inset = MediaQuery.paddingOf(context).bottom;
    final edge = ios ? math.min(inset, AppSpacing.space2.toDouble()) : 0.0;
    return Padding(
      padding: EdgeInsets.only(bottom: ios ? inset - edge : 0),
      child: SafeArea(
        key: const Key('appShellBottomBar'),
        top: false,
        bottom: !ios,
        minimum: EdgeInsets.fromLTRB(
          AppSpacing.space3,
          AppSpacing.space2,
          AppSpacing.space3,
          ios ? 0 : AppSpacing.space2,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppMetrics.homeContentMaxWidth,
            ),
            child: Material(
              key: const Key('appShellNavSurface'),
              color: colors.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 9,
              shadowColor: colors.shadow.withValues(alpha: .23),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: .5),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.space1,
                  3,
                  AppSpacing.space1,
                  3 + edge,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth / items.length;
                    var labelHeight = 0.0;
                    for (final item in items) {
                      final painter =
                          TextPainter(
                            text: TextSpan(text: item.label, style: labelStyle),
                            textDirection: Directionality.of(context),
                            textScaler: labelScaler,
                            locale: Localizations.maybeLocaleOf(context),
                          )..layout(
                            maxWidth: math.max(1, width - AppSpacing.space2),
                          );
                      labelHeight = math.max(labelHeight, painter.height);
                      painter.dispose();
                    }
                    return SizedBox(
                      height: math.max(
                        48,
                        AppMetrics.iconSmall + 10 + labelHeight,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          IgnorePointer(
                            child: AnimatedAlign(
                              key: const Key('appShellNavIndicatorMotion'),
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              alignment: AlignmentDirectional(
                                -1 + 2 * selectedIndex / (items.length - 1),
                                0,
                              ),
                              child: FractionallySizedBox(
                                widthFactor: 1 / items.length,
                                heightFactor: 1,
                                child: DecoratedBox(
                                  key: const Key('appShellNavIndicator'),
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          FocusTraversalGroup(
                            policy: OrderedTraversalPolicy(),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (
                                  var index = 0;
                                  index < items.length;
                                  index++
                                )
                                  Expanded(
                                    child: FocusTraversalOrder(
                                      key: Key('appShellNavItem-$index'),
                                      order: NumericFocusOrder(
                                        index.toDouble(),
                                      ),
                                      child: Semantics(
                                        sortKey: OrdinalSortKey(
                                          index.toDouble(),
                                        ),
                                        button: true,
                                        selected: selectedIndex == index,
                                        label:
                                            items[index].semanticLabel ??
                                            items[index].label,
                                        onTap: () => onSelected(index),
                                        excludeSemantics: true,
                                        child: InkWell(
                                          onTap: () => onSelected(index),
                                          splashFactory: NoSplash.splashFactory,
                                          splashColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.pill,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.space1,
                                              vertical: AppSpacing.space1,
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                SizedBox.square(
                                                  dimension:
                                                      AppMetrics.iconSmall,
                                                  child: AnimatedSwitcher(
                                                    duration: duration,
                                                    child: Icon(
                                                      selectedIndex == index
                                                          ? items[index]
                                                                    .selectedIcon ??
                                                                items[index]
                                                                    .icon
                                                          : items[index].icon,
                                                      key: ValueKey(
                                                        selectedIndex == index,
                                                      ),
                                                      size:
                                                          AppMetrics.iconSmall,
                                                      color:
                                                          selectedIndex == index
                                                          ? colors.primary
                                                          : colors.onSurface,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                AnimatedDefaultTextStyle(
                                                  duration: duration,
                                                  curve: Curves.easeOutCubic,
                                                  style: labelStyle.copyWith(
                                                    fontWeight:
                                                        selectedIndex == index
                                                        ? FontWeight.w600
                                                        : FontWeight.w400,
                                                    color:
                                                        selectedIndex == index
                                                        ? colors.primary
                                                        : colors.onSurface,
                                                  ),
                                                  child: Text(
                                                    items[index].label,
                                                    textScaler: labelScaler,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ],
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
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
