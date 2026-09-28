import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class SetupMetricCard extends StatelessWidget {
  const SetupMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    this.valueKey,
    super.key,
  });
  final String label, value;
  final IconData icon;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.space3),
            Text(value, key: valueKey, style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.space1),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

final class SetupMetricGrid extends StatelessWidget {
  const SetupMetricGrid({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final twoColumns =
          constraints.maxWidth >= 280 &&
          MediaQuery.textScalerOf(context).scale(16) <= 22;
      final width = twoColumns
          ? (constraints.maxWidth - AppSpacing.space3) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: AppSpacing.space3,
        runSpacing: AppSpacing.space3,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
