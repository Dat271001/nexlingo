import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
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
  });

  final List<AppBottomNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Chiều cao thực của phần bottom navigation,
  /// chưa tính system navigation inset.
  static const double barHeight = 64;

  /// Khoảng page cần chừa nếu bottom bar đang được overlay
  /// phía trên page content.
  static double contentClearance(BuildContext context) {
    return barHeight +
        MediaQuery.paddingOf(context).bottom +
        AppSpacing.space3;
  }

  @override
  Widget build(BuildContext context) {
    assert(
    items.isNotEmpty,
    'AppBottomNavigationBar requires at least one item.',
    );

    assert(
    selectedIndex >= 0 && selectedIndex < items.length,
    'selectedIndex must be inside items range.',
    );

    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          /*
           * Chỉ có đường phân cách nhẹ phía trên.
           *
           * Không boxShadow để tránh cảm giác
           * "bóng mờ" ở bottom bar.
           */
          Container(
            height: 1,
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: 0.45,
            ),
          ),

          SizedBox(
            height: barHeight,
            child: Row(
              children: List<Widget>.generate(
                items.length,
                    (index) {
                  final item = items[index];

                  return Expanded(
                    child: _BottomNavigationItem(
                      key: ValueKey<String>(
                        'bottomNavigationItem-$index',
                      ),
                      item: item,
                      selected: index == selectedIndex,
                      onTap: () {
                        onSelected(index);
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          /*
           * Android gesture/navigation inset.
           *
           * Chỉ là background surface,
           * hoàn toàn không có effect.
           */
          if (bottomInset > 0)
            SizedBox(
              height: bottomInset,
            ),
        ],
      ),
    );
  }
}

final class _BottomNavigationItem extends StatelessWidget {
  const _BottomNavigationItem({
    required this.item,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AppBottomNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color foregroundColor = selected
        ? AppColors.primary
        : theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.72,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: item.semanticLabel ?? item.label,


      child: GestureDetector(
        behavior: HitTestBehavior.opaque,

        onTap: onTap,

        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space1,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                /*
                 * Chỉ đổi icon khi selected.
                 *
                 * Không AnimatedContainer,
                 * không background/pill phía sau.
                 */
                Icon(
                  selected
                      ? item.selectedIcon ?? item.icon
                      : item.icon,
                  size: 25,
                  color: foregroundColor,
                ),

                const SizedBox(height: 4),

                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foregroundColor,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}