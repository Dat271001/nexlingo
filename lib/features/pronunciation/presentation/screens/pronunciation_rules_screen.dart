import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_rules_cubit.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationRulesScreen extends StatelessWidget {
  const PronunciationRulesScreen({this.repository, super.key});

  final PronunciationLearningRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PronunciationRulesCubit>(
      create: (_) => PronunciationRulesCubit(
        repository: repository ?? getIt<PronunciationLearningRepository>(),
      )..load(),
      child: const _PronunciationRulesView(),
    );
  }
}

final class _PronunciationRulesView extends StatelessWidget {
  const _PronunciationRulesView();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: Text(l10n.pronunciationRulesTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<PronunciationRulesCubit, PronunciationRulesState>(
          builder: (context, state) {
            if (state.status == PronunciationRulesStatus.initial ||
                state.status == PronunciationRulesStatus.loading) {
              return AppLoadingIndicator(
                key: const Key('pronunciationRulesLoading'),
                label: l10n.pronunciationRulesTitle,
              );
            }
            if (state.isError) {
              return KeyedSubtree(
                key: const Key('pronunciationRulesError'),
                child: AppErrorState(
                  title: l10n.pronunciationRulesErrorTitle,
                  message: state.error?.message ?? l10n.errorUnexpected,
                  onRetry: context.read<PronunciationRulesCubit>().retry,
                  retryLabel: l10n.tryAgain,
                  retryButtonKey: const Key('pronunciationRulesRetryButton'),
                ),
              );
            }
            return _ReadyPronunciationRules(state: state);
          },
        ),
      ),
    );
  }
}

final class _ReadyPronunciationRules extends StatelessWidget {
  const _ReadyPronunciationRules({required this.state});

  final PronunciationRulesState state;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: Padding(
              padding: ContentConstraints.pagePadding(info.width),
              child: CustomScrollView(
                key: const Key('pronunciationRulesScreen'),
                slivers: <Widget>[
                  const SliverToBoxAdapter(child: _PronunciationRulesHeader()),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.space5),
                  ),
                  SliverToBoxAdapter(
                    child: _PronunciationRuleFilters(state: state),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.space6),
                  ),
                  if (state.rules.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: KeyedSubtree(
                        key: const Key('pronunciationRulesEmpty'),
                        child: AppEmptyState(
                          icon: Icons.menu_book_outlined,
                          title: context.l10n.pronunciationRulesEmptyTitle,
                          message: context.l10n.pronunciationRulesEmptyMessage,
                        ),
                      ),
                    )
                  else
                    SliverList.separated(
                      itemBuilder: (context, index) {
                        final rule = state.rules[index];
                        return _PronunciationRuleCard(
                          key: Key('pronunciationRuleCard-${rule.id}'),
                          rule: rule,
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.space3),
                      itemCount: state.rules.length,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _PronunciationRulesHeader extends StatelessWidget {
  const _PronunciationRulesHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.pronunciationRulesTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          context.l10n.pronunciationRulesSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

final class _PronunciationRuleFilters extends StatelessWidget {
  const _PronunciationRuleFilters({required this.state});

  final PronunciationRulesState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PronunciationRulesCubit>();
    final options = <({String keySuffix, String label, String? backendValue})>[
      (
        keySuffix: 'all',
        label: context.l10n.ipaLibraryFilterAll,
        backendValue: null,
      ),
      (
        keySuffix: 'wordStress',
        label: context.l10n.pronunciationRuleCategoryWordStress,
        backendValue: 'WORD_STRESS',
      ),
      (
        keySuffix: 'linkingSounds',
        label: context.l10n.pronunciationRuleCategoryLinkingSounds,
        backendValue: 'LINKING_SOUNDS',
      ),
      (
        keySuffix: 'endingSounds',
        label: context.l10n.pronunciationRuleCategoryEndingSounds,
        backendValue: 'ENDING_SOUNDS',
      ),
      (
        keySuffix: 'consonantClusters',
        label: context.l10n.pronunciationRuleCategoryConsonantClusters,
        backendValue: 'CONSONANT_CLUSTERS',
      ),
      (
        keySuffix: 'intonation',
        label: context.l10n.pronunciationRuleCategoryIntonation,
        backendValue: 'INTONATION',
      ),
    ];

    return Wrap(
      spacing: AppSpacing.space2,
      runSpacing: AppSpacing.space2,
      children: <Widget>[
        for (final option in options)
          ChoiceChip(
            key: Key('pronunciationRulesFilter-${option.keySuffix}'),
            label: Text(option.label),
            selected:
                state.selectedCategory?.backendValue == option.backendValue,
            onSelected: (_) {
              cubit.selectCategory(
                option.backendValue == null
                    ? null
                    : PronunciationRuleCategoryValue.fromRaw(
                        option.backendValue,
                      ),
              );
            },
          ),
      ],
    );
  }
}

final class _PronunciationRuleCard extends StatelessWidget {
  const _PronunciationRuleCard({required this.rule, super.key});

  final PronunciationRule rule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final title = _localizedText(context, rule.title) ?? '#${rule.id}';
    final summary = _localizedText(context, rule.summary);

    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: InkWell(
        onTap: () => context.push(AppRoutes.pronunciationRuleDetail(rule.id)),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _RuleCategoryChip(label: _categoryLabel(context, rule.category)),
              const SizedBox(height: AppSpacing.space3),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.title,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (summary != null) ...<Widget>[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.body,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _RuleCategoryChip extends StatelessWidget {
  const _RuleCategoryChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.info.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colors.info,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

String _categoryLabel(
  BuildContext context,
  PronunciationRuleCategoryValue category,
) {
  return switch (category.backendValue) {
    'WORD_STRESS' => context.l10n.pronunciationRuleCategoryWordStress,
    'LINKING_SOUNDS' => context.l10n.pronunciationRuleCategoryLinkingSounds,
    'ENDING_SOUNDS' => context.l10n.pronunciationRuleCategoryEndingSounds,
    'CONSONANT_CLUSTERS' =>
      context.l10n.pronunciationRuleCategoryConsonantClusters,
    'INTONATION' => context.l10n.pronunciationRuleCategoryIntonation,
    _ => context.l10n.pronunciationRuleCategoryOther,
  };
}

String? _localizedText(BuildContext context, BackendLocalizedText? text) {
  final value = text?.resolve(Localizations.localeOf(context).languageCode);
  return _trimmedOrNull(value);
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
