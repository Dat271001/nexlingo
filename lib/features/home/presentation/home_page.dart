import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'seasonal/home_season_cubit.dart';
import 'seasonal/home_season_presentation.dart';
import 'seasonal/seasonal_home_header.dart';

final class HomePage extends StatefulWidget {
  const HomePage({required this.repository, super.key});
  final VocabularyRepository repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

final class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late final _cubit = VocabularyHomeCubit(repository: widget.repository);
  Future<void>? _refreshing;
  Future<void>? _statsRead, _summaryRead;
  bool _personalizing = false;
  bool _skipPersonalizationReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  Future<void> _refresh({bool force = false}) => _refreshing ??= Future.wait([
    _loadSummary(force: force),
    _loadStats(force: force),
  ]).then<void>((_) {}).whenComplete(() => _refreshing = null);

  Future<void> _personalize() async {
    if (_personalizing) return;
    _personalizing = true;
    _skipPersonalizationReturn = true;
    try {
      await context.push<void>(AppRoutes.homePersonalization);
    } catch (_) {
      _skipPersonalizationReturn = false;
      rethrow;
    } finally {
      _personalizing = false;
    }
  }

  void _onReturn() {
    // Shell visibility can be restored after the pushed route future completes.
    if (_skipPersonalizationReturn) {
      _skipPersonalizationReturn = false;
      return;
    }
    if (!_personalizing) unawaited(_refresh());
  }

  Future<void> _loadStats({bool force = false}) => _statsRead ??= _cubit
      .loadStats(force: force)
      .whenComplete(() => _statsRead = null);

