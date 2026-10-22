import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';

import '../domain/billing_models.dart';

String billingPlanLabel(BuildContext context, BillingPlan plan) =>
    plan == BillingPlan.basic
    ? context.l10n.billingBasicPlan
    : plan.value.replaceAll('_', ' ');

final class PremiumPlanComparison extends StatelessWidget {
  const PremiumPlanComparison({
    required this.plans,
    required this.selected,
    super.key,
  });
  final List<BillingPlan> plans;
  final BillingPlan selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Display copy follows the supplied production catalog, not access rules.
    final benefits = [
      (id: 'core', label: l.billingBenefitCore, from: BillingPlan.basic),
      (id: 'ai', label: l.billingBenefitAi, from: BillingPlan.premium),
      (
        id: 'scenarios',
        label: l.billingBenefitScenarios,
        from: BillingPlan.premium,
      ),
      (id: 'turns', label: l.billingBenefitTurns, from: BillingPlan.premium),
      (id: 'teacher', label: l.billingBenefitTeacher, from: BillingPlan.proMax),
      (
        id: 'feedback',
        label: l.billingBenefitFeedback,
        from: BillingPlan.proMax,
      ),
    ];
    Widget status(String id, String label, BillingPlan from, BillingPlan plan) {
      final included = plan.index >= from.index;
      return Semantics(
        label:
            '${billingPlanLabel(context, plan)}, $label, '
            '${included ? l.billingIncluded : l.billingNotIncluded}',
        child: ExcludeSemantics(
          child: Icon(
            key: ValueKey('billingBenefit-$id-${plan.name}'),
            included ? Icons.check_rounded : Icons.remove_rounded,
            color: included ? context.appColors.success : colors.outline,
            size: 22,
          ),
        ),
      );
    }

    Widget label(String text, BillingPlan from) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: from != BillingPlan.basic && selected.index >= from.index
              ? FontWeight.w600
              : FontWeight.w400,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final largeText =
                constraints.maxWidth < 280 ||
                MediaQuery.textScalerOf(context).scale(14) > 18;
            if (largeText) {
              return Column(
                key: const Key('billingComparisonStacked'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final benefit in benefits) ...[
                    label(benefit.label, benefit.from),
                    Wrap(
                      spacing: AppSpacing.space4,
                      runSpacing: AppSpacing.space2,
                      children: [
                        for (final plan in plans)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              status(
                                benefit.id,
                                benefit.label,
                                benefit.from,
                                plan,
                              ),
                              const SizedBox(width: AppSpacing.space1),
                              Text(
                                billingPlanLabel(context, plan),
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Divider(height: 1, color: colors.outlineVariant),
                  ],
                ],
              );
            }
            return Table(
              key: const Key('billingComparisonTable'),
              columnWidths: const {0: FlexColumnWidth(1.9)},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              border: TableBorder(
                horizontalInside: BorderSide(color: colors.outlineVariant),
              ),
              children: [
                TableRow(
                  children: [
                    Text(l.billingBenefits, style: theme.textTheme.labelSmall),
                    for (final plan in plans)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.space3,
                        ),
                        child: Text(
                          billingPlanLabel(context, plan),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: selected == plan
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
                for (final benefit in benefits)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpacing.space2,
                        ),
                        child: label(benefit.label, benefit.from),
                      ),
                      for (final plan in plans)
                        TableCell(
                          verticalAlignment: TableCellVerticalAlignment.fill,
                          child: ColoredBox(
                            color: plan == selected
                                ? colors.primary.withValues(alpha: .05)
                                : Colors.transparent,
                            child: Center(
                              child: status(
                                benefit.id,
                                benefit.label,
                                benefit.from,
                                plan,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
