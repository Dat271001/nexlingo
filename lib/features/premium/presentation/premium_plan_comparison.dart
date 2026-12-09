import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../domain/billing_models.dart';

String billingPlanLabel(BuildContext context, BillingPlan plan) =>
    plan == BillingPlan.basic
    ? context.l10n.billingBasicPlan
    : plan.value
          .split('_')
          .map(
            (part) =>
                '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
          )
          .join(' ');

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
    return Column(
      key: const Key('billingPlanDescriptions'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WidePlanComparison(
          plans: plans,
          selected: selected,
          features: features,
        ),
      ],
    );
  }
}

List<_BillingFeature> _features(
  BuildContext context,
  List<BillingPlan> plans,
  List<BillingProduct> products,
) {
  final availableByPlan = <BillingPlan, Set<_BenefitKey>>{};
  final valuesByPlan = <BillingPlan, Map<_BenefitKey, String>>{};
  final inheritsBasic = <BillingPlan>{};
  final inheritsPremium = <BillingPlan>{};
  for (final plan in plans) {
    final product = products.where((item) => item.plan == plan).firstOrNull;
    final description = product?.description.trim() ?? '';
    final keys = _benefitKeys(description);
    final values = _benefitValues(description);
    final tutorLimit = product?.tutorDailyLimit;
    if (tutorLimit != null && tutorLimit >= 0) {
      keys.add(_BenefitKey.aiDaily);
      values[_BenefitKey.aiDaily] = '$tutorLimit';
    }
    if (plan == BillingPlan.basic && product == null) {
      keys.addAll(_basicBenefitKeys);
      values.addAll(_basicBenefitValues);
    }
    availableByPlan[plan] = keys;
    valuesByPlan[plan] = values;
    if (_containsBasicInheritance(description)) inheritsBasic.add(plan);
    if (_containsPremiumInheritance(description)) inheritsPremium.add(plan);
  }

  for (final plan in inheritsBasic) {
    availableByPlan[plan]?.addAll(_basicBenefitKeys);
    final values = valuesByPlan[plan];
    if (values != null) {
      for (final entry in _basicBenefitValues.entries) {
        values.putIfAbsent(entry.key, () => entry.value);
      }
    }
  }
  for (final plan in inheritsPremium) {
    availableByPlan[plan]?.addAll(
      availableByPlan[BillingPlan.premium] ?? const <_BenefitKey>{},
    );
    final values = valuesByPlan[plan];
    final premiumValues = valuesByPlan[BillingPlan.premium];
    if (values != null && premiumValues != null) {
      for (final entry in premiumValues.entries) {
        values.putIfAbsent(entry.key, () => entry.value);
      }
    }
  }

  return [
    for (final definition in _benefitDefinitions(context))
      _BillingFeature(
        key: definition.key,
        label: definition.label,
        includedIn: {
          for (final plan in plans)
            if (availableByPlan[plan]?.contains(definition.key) ?? false) plan,
        },
        valueByPlan: {
          for (final plan in plans)
            if (valuesByPlan[plan]?[definition.key] case final value?)
              plan: value,
        },
      ),
  ];
}

enum _BenefitKey {
  aiDaily,
  scenarios,
  speakingTurns,
  aiConversations,
  personalizedRoadmap,
  basicContent,
  courses,
  teacherCourse,
}

const _basicBenefitKeys = <_BenefitKey>{
  _BenefitKey.aiDaily,
  _BenefitKey.scenarios,
  _BenefitKey.speakingTurns,
  _BenefitKey.aiConversations,
  _BenefitKey.personalizedRoadmap,
  _BenefitKey.basicContent,
};

const _basicBenefitValues = <_BenefitKey, String>{
  _BenefitKey.aiDaily: '20',
  _BenefitKey.scenarios: '3',
  _BenefitKey.speakingTurns: '10',
  _BenefitKey.aiConversations: '5',
};

