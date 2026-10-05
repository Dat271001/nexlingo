import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';

/// A page band, not a card. The caller retains scrolling, SafeArea and state.
final class NexLingoLayeredContent extends StatelessWidget {
  const NexLingoLayeredContent({
    required this.header,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.space5),
    this.headerPadding = const EdgeInsets.all(AppSpacing.space5),
    this.brandedHeader = false,
    super.key,
  });

  final Widget header, child;
  final EdgeInsetsGeometry padding, headerPadding;
  final bool brandedHeader;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Stack(
        clipBehavior: Clip.none,
        children: [
          // Extend behind the sheet corners without measuring or fixing text height.
          Positioned.fill(
            bottom: -AppSpacing.space6,
            child: ColoredBox(
              color: brandedHeader
                  ? context.appColors.primarySubtle
                  : Theme.of(context).colorScheme.surface,
            ),
          ),
          Padding(padding: headerPadding, child: header),
        ],
      ),
      Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.x2Large),
        ),
        child: Padding(padding: padding, child: child),
      ),
    ],
  );
}
