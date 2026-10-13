import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/today_plan_presentation.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/notifications/presentation/notification_widgets.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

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

  Future<void> _loadStats({bool force = false}) => _statsRead ??= _cubit
      .loadStats(force: force)
      .whenComplete(() => _statsRead = null);

  Future<void> _loadSummary({bool force = false}) => _summaryRead ??= _cubit
      .loadSummary(force: force)
      .whenComplete(() => _summaryRead = null);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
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
  Widget build(BuildContext context) => VocabularyRouteScope(
    onReturn: _refresh,
    child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space5,
                vertical: AppSpacing.space3,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppMetrics.homeContentMaxWidth,
                  ),
                  child: const _HomeHeader(),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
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
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space5,
                    AppSpacing.space4,
                    AppSpacing.space5,
                    AppSpacing.space4,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppMetrics.homeContentMaxWidth,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _TodayHeading(),
                            const SizedBox(height: AppSpacing.space5),
                            const TodayPlanHomeCard(),
                            const SizedBox(height: AppSpacing.space3),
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
                            const SizedBox(height: AppSpacing.space8),
                            _HomeStats(
                              cubit: _cubit,
                              retry: () => _loadStats(force: true),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SessionBloc, SessionState, AuthenticatedUser?>(
        selector: (state) => state is SessionAuthenticated ? state.user : null,
        builder: (context, user) {
          final theme = Theme.of(context);
          final l = context.l10n;
          final hour = DateTime.now().hour;
          final greeting = hour < 12
              ? l.homeGreetingMorning
              : hour < 18
              ? l.homeGreetingAfternoon
              : l.homeGreetingEvening;
          final fullName = user?.fullName.trim() ?? '';
          final name = fullName.isEmpty ? 'NexLingo' : fullName;
          final identity = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                key: const Key('homeGreetingText'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                name,
                key: const Key('homeUserName'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ],
          );
          final actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: l.homeUpgradePro,
                child: TextButton.icon(
                  key: const Key('homeUpgradeAction'),
                  style: TextButton.styleFrom(
                    backgroundColor: theme.colorScheme.primaryContainer
                        .withValues(alpha: .45),
                    foregroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                      vertical: AppSpacing.space1,
                    ),
                    minimumSize: const Size(48, 36),
                    tapTargetSize: MaterialTapTargetSize.padded,
                    visualDensity: VisualDensity.standard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  onPressed: () => context.push<void>(AppRoutes.premium),
                  icon: SvgPicture.asset(
                    'assets/svg/ic_crown.svg',
                    width: 16,
                    height: 16,
                    excludeFromSemantics: true,
                    colorFilter: ColorFilter.mode(
                      theme.colorScheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  label: Text(
                    l.homeUpgradePro,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space1),
              NotificationBell(
                onPressed: () => context.push<void>(AppRoutes.notifications),
              ),
            ],
          );
          return LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < 260 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              return SizedBox(
                key: const Key('homeHeader'),
                width: double.infinity,
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          identity,
                          const SizedBox(height: AppSpacing.space2),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: actions,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: identity),
                          const SizedBox(width: AppSpacing.space2),
                          actions,
                        ],
                      ),
              );
            },
          );
        },
      );
}

final class _TodayHeading extends StatelessWidget {
  const _TodayHeading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final cubit = context.read<TodayPlanCubit?>();
    if (cubit == null) {
      return Text(l.homeLearnEveryDay, style: theme.textTheme.headlineMedium);
    }
    return BlocBuilder<TodayPlanCubit, TodayPlanState>(
      bloc: cubit,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            excluding: state.plan == null,
            child: Text(
              state.plan == null ? ' ' : planDate(context, state.plan!.date),
              key: const Key('homePlanDate'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(l.homeLearnEveryDay, style: theme.textTheme.headlineMedium),
        ],
      ),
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
          title: l.vocabContinueLearning,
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
      level: NexLingoCardLevel.featured,
      shadowColor: colors.shadow.withValues(
        alpha: AppMetrics.raisedCardShadowOpacity,
      ),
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
  Widget build(BuildContext context) =>
      BlocSelector<
        VocabularyHomeCubit,
        VocabularyHomeState,
        VocabularyHomeSection<VocabularyStats>
      >(
        bloc: cubit,
        selector: (state) => state.stats,
        builder: (context, section) {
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
              AppSectionHeader(title: l.homeJourney),
              if (section.failure != null)
                _Retry(label: l.homeStatsError, onRetry: retry, id: 'stats'),
              LayoutBuilder(
                builder: (context, constraints) {
                  final metrics = <Widget>[
                    if (loading || stats?.currentStreak != null)
                      _Metric(
                        icon: Icons.local_fire_department_outlined,
                        label: l.homeStreak,
                        value: stats?.currentStreak == null
                            ? null
                            : formatter.format(stats!.currentStreak),
                      ),
                    if (loading || stats?.totalXp != null)
                      _Metric(
                        icon: Icons.bolt_outlined,
                        label: l.vocabXp,
                        value: stats?.totalXp == null
                            ? null
                            : formatter.format(stats!.totalXp),
                      ),
                  ];
                  if (metrics.isEmpty) return const SizedBox.shrink();
                  final stacked =
                      constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(14) > 19;
                  final content = SizedBox(
                    key: const Key('homeJourneyMetrics'),
                    width: constraints.maxWidth,
                    child: stacked || metrics.length == 1
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < metrics.length; i++) ...[
                                if (i > 0)
                                  const SizedBox(height: AppSpacing.space3),
                                metrics[i],
                              ],
                            ],
                          )
                        : IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: metrics[0]),
                                const SizedBox(width: AppSpacing.space3),
                                Expanded(child: metrics[1]),
                              ],
                            ),
                          ),
                  );
                  return loading
                      ? NexLingoSkeleton(
                          label: l.homeStatsLoading,
                          child: content,
                        )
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
  const _Metric({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NexLingoCard(
      key: ValueKey('homeMetric-$label'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.appColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space2),
                child: Icon(
                  icon,
                  size: AppMetrics.icon,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        // A figure space reserves the numeric baseline, not a fake score.
                        text: value ?? '\u2007',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' $label',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (value == null)
                  SkeletonBox(
                    width: MediaQuery.textScalerOf(context).scale(12),
                    height: MediaQuery.textScalerOf(context).scale(16),
                  ),
              ],
            ),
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