final class _BenefitDefinition {
  const _BenefitDefinition(this.key, this.label);
  final _BenefitKey key;
  final String label;
}

List<_BenefitDefinition> _benefitDefinitions(BuildContext context) => [
  _BenefitDefinition(_BenefitKey.aiDaily, context.l10n.billingBenefitAiDaily),
  _BenefitDefinition(
    _BenefitKey.scenarios,
    context.l10n.billingBenefitScenariosShort,
  ),
  _BenefitDefinition(
    _BenefitKey.speakingTurns,
    context.l10n.billingBenefitTurnsShort,
  ),
  _BenefitDefinition(
    _BenefitKey.aiConversations,
    context.l10n.billingBenefitConversations,
  ),
  _BenefitDefinition(
    _BenefitKey.personalizedRoadmap,
    context.l10n.billingBenefitRoadmap,
  ),
  _BenefitDefinition(
    _BenefitKey.basicContent,
    context.l10n.billingBenefitBasicContent,
  ),
  _BenefitDefinition(_BenefitKey.courses, context.l10n.billingBenefitCourses),
  _BenefitDefinition(
    _BenefitKey.teacherCourse,
    context.l10n.billingBenefitTeacherCourse,
  ),
];

Set<_BenefitKey> _benefitKeys(String description) {
  final text = description.toLowerCase();
  final keys = <_BenefitKey>{};
  final hasDaily =
      text.contains('mỗi ngày') ||
      text.contains('moi ngay') ||
      text.contains('per day') ||
      text.contains('/ day') ||
      text.contains('/day');

  if ((text.contains('lượt dùng ai') ||
          text.contains('lượt ai') ||
          text.contains('ai uses') ||
          text.contains('ai requests') ||
          text.contains('ai / ngày') ||
          text.contains('ai / day') ||
          text.contains('hỏi gia sư ai') ||
          text.contains('ai tutor')) &&
      (hasDaily ||
          text.contains('không giới hạn') ||
          text.contains('khong gioi han') ||
          text.contains('unlimited'))) {
    keys.add(_BenefitKey.aiDaily);
  }
  if ((text.contains('kịch bản') ||
          text.contains('kich ban') ||
          text.contains('custom scenario')) &&
      (text.contains('tự tạo') ||
          text.contains('tu tao') ||
          text.contains('custom scenario'))) {
    keys.add(_BenefitKey.scenarios);
  }
  if ((text.contains('lượt nói') || text.contains('luot noi')) &&
      (text.contains('mỗi phiên') ||
          text.contains('moi phien') ||
          text.contains('/ phiên') ||
          text.contains('/ phien') ||
          text.contains('per session') ||
          text.contains('session'))) {
    keys.add(_BenefitKey.speakingTurns);
  }
  if ((text.contains('luyện nói với ai') ||
          text.contains('luyen noi voi ai') ||
          text.contains('hội thoại ai') ||
          text.contains('hoi thoai ai') ||
          text.contains('ai speaking') ||
          text.contains('ai conversation')) &&
      (hasDaily ||
          text.contains('không giới hạn') ||
          text.contains('khong gioi han') ||
          text.contains('unlimited'))) {
    keys.add(_BenefitKey.aiConversations);
  }
  if ((text.contains('lộ trình') || text.contains('lo trinh')) &&
      (text.contains('cá nhân') ||
          text.contains('ca nhan') ||
          text.contains('personalized') ||
          text.contains('personalised'))) {
    keys.add(_BenefitKey.personalizedRoadmap);
  }
  if ((text.contains('nội dung') && text.contains('cơ bản')) ||
      (text.contains('noi dung') && text.contains('co ban')) ||
      text.contains('basic learning') ||
      text.contains('core learning')) {
    keys.add(_BenefitKey.basicContent);
  }

  final mentionsCourse =
      text.contains('khóa học') ||
      text.contains('khoá học') ||
      text.contains('khoa hoc') ||
      text.contains('course');
  final excludesCourse =
      text.contains('chưa bao gồm khóa học') ||
      text.contains('chua bao gom khoa hoc') ||
      text.contains('không tham gia được khóa học') ||
      text.contains('does not include courses');
  if (mentionsCourse &&
      !excludesCourse &&
      (text.contains('tham gia') ||
          text.contains('join') ||
          text.contains('access') ||
          text.contains('mọi khóa') ||
          text.contains('moi khoa'))) {
    keys.add(_BenefitKey.courses);
  }

  if ((text.contains('giáo viên') ||
          text.contains('giao vien') ||
          text.contains('teacher')) &&
      (text.contains('theo dõi') ||
          text.contains('theo doi') ||
          text.contains('giao bài') ||
          text.contains('giao bai') ||
          text.contains('nhận xét') ||
          text.contains('nhan xet') ||
          text.contains('đồng hành') ||
          text.contains('dong hanh') ||
          text.contains('tracking') ||
          text.contains('assignment') ||
          text.contains('feedback') ||
          text.contains('teacher-led') ||
          text.contains('teacher led') ||
          text.contains('chuyên sâu') ||
          text.contains('chuyen sau') ||
          text.contains('support'))) {
    keys.add(_BenefitKey.teacherCourse);
  }
  return keys;
}

