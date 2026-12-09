import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      const SizedBox(height: AppSpacing.space2),
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0)
          const Divider(
            height: 1,
            indent: AppMetrics.iconSmall + AppSpacing.space3,
          ),
        children[i],
      ],
    ],
  );
}
