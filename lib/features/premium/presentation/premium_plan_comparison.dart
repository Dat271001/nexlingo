import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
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
    final features = _features(context, plans, products);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560 ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        return Column(
          key: const Key('billingPlanDescriptions'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (compact)
              for (final plan in plans)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                  child: _CompactPlanComparison(
                    key: ValueKey('billingDescription-${plan.name}'),
                    plan: plan,
                    selected: selected == plan,
                    features: features,
                  ),
                )
            else
              _WidePlanComparison(
                plans: plans,
                selected: selected,
                features: features,
              ),
          ],
        );
      },
    );
  }
}

List<_BillingFeature> _features(
  BuildContext context,
  List<BillingPlan> plans,
  List<BillingProduct> products,
) {
  final labelsByPlan = <BillingPlan, List<String>>{};
  final inherited = <BillingPlan>{};
  for (final plan in plans) {
    final product = products.where((item) => item.plan == plan).firstOrNull;
    final backendDescription = product?.description.trim() ?? '';
    final description = plan == BillingPlan.basic
        ? context.l10n.billingBasicDescription
        : backendDescription.isEmpty
        ? context.l10n.billingUnavailable
        : backendDescription;
    final labels = _descriptionLines(description);
    final tutorLimit = product?.tutorDailyLimit;
    if (tutorLimit != null && tutorLimit >= 0) {
      labels.add(context.l10n.billingTutorDailyLimit(tutorLimit));
    }
    labelsByPlan[plan] = labels;
    if (labels.any(_isPremiumInheritanceMarker)) inherited.add(plan);
  }

  final features = <_BillingFeature>[];
  final byKey = <String, _BillingFeature>{};
  for (final plan in plans) {
    for (final label in labelsByPlan[plan] ?? const <String>[]) {
      if (_isPremiumInheritanceMarker(label)) continue;
      final key = _featureKey(label);
      if (key.isEmpty) continue;
      final feature = byKey[key];
      if (feature != null) {
        feature.includedIn.add(plan);
      } else {
        final created = _BillingFeature(label: label, includedIn: {plan});
        byKey[key] = created;
        features.add(created);
      }
    }
  }

  if (inherited.contains(BillingPlan.proMax)) {
    for (final feature in features) {
      if (feature.includedIn.contains(BillingPlan.premium)) {
        feature.includedIn.add(BillingPlan.proMax);
      }
    }
  }
  return features;
}

List<String> _descriptionLines(String description) {
  final sections = description
      .split(RegExp(r'\r?\n|•|·|;'))
      .map((section) => section.trim())
      .where((section) => section.isNotEmpty);
  final result = <String>[];
  for (var section in sections) {
    final colon = section.indexOf(':');
    if (colon >= 0 && colon < section.length - 1) {
      final prefix = section.substring(0, colon).toLowerCase();
      if (prefix.contains('gói') || prefix.contains('plan')) {
        section = section.substring(colon + 1).trim();
      }
    }
    final commaParts = section
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty);
    result.addAll(commaParts.map(_cleanFeatureLabel));
  }
  return result.where((label) => label.isNotEmpty).toList();
}

String _cleanFeatureLabel(String value) => value
    .replaceFirst(RegExp(r'^(?:cộng|plus|and)\s+', caseSensitive: false), '')
    .replaceFirst(RegExp(r'^[•·\-*]\s*'), '')
    .trim();

String _featureKey(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

bool _isPremiumInheritanceMarker(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('toàn bộ quyền lợi premium') ||
      normalized.contains('everything in premium') ||
      normalized.contains('all premium benefits');
}

final class _BillingFeature {
  _BillingFeature({required this.label, required this.includedIn});
  final String label;
  final Set<BillingPlan> includedIn;
}

final class _WidePlanComparison extends StatelessWidget {
  const _WidePlanComparison({
    required this.plans,
    required this.selected,
    required this.features,
  });
  final List<BillingPlan> plans;
  final BillingPlan selected;
  final List<_BillingFeature> features;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Column(
          children: [
            _ComparisonRow(
              label: context.l10n.billingBenefits,
              plans: plans,
              selected: selected,
              header: true,
              cells: [
                for (final plan in plans)
                  _PlanHeader(plan: plan, selected: selected == plan),
              ],
            ),
            for (var index = 0; index < features.length; index++) ...[
              const Divider(height: 1),
              _ComparisonRow(
                label: features[index].label,
                plans: plans,
                selected: selected,
                cells: [
                  for (final plan in plans)
                    _FeatureMark(
                      included: features[index].includedIn.contains(plan),
                      feature: features[index].label,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _CompactPlanComparison extends StatelessWidget {
  const _CompactPlanComparison({
    required this.plan,
    required this.selected,
    required this.features,
    super.key,
  });
  final BillingPlan plan;
  final bool selected;
  final List<_BillingFeature> features;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: .06),
                colors.surface,
              )
            : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              billingPlanLabel(context, plan),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: selected ? colors.primary : colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            for (final feature in features) ...[
              _CompactFeatureRow(
                feature: feature,
                included: feature.includedIn.contains(plan),
              ),
              if (feature != features.last)
                const SizedBox(height: AppSpacing.space2),
            ],
          ],
        ),
      ),
    );
  }
}

final class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.plans,
    required this.selected,
    required this.cells,
    this.header = false,
  });
  final String label;
  final List<BillingPlan> plans;
  final BillingPlan selected;
  final List<Widget> cells;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: (header
                      ? theme.textTheme.labelLarge
                      : theme.textTheme.bodyMedium)
                  ?.copyWith(
                fontWeight: header ? FontWeight.w800 : FontWeight.w500,
                color: header ? colors.onSurface : colors.onSurfaceVariant,
              ),
            ),
          ),
          for (var index = 0; index < plans.length; index++)
            Expanded(
              flex: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selected == plans[index] && !header
                      ? colors.primaryContainer.withValues(alpha: .35)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space1,
                    vertical: AppSpacing.space1,
                  ),
                  child: Align(
                    alignment: Alignment.center,
                    child: cells[index],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.plan, required this.selected});
  final BillingPlan plan;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      key: ValueKey('billingDescription-${plan.name}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          billingPlanLabel(context, plan),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: selected ? colors.primary : colors.onSurface,
          ),
        ),
      ],
    );
  }
}

final class _FeatureMark extends StatelessWidget {
  const _FeatureMark({required this.included, required this.feature});
  final bool included;
  final String feature;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = included
        ? '${context.l10n.billingIncluded}: $feature'
        : '${context.l10n.billingNotIncluded}: $feature';
    return Semantics(
      label: label,
      child: Icon(
        included ? Icons.check_circle_rounded : Icons.remove_circle_outline,
        size: 20,
        color: included ? colors.primary : colors.outline,
      ),
    );
  }
}

final class _CompactFeatureRow extends StatelessWidget {
  const _CompactFeatureRow({required this.feature, required this.included});
  final _BillingFeature feature;
  final bool included;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FeatureMark(included: included, feature: feature.label),
          const SizedBox(width: AppSpacing.space2),
          Expanded(child: Text(feature.label)),
        ],
      );
}
