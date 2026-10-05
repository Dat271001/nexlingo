import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';

final class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({required this.title, this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    final heading = Semantics(
      header: true,
      child: Text(title, style: AppTypography.sectionTitle(context)),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (trailing != null &&
            constraints.maxWidth < 360 &&
            MediaQuery.textScalerOf(context).scale(14) > 21) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              const SizedBox(height: AppSpacing.space2),
              Align(alignment: Alignment.centerRight, child: trailing),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: heading),
            if (trailing != null) const SizedBox(width: AppSpacing.space2),
            ?trailing,
          ],
        );
      },
    );
  }
}
