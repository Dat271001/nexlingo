import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';

final class AppShell extends StatefulWidget {
  const AppShell({
    required this.navigationShell,
    required this.showNavigation,
    required this.onBranchChanging,
    super.key,
  });
  final StatefulNavigationShell navigationShell;
  final bool showNavigation;
  final Future<Object?> Function() onBranchChanging;
  @override
  State<AppShell> createState() => _AppShellState();
}

final class _AppShellState extends State<AppShell> {
  final _focus = LearningFocusController();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _goBranch(int index) {
    if (!widget.showNavigation ||
        _focus.focused ||
        index == widget.navigationShell.currentIndex) {
      return;
    }
    unawaited(widget.onBranchChanging());
    widget.navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      AppBottomNavigationItem(
        label: l10n.homeTab,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      AppBottomNavigationItem(
        label: l10n.roadmapTab,
        icon: Icons.near_me_outlined,
        selectedIcon: Icons.near_me_rounded,
      ),
      AppBottomNavigationItem(
        label: l10n.practiceTab,
        icon: Icons.fitness_center_outlined,
        selectedIcon: Icons.fitness_center_rounded,
      ),
      AppBottomNavigationItem(
        label: l10n.progressTab,
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart_rounded,
      ),
      AppBottomNavigationItem(
        label: l10n.profileNavigationTab,
        icon: Icons.person_outline,
        selectedIcon: Icons.person_rounded,
      ),
    ];
    return LearningFocusScope(
      controller: _focus,
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, _) => Scaffold(
          body: widget.navigationShell,
          bottomNavigationBar: !widget.showNavigation || _focus.focused
              ? null
              : AppBottomNavigationBar(
                  items: items,
                  selectedIndex: widget.navigationShell.currentIndex,
                  onSelected: _goBranch,
                ),
        ),
      ),
    );
  }
}