Map<_BenefitKey, String> _benefitValues(String description) {
  final text = description.toLowerCase();
  final values = <_BenefitKey, String>{};
  final unlimited = RegExp(r'không\s+giới\s+hạn|khong\s+gioi\s+han|unlimited');

  if (_mentionsAiDaily(text)) {
    values[_BenefitKey.aiDaily] = unlimited.hasMatch(text) ? '∞' : '';
    values[_BenefitKey.aiDaily] =
        _numberBefore(
          text,
          RegExp(
            r'(\d+)\s*(?:lượt\s*(?:dùng\s*)?ai|ai\s*uses?|ai\s*requests?)',
          ),
        ) ??
        _numberBefore(
          text,
          RegExp(
            r'(?:hỏi\s+gia\s+sư\s+ai|ai\s+tutor).{0,30}?(\d+)\s*(?:câu|questions?)',
          ),
        ) ??
        values[_BenefitKey.aiDaily]!;
  }
  if (_mentionsScenarios(text)) {
    values[_BenefitKey.scenarios] =
        _numberBefore(
          text,
          RegExp(r'(\d+)\s*(?:kịch\s*bản|custom\s*scenarios?)'),
        ) ??
        (unlimited.hasMatch(text) ? '∞' : '');
  }
  if (_mentionsSpeakingTurns(text)) {
    values[_BenefitKey.speakingTurns] =
        _numberBefore(
          text,
          RegExp(r'(\d+)\s*(?:lượt\s*nói|speaking\s*turns?)'),
        ) ??
        (unlimited.hasMatch(text) ? '∞' : '');
  }
  if (_mentionsConversations(text)) {
    values[_BenefitKey.aiConversations] =
        _numberBefore(
          text,
          RegExp(
            r'(\d+)\s*(?:lượt|conversations?|sessions?)\s*(?:mỗi\s*ngày|per\s*day)?',
          ),
        ) ??
        (unlimited.hasMatch(text) ? '∞' : '');
  }
  return values..removeWhere((_, value) => value.isEmpty);
}

String? _numberBefore(String text, RegExp pattern) =>
    pattern.firstMatch(text)?.group(1);

bool _mentionsAiDaily(String text) =>
    text.contains('lượt dùng ai') ||
    text.contains('lượt ai') ||
    text.contains('ai uses') ||
    text.contains('ai requests') ||
    text.contains('hỏi gia sư ai') ||
    text.contains('ai tutor');

bool _mentionsScenarios(String text) =>
    text.contains('kịch bản') ||
    text.contains('kich ban') ||
    text.contains('custom scenario');

