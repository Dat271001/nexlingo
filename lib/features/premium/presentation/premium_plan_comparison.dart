import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../domain/billing_models.dart';

String billingPlanLabel(BuildContext context, BillingPlan plan) =>
    plan == BillingPlan.basic
    ? context.l10n.billingBasicPlan
    : plan.value.replaceAll('_', ' ');

final class PremiumPlanComparison extends StatelessWidget {
  const PremiumPlanComparison({
    required this.plans,
    required this.selected,
    required this.products,
    super.key,
  });
  final List<BillingPlan> plans;
  final BillingPlan selected;
  final List<BillingProduct> products;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('billingPlanDescriptions'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final plan in plans)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  billingPlanLabel(context, plan),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: selected == plan
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
                _PlanBenefits(
                  key: ValueKey('billingDescription-${plan.name}'),
                  lines: _planDescription(context, plan, products),
                ),
                if (products
                        .where((p) => p.plan == plan)
                        .firstOrNull
                        ?.tutorDailyLimit
                    case final limit? when limit >= 0) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(context.l10n.billingTutorDailyLimit(limit)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.space4),
                const Divider(height: 1),
              ],
            ),
          ),
      ],
    );
  }
}

List<String> _planDescription(
  BuildContext context,
  BillingPlan plan,
  List<BillingProduct> products,
) {
  final description = plan == BillingPlan.basic
      ? context.l10n.billingBasicDescription
      : products.where((p) => p.plan == plan).firstOrNull?.description ??
            context.l10n.billingUnavailable;
  final lines = description
      .split(RegExp(r'\r?\n|•|\s*;\s*|\s+·\s+'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);
  return lines.isEmpty ? [description] : lines;
}

final class _PlanBenefits extends StatelessWidget {
  const _PlanBenefits({required this.lines, super.key});
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_rounded, size: 18, color: colors.primary),
                const SizedBox(width: AppSpacing.space2),
                Expanded(child: Text(line, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
