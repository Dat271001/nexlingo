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
    final descriptions = products.where(
      (p) => plans.contains(p.plan) && p.description.trim().isNotEmpty,
    );
    return Column(
      key: const Key('billingPlanDescriptions'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final product in descriptions)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  billingPlanLabel(context, product.plan),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: selected == product.plan
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  product.description,
                  key: ValueKey('billingDescription-${product.plan.name}'),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.space4),
                const Divider(height: 1),
              ],
            ),
          ),
      ],
    );
  }
}