bool _mentionsSpeakingTurns(String text) =>
    text.contains('lượt nói') ||
    text.contains('luot noi') ||
    text.contains('speaking turn');

bool _mentionsConversations(String text) =>
    text.contains('luyện nói với ai') ||
    text.contains('luyen noi voi ai') ||
    text.contains('hội thoại ai') ||
    text.contains('hoi thoai ai') ||
    text.contains('ai speaking') ||
    text.contains('ai conversation');

bool _containsBasicInheritance(String description) {
  final text = description.toLowerCase();
  return text.contains('toàn bộ quyền lợi của gói basic') ||
      text.contains('toàn bộ quyền lợi gói basic') ||
      text.contains('toàn bộ quyền lợi basic') ||
      text.contains('all basic benefits') ||
      text.contains('everything in basic');
}

bool _containsPremiumInheritance(String description) {
  final text = description.toLowerCase();
  return text.contains('toàn bộ quyền lợi của gói premium') ||
      text.contains('toàn bộ quyền lợi gói premium') ||
      text.contains('toàn bộ quyền lợi premium') ||
      text.contains('all premium benefits') ||
      text.contains('everything in premium');
}

final class _BillingFeature {
  _BillingFeature({
    required this.key,
    required this.label,
    required this.includedIn,
    required this.valueByPlan,
  });
  final _BenefitKey key;
  final String label;
  final Set<BillingPlan> includedIn;
  final Map<BillingPlan, String> valueByPlan;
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
              header: true,
              cells: [
                for (final plan in plans)
                  _PlanHeader(plan: plan, selected: selected == plan),
              ],
            ),
            for (var index = 0; index < features.length; index++) ...[
              const Divider(height: 1),
              _ComparisonRow(
                featureKey: features[index].key,
                label: features[index].label,
                plans: plans,
                cells: [
                  for (final plan in plans)
                    _FeatureMark(
                      included: features[index].includedIn.contains(plan),
                      feature: features[index].label,
                      value: features[index].valueByPlan[plan],
                      plan: plan,
                      key: ValueKey(
                        'billingBenefit-${features[index].key.name}-${plan.name}',
                      ),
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

final class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.plans,
    required this.cells,
    this.featureKey,
    this.header = false,
  });
  final _BenefitKey? featureKey;
  final String label;
  final List<BillingPlan> plans;
  final List<Widget> cells;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      key: featureKey == null
          ? null
          : ValueKey('billingBenefit-${featureKey!.name}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style:
                  (header
                          ? theme.textTheme.labelMedium
                          : theme.textTheme.bodySmall)
                      ?.copyWith(
                        fontWeight: header ? FontWeight.w800 : FontWeight.w500,
                        color: header
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
            ),
          ),
          for (var index = 0; index < plans.length; index++)
            Expanded(
              flex: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.transparent,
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
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            billingPlanLabel(context, plan),
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: selected ? _planAccent(colors, plan) : colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

final class _FeatureMark extends StatelessWidget {
  const _FeatureMark({
    required this.included,
    required this.feature,
    this.value,
    required this.plan,
    super.key,
  });
  final bool included;
  final String feature;
  final String? value;
  final BillingPlan plan;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = included
        ? '${context.l10n.billingIncluded}: $feature${value == null ? '' : ' ($value)'}'
        : '${context.l10n.billingNotIncluded}: $feature';
    return Semantics(
      label: label,
      child: included
          ? value == null
                ? Icon(
                    Icons.check_rounded,
                    size: 22,
                    color: _planAccent(colors, plan),
                  )
                : Text(
                    value!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: _planAccent(colors, plan),
                      fontWeight: FontWeight.w800,
                    ),
                  )
          : const SizedBox(width: 22, height: 22),
    );
  }
}

Color _planAccent(ColorScheme colors, BillingPlan plan) => switch (plan) {
  BillingPlan.basic => colors.onSurfaceVariant,
  BillingPlan.premium => colors.primary,
  BillingPlan.proMax => colors.tertiary,
};