  Future<void> _loadSummary({bool force = false}) => _summaryRead ??= _cubit
      .loadSummary(force: force)
      .whenComplete(() => _summaryRead = null);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_personalizing &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true)) {
      unawaited(_refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return VocabularyRouteScope(
      onReturn: _onReturn,
      child: StatusBarRegion(
        backgroundColor: theme.scaffoldBackgroundColor,
        navigationBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        child: Scaffold(
          body: RefreshIndicator(
            edgeOffset: MediaQuery.paddingOf(context).top,
            onRefresh: () async {
              await Future.wait([
                _refresh(force: true),
                if (context.read<TodayPlanCubit?>() case final plan?)
                  plan.refresh(),
              ]);
            },
            child: SingleChildScrollView(
              key: const Key('homeScroll'),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SeasonalHeader(onPersonalize: _personalize),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppMetrics.homeContentMaxWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const TodayPlanHomeCard(),
                              const SizedBox(height: AppSpacing.space4),
                              _HomeStats(
                                cubit: _cubit,
                                retry: () => _loadStats(force: true),
                              ),
                              const SizedBox(height: AppSpacing.space5),
                              BlocSelector<
                                VocabularyHomeCubit,
                                VocabularyHomeState,
                                VocabularyHomeSection<VocabularySummary>
                              >(
                                bloc: _cubit,
                                selector: (state) => state.summary,
                                builder: (context, section) => _LearningContent(
                                  section: section,
                                  retry: () => _loadSummary(force: true),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _SeasonalHeader extends StatelessWidget {
  const _SeasonalHeader({required this.onPersonalize});
  final VoidCallback onPersonalize;

  @override
  Widget build(BuildContext context) {
    Widget header(String? artwork) => LayoutBuilder(
      builder: (context, constraints) => SeasonalHomeHeader(
        artwork: artwork,
        bottomOverlap: (constraints.maxWidth * .22).clamp(64, 96),
        onPersonalize: onPersonalize,
        onUpgrade: () => context.push(AppRoutes.premium),
        onNotifications: () => context.push(AppRoutes.notifications),
      ),
    );
    final cubit = context.read<HomeSeasonCubit?>();
    if (cubit == null) return header(HomeSeason.summer.artwork);
    return BlocBuilder<HomeSeasonCubit, HomeSeasonState>(
      bloc: cubit,
      buildWhen: (before, after) =>
          before.season != after.season || before.ready != after.ready,
      builder: (context, state) =>
          header(state.ready ? state.season.artwork : null),
    );
  }
}

final class _LearningContent extends StatelessWidget {
  const _LearningContent({required this.section, required this.retry});
  final VocabularyHomeSection<VocabularySummary> section;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final due = section.data?.dueTodayCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (section.failure != null) ...[
          _Retry(label: l.homeReviewError, onRetry: retry, id: 'summary'),
        ],
        AppSectionHeader(
          key: const Key('homeContinueSection'),
          title: l.homeVocabularySection,
          trailing: TextButton(
            key: const Key('homeRoadmapAction'),
            onPressed: () => context.go(AppRoutes.roadmap),
            child: Text(l.roadmapTab),
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        _ContinueCard(section: section),
        const SizedBox(height: AppSpacing.space6),
        AppSectionHeader(
          title: l.homeSuggestions,
          trailing: TextButton(
            onPressed: () => context.go(AppRoutes.practice),
            child: Text(l.practiceTitle),
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        _Suggestions(due: due),
      ],
    );
  }
}

final class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.section});
  final VocabularyHomeSection<VocabularySummary> section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    final mastered = section.data?.masteredCount;
    final total = section.data?.total;
    final valid =
        total != null &&
        total > 0 &&
        mastered != null &&
        mastered >= 0 &&
        mastered <= total;
    final progress = valid ? mastered / total : null;
    final loading = section.loading && section.data == null;
    final caption = loading
        ? const SkeletonLine(fraction: .7)
        : Text(
            valid
                ? l.vocabMasteryCount(mastered, total)
                : l.homeContinueSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          );
    final action = FilledButton.tonal(
      key: const Key('homeContinueAction'),
      onPressed: () => context.push(AppRoutes.learning),
      style: FilledButton.styleFrom(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.primary,
        minimumSize: const Size(0, AppMetrics.homeCompactButtonHeight),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        textStyle: theme.textTheme.labelMedium,
      ),
      child: Text(l.continueToNext),
    );
    return NexLingoCard(
      key: const Key('homeContinueCard'),
      level: NexLingoCardLevel.standard,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _ActivityIcon(
                  icon: Icons.menu_book_outlined,
                  color: colors.primary,
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.homeVocabularyProgress,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        l.homeVocabularySubtitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (progress != null || loading) ...[
                  const SizedBox(width: AppSpacing.space2),
                  if (loading)
                    SkeletonBox(
                      width: MediaQuery.textScalerOf(context).scale(32),
                      height: AppSpacing.space3,
                    )
                  else
                    Text(
                      NumberFormat.percentPattern(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(progress),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                ],
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: AppSpacing.space3),
              LinearProgressIndicator(
                key: const Key('homeMasteryProgress'),
                value: progress,
                minHeight: AppSpacing.space2,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                backgroundColor: colors.primaryContainer,
                semanticsLabel:
                    '${l.homeVocabularyProgress}, ${l.vocabMasteryCount(mastered!, total!)}',
              ),
            ] else if (loading) ...[
              const SizedBox(height: AppSpacing.space3),
              NexLingoSkeleton(
                label: l.homeStatsLoading,
                child: const SkeletonBox(
                  key: Key('homeMasteryLoading'),
                  height: AppSpacing.space2,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
            Row(
              children: [
                Expanded(flex: 3, child: caption),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  flex: 2,
                  child: Align(alignment: Alignment.centerRight, child: action),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _ActivityIcon extends StatelessWidget {
  const _ActivityIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: AppMetrics.homePlanIconSize,
      height: AppMetrics.homePlanIconSize,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: .1),
          Theme.of(context).colorScheme.surface,
        ),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Icon(icon, size: AppMetrics.iconSmall, color: color),
    ),
  );
}

final class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.due});
  final int? due;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final items = [
      (
        id: 'homeRecommendationAction',
        title: l.homeReviewWords,
        subtitle: due != null && due! > 0
            ? l.vocabDueCount(due!)
            : due == 0
            ? l.vocabReviewClear
            : l.homeVocabularySubtitle,
        icon: Icons.layers_outlined,
        color: context.appColors.success,
        route: due != null && due! > 0
            ? AppRoutes.vocabularyReview
            : AppRoutes.vocabularyWords,
      ),
      (
        id: 'homeQuick-pronunciation',
        title: l.homeQuickPronunciation,
        subtitle: l.homePronunciationSubtitle,
        icon: Icons.volume_up_outlined,
        color: colors.primary,
        route: AppRoutes.pronunciationList,
      ),
      (
        id: 'homeQuick-speaking',
        title: l.homeSpeakingAction,
        subtitle: l.homeSpeakingSubtitle,
        icon: Icons.forum_outlined,
        color: colors.primary,
        route: AppRoutes.speaking,
      ),
      (
        id: 'homeQuick-games',
        title: l.homeQuickGames,
        subtitle: l.homeGamesSubtitle,
        icon: Icons.sports_esports_outlined,
        color: context.appColors.warning,
        route: AppRoutes.vocabularyGames,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth * AppMetrics.homeSuggestionWidthFraction)
                .clamp(
                  AppMetrics.homeSuggestionMinWidth,
                  AppMetrics.homeSuggestionMaxWidth,
                )
                .toDouble();
        // Four fixed destinations only; natural equal heights also fit large text.
        return SingleChildScrollView(
          key: const Key('homeSuggestions'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.space3),
                  SizedBox(
                    width: width,
                    child: NexLingoCard(
                      level: NexLingoCardLevel.featured,
                      child: Semantics(
                        key: ValueKey(items[i].id),
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.xLarge),
                          onTap: () => context.push(items[i].route),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.space4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _ActivityIcon(
                                  icon: items[i].icon,
                                  color: items[i].color,
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                Text(
                                  items[i].title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.space1),
                                Text(
                                  items[i].subtitle,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                const Spacer(),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l.homeBegin,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(color: colors.primary),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: AppMetrics.iconSmall,
                                      color: colors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _HomeStats extends StatelessWidget {
  const _HomeStats({required this.cubit, required this.retry});
  final VocabularyHomeCubit cubit;
  final VoidCallback retry;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
    bloc: cubit,
    buildWhen: (before, after) =>
        before.stats != after.stats || before.summary != after.summary,
    builder: (context, state) {
      final section = state.stats;
      final l = context.l10n;
      final theme = Theme.of(context);
      final stats = section.data;
      final loading = section.loading && stats == null;
      final formatter = NumberFormat.compact(
        locale: Localizations.localeOf(context).toLanguageTag(),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (section.failure != null)
            _Retry(label: l.homeStatsError, onRetry: retry, id: 'stats'),
          LayoutBuilder(
            builder: (context, constraints) {
              final metrics = [
                if (loading || stats?.currentStreak != null)
                  (
                    icon: Icons.local_fire_department_outlined,
                    accent: context.appColors.warning,
                    label: l.homeStreak,
                    value: stats?.currentStreak == null
                        ? null
                        : formatter.format(stats!.currentStreak),
                  ),
                if (loading || stats?.totalXp != null)
                  (
                    icon: Icons.bolt_outlined,
                    accent: theme.colorScheme.primary,
                    label: l.homeVocabularyXp,
                    value: stats?.totalXp == null
                        ? null
                        : formatter.format(stats!.totalXp),
                  ),
                if (state.summary.loading ||
                    state.summary.data?.masteredCount != null)
                  (
                    icon: Icons.school_outlined,
                    accent: context.appColors.success,
                    label: l.homeMasteredWords,
                    value: state.summary.data?.masteredCount == null
                        ? null
                        : formatter.format(state.summary.data!.masteredCount),
                  ),
              ];
              if (metrics.isEmpty) return const SizedBox.shrink();
              final columnWidth =
                  (constraints.maxWidth -
                      AppSpacing.space3 * 2 -
                      AppSpacing.space2 * (metrics.length - 1)) /
                  metrics.length;
              final stacked =
                  metrics.length == 1 ||
                  columnWidth < MediaQuery.textScalerOf(context).scale(72);
              Widget metric(int index) => _Metric(
                icon: metrics[index].icon,
                accent: metrics[index].accent,
                label: metrics[index].label,
                value: metrics[index].value,
                inline: stacked,
              );
              final content = NexLingoCard(
                key: const Key('homeJourneyMetrics'),
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.xLarge),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space3),
                  child: stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < metrics.length; i++) ...[
                              if (i > 0)
                                Divider(
                                  height: AppSpacing.space4,
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              metric(i),
                            ],
                          ],
                        )
                      : IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < metrics.length; i++) ...[
                                if (i > 0)
                                  VerticalDivider(
                                    width: AppSpacing.space2,
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                Expanded(child: metric(i)),
                              ],
                            ],
                          ),
                        ),
                ),
              );
              return loading
                  ? NexLingoSkeleton(label: l.homeStatsLoading, child: content)
                  : content;
            },
          ),
          if (!section.loading &&
              section.failure == null &&
              stats?.currentStreak == null &&
              stats?.totalXp == null)
            Text(l.homeStatsEmpty, style: theme.textTheme.bodyMedium),
        ],
      );
    },
  );
}

final class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.inline,
  });
  final IconData icon;
  final Color accent;
  final String label;
  final String? value;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconWell = DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: .1),
          theme.colorScheme.surface,
        ),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: SizedBox.square(
        dimension: AppSpacing.space8,
        child: Icon(icon, size: AppMetrics.iconSmall, color: accent),
      ),
    );
    final caption = Stack(
      alignment: inline ? AlignmentDirectional.centerStart : Alignment.center,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                // Reserve the numeric baseline without displaying a fake value.
                text: value ?? '\u2007',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: '\n$label',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          textAlign: inline ? TextAlign.start : TextAlign.center,
        ),
        if (value == null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Align(
              alignment: inline
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              child: SkeletonBox(
                width: MediaQuery.textScalerOf(context).scale(12),
                height: MediaQuery.textScalerOf(context).scale(16),
              ),
            ),
          ),
      ],
    );
    return SizedBox(
      key: ValueKey('homeMetric-$label'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space1),
        child: inline
            ? Row(
                children: [
                  iconWell,
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(child: caption),
                ],
              )
            : Column(
                children: [
                  iconWell,
                  const SizedBox(height: AppSpacing.space2),
                  caption,
                ],
              ),
      ),
    );
  }
}

final class _Retry extends StatelessWidget {
  const _Retry({required this.label, required this.onRetry, required this.id});
  final String label, id;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => AppErrorFeedback(
    message: label,
    retryLabel: context.l10n.tryAgain,
    onRetry: onRetry,
  );
}
