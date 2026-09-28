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
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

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
      body: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            const Positioned.fill(child: _HomeBackground()),
            RefreshIndicator(
              onRefresh: () => _refresh(force: true),
              child: SingleChildScrollView(
                key: const Key('homeScroll'),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      key: const Key('homeHeroRegion'),
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight *
                                    AppMetrics.homeHeroViewportFraction)
                                .clamp(0, AppMetrics.homeHeroMaxHeight),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: _HomeWidth(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.space3,
                              bottom: AppSpacing.space6,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const _HomeHeader(),
                                    const SizedBox(height: AppSpacing.space4),
                                    BlocSelector<
                                      VocabularyHomeCubit,
                                      VocabularyHomeState,
                                      VocabularyHomeSection<VocabularySummary>
                                    >(
                                      bloc: _cubit,
                                      selector: (state) => state.summary,
                                      builder: (context, section) => _Hero(
                                        section: section,
                                        onContinue: () =>
                                            (section.data?.dueTodayCount ?? 0) >
                                                0
                                            ? context.push(
                                                AppRoutes.vocabularyReview,
                                              )
                                            : context.go(AppRoutes.learning),
                                      ),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(
                                    top: AppSpacing.space6,
                                  ),
                                  child: _QuickActions(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Material(
                      key: const Key('homeContentSheet'),
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.large),
                      ),
                      child: SafeArea(
                        top: false,
                        child: _HomeWidth(
                          child: Padding(
                            key: const Key('homeContentContainer'),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.space4,
                            ),
                            child:
                                BlocBuilder<
                                  VocabularyHomeCubit,
                                  VocabularyHomeState
                                >(
                                  bloc: _cubit,
                                  buildWhen: (a, b) => a.summary != b.summary,
                                  builder: (context, state) => _HomeContent(
                                    state: state,
                                    cubit: _cubit,
                                    retryStats: () => _loadStats(force: true),
                                    retrySummary: () =>
                                        _loadSummary(force: true),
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
          ],
        ),
      ),
    ),
  );
}

final class _HomeWidth extends StatelessWidget {
  const _HomeWidth({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppMetrics.homeContentMaxWidth,
        ),
        child: child,
      ),
    ),
  );
}

final class _HomeBackground extends StatelessWidget {
  const _HomeBackground();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    key: const Key('homeBackground'),
    child: Image.asset(
      'assets/images/home_background.png',
      key: const Key('homeBackgroundImage'),
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      cacheWidth: 1080,
      filterQuality: FilterQuality.medium,
      color: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surface.withValues(alpha: .65)
          : null,
      colorBlendMode: BlendMode.srcATop,
    ),
  );
}

final class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.state,
    required this.cubit,
    required this.retryStats,
    required this.retrySummary,
  });
  final VocabularyHomeState state;
  final VocabularyHomeCubit cubit;
  final VoidCallback retryStats, retrySummary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final summary = state.summary.data;
    final due = summary?.dueTodayCount;
    final hasDue = due != null && due > 0;
    void open(String route) => context.push(route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBand(
          title: l.homeRecommended,
          trailing: IconButton(
            key: const Key('homeUpgradeAction'),
            tooltip: l.premiumUpgradeAction,
            onPressed: () => open(AppRoutes.premium),
            icon: const Icon(Icons.workspace_premium_outlined),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.summary.loading && summary == null)
                _Loading(label: l.homeReviewLoading),
              if (state.summary.failure != null)
                _Retry(
                  label: l.homeReviewError,
                  onRetry: retrySummary,
                  id: 'summary',
                ),
              if (due == 0) ...[
                Text(
                  l.vocabReviewClear,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.space3),
              ],
              _Recommendation(
                due: hasDue ? due : null,
                onStart: () => open(
                  hasDue ? AppRoutes.vocabularyReview : AppRoutes.speaking,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        _HomeStats(cubit: cubit, retry: retryStats),
      ],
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
        (VocabularyHomeSection<VocabularyStats>, int?)
      >(
        bloc: cubit,
        selector: (state) => (state.stats, state.summary.data?.masteredCount),
        builder: (context, value) {
          final (section, mastered) = value;
          final stats = section.data;
          final l = context.l10n;
          final metrics = <_HomeMetric>[
            if (stats?.currentStreak case final int days)
              _HomeMetric(
                label: l.homeStreak,
                value: days,
                icon: Icons.local_fire_department_rounded,
                color: context.appColors.warning,
              ),
            if (stats?.totalXp case final int xp)
              _HomeMetric(
                label: l.vocabXp,
                value: xp,
                icon: Icons.bolt_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            if (mastered != null)
              _HomeMetric(
                label: l.vocabMastered,
                value: mastered,
                icon: Icons.school_rounded,
                color: Theme.of(context).colorScheme.secondary,
              ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (metrics.isNotEmpty) _Stats(metrics: metrics),
              if (section.loading && stats == null) ...[
                const SizedBox(height: AppSpacing.space3),
                _Loading(label: l.homeStatsLoading),
              ],
              if (section.failure != null) ...[
                const SizedBox(height: AppSpacing.space3),
                _Retry(label: l.homeStatsError, onRetry: retry, id: 'stats'),
              ],
              if (!section.loading &&
                  section.failure == null &&
                  metrics.isEmpty)
                Text(
                  l.homeStatsEmpty,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          );
        },
      );
}

final class _HomeMetric {
  const _HomeMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
}

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader();
  @override
  Widget build(BuildContext context) =>
      BlocSelector<SessionBloc, SessionState, AuthenticatedUser?>(
        selector: (state) => state is SessionAuthenticated ? state.user : null,
        builder: (context, user) {
          final l = context.l10n;
          final theme = Theme.of(context);
          final name = user?.fullName.trim();
          final greeting = Row(
            children: [
              CircleAvatar(
                key: const Key('homeAvatar'),
                radius: AppMetrics.touchTarget / 2,
                backgroundColor: theme.colorScheme.surface.withValues(
                  alpha: AppMetrics.homeHeaderSurfaceOpacity,
                ),
                child: user?.avatarUrl?.isNotEmpty == true
                    ? ClipOval(
                        child: Image.network(
                          user!.avatarUrl!,
                          width: AppMetrics.touchTarget,
                          height: AppMetrics.touchTarget,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.person_outline),
                        ),
                      )
                    : const Icon(Icons.person_outline),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.homeGreeting,
                      key: const Key('homeGreetingText'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      name == null || name.isEmpty ? 'NexLingo' : name,
                      key: const Key('homeUserName'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          final actions = _HeaderAction(
            id: 'homeNotificationsUnavailable',
            tooltip: l.homeNotificationsUnavailable,
            icon: Icons.notifications_none_rounded,
          );
          return LayoutBuilder(
            key: const Key('homeHeader'),
            builder: (context, constraints) {
              final stacked = MediaQuery.textScalerOf(context).scale(14) > 19;
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    greeting,
                    const SizedBox(height: AppSpacing.space2),
                    Align(alignment: Alignment.centerRight, child: actions),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: greeting),
                  const SizedBox(width: AppSpacing.space3),
                  actions,
                ],
              );
            },
          );
        },
      );
}

final class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.id,
    required this.tooltip,
    required this.icon,
  });
  final String id, tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) => IconButton(
    key: ValueKey(id),
    tooltip: tooltip,
    onPressed: null,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AppMetrics.touchTarget),
      backgroundColor: Theme.of(context).colorScheme.surface.withValues(
        alpha: AppMetrics.homeHeaderSurfaceOpacity,
      ),
      disabledBackgroundColor: Theme.of(context).colorScheme.surface.withValues(
        alpha: AppMetrics.homeHeaderSurfaceOpacity,
      ),
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      disabledForegroundColor: Theme.of(context).colorScheme.onSurface,
      shape: const CircleBorder(),
    ),
    icon: Icon(icon, size: AppMetrics.iconSmall),
  );
}

final class _Hero extends StatelessWidget {
  const _Hero({required this.onContinue, required this.section});
  final VoidCallback onContinue;
  final VocabularyHomeSection<VocabularySummary> section;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final summary = section.data;
    final mastered = summary?.masteredCount;
    final total = summary?.total;
    final validProgress =
        total != null &&
        total > 0 &&
        mastered != null &&
        mastered >= 0 &&
        mastered <= total;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth * AppMetrics.homeLearningCardWidthFraction)
                .clamp(0.0, AppMetrics.homeLearningCardMaxWidth);
        return Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: width,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: width / AppMetrics.homeLearningCardAspectRatio,
              ),
              child: DecoratedBox(
                key: const Key('homeHeroSurface'),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(
                    alpha: AppMetrics.homeHeroSurfaceOpacity,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: theme.colorScheme.surface),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NexLingo',
                                  key: const Key('homeBrand'),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space1),
                                Text(
                                  l.homeContinueTitle,
                                  key: const Key('homeHeroTitle'),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space2),
                          const SizedBox.square(
                            dimension: AppMetrics.touchTarget,
                            child: NexLingoMascot(
                              key: Key('homeHeroArt'),
                              state: NexLingoMascotState.greeting,
                              size: AppMetrics.touchTarget,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        l.homeContinueSubtitle,
                        key: const Key('homeHeroSubtitle'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      if (validProgress) ...[
                        const SizedBox(height: AppSpacing.space3),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space1,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text(
                              l.homeVocabularyProgress,
                              style: theme.textTheme.labelSmall,
                            ),
                            Text(
                              l.vocabMasteryCount(mastered, total),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        LinearProgressIndicator(
                          key: const Key('homeMasteryProgress'),
                          value: mastered / total,
                          minHeight: AppSpacing.space1,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          backgroundColor: theme.colorScheme.outlineVariant,
                          semanticsLabel:
                              '${l.homeVocabularyProgress}, ${l.vocabMasteryCount(mastered, total)}',
                        ),
                      ] else if (section.loading && summary == null) ...[
                        const SizedBox(height: AppSpacing.space4),
                        NexLingoSkeleton(label: l.homeStatsLoading, rows: 1),
                      ],
                      const SizedBox(height: AppSpacing.space3),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          key: const Key('homeContinueAction'),
                          label: Text(l.vocabContinueLearning),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: AppMetrics.iconSmall,
                          ),
                          iconAlignment: IconAlignment.end,
                          onPressed: onContinue,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, AppMetrics.touchTarget),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space4,
                              vertical: AppSpacing.space3,
                            ),
                            textStyle: theme.textTheme.labelMedium,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium,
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
      },
    );
  }
}

final class _LearnerArt extends StatelessWidget {
  const _LearnerArt({required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/images/home_learner.png',
      key: ValueKey(id),
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      cacheWidth: 432,
      filterQuality: FilterQuality.medium,
    ),
  );
}

final class _Stats extends StatelessWidget {
  const _Stats({required this.metrics});

  final List<_HomeMetric> metrics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final locale = Localizations.localeOf(context).toLanguageTag();
      final formatter = NumberFormat.compact(locale: locale);
      final hasLongValue = metrics.any(
        (metric) => formatter.format(metric.value).length > 6,
      );

      final stackVertically =
          textScale > 1.3 || hasLongValue || constraints.maxWidth < 300;
      final columns = stackVertically || metrics.length <= 1 ? 1 : 2;
      final gap = columns == 1 ? 0.0 : AppSpacing.space3;
      final width = columns == 1
          ? constraints.maxWidth
          : (constraints.maxWidth - gap * (columns - 1)) / columns;

      return Wrap(
        spacing: gap,
        runSpacing: AppSpacing.space3,
        children: [
          for (final metric in metrics)
            SizedBox(
              key: ValueKey('homeMetric-${metric.label}'),
              width:
                  columns == 2 && metrics.length.isOdd && metric == metrics.last
                  ? constraints.maxWidth
                  : width,
              child: _StatCard(
                metric: metric,
                formatter: formatter,
                horizontal:
                    columns == 1 ||
                    (metrics.length.isOdd && metric == metrics.last),
              ),
            ),
        ],
      );
    },
  );
}

final class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.metric,
    required this.formatter,
    required this.horizontal,
  });

  final _HomeMetric metric;
  final NumberFormat formatter;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = context.appColors.surfaceMuted;
    final border = scheme.outlineVariant;
    final formattedValue = formatter.format(metric.value);

    final valueBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: horizontal ? Alignment.centerLeft : Alignment.center,
          child: Text(
            formattedValue,
            maxLines: 1,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
              height: 1,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          metric.label,
          textAlign: horizontal ? TextAlign.start : TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );

    return Semantics(
      label: '${metric.label}: $formattedValue',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: border),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontal ? AppSpacing.space4 : AppSpacing.space3,
            vertical: AppSpacing.space4,
          ),
          child: horizontal
              ? Row(
                  children: [
                    _StatIcon(icon: metric.icon, color: metric.color),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(child: valueBlock),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _StatIcon(icon: metric.icon, color: metric.color),
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    valueBlock,
                  ],
                ),
        ),
      ),
    );
  }
}

final class _StatIcon extends StatelessWidget {
  const _StatIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: SizedBox.square(
        dimension: 38,
        child: Icon(icon, size: 21, color: color),
      ),
    ),
  );
}

final class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final items = [
      (
        l.vocabTitle,
        Icons.menu_book_outlined,
        AppRoutes.vocabularyWords,
        'vocabulary',
      ),
      (
        l.homeQuickPronunciation,
        Icons.mic_none_outlined,
        AppRoutes.pronunciationList,
        'pronunciation',
      ),
      (
        l.homeQuickSpeaking,
        Icons.forum_outlined,
        AppRoutes.speaking,
        'speaking',
      ),
      (
        l.homeQuickGames,
        Icons.sports_esports_outlined,
        AppRoutes.vocabularyGames,
        'games',
      ),
    ];
    return Material(
      key: const Key('homeShortcutsSurface'),
      color: theme.colorScheme.surface.withValues(
        alpha: AppMetrics.homeShortcutSurfaceOpacity,
      ),
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaler = MediaQuery.textScalerOf(context);
            var minWidth = AppMetrics.touchTarget;
            for (final item in items) {
              final painter = TextPainter(
                text: TextSpan(
                  text: item.$1,
                  style: theme.textTheme.labelSmall,
                ),
                textScaler: scaler,
                textDirection: Directionality.of(context),
              )..layout();
              final requiredWidth =
                  painter.minIntrinsicWidth + AppSpacing.space2;
              if (requiredWidth > minWidth) minWidth = requiredWidth;
              painter.dispose();
            }
            final columns =
                constraints.maxWidth >= minWidth * 4 + AppSpacing.space2 * 3
                ? 4
                : constraints.maxWidth >= minWidth * 2 + AppSpacing.space2
                ? 2
                : 1;
            final width =
                (constraints.maxWidth - AppSpacing.space2 * (columns - 1)) /
                columns;
            return Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space3,
              children: [
                for (var i = 0; i < items.length; i++)
                  SizedBox(
                    width: width,
                    child: _ActionTile(
                      id: 'homeQuick-${items[i].$4}',
                      title: items[i].$1,
                      icon: items[i].$2,
                      onTap: () => context.push(items[i].$3),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

final class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.id,
    required this.title,
    required this.icon,
    required this.onTap,
  });
  final String id, title;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    key: ValueKey(id),
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space1),
        child: Column(
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: AppMetrics.touchTarget / 2,
                backgroundColor: Theme.of(context).colorScheme.surface,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                child: Icon(icon, size: AppMetrics.iconSmall),
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _Recommendation extends StatelessWidget {
  const _Recommendation({required this.onStart, this.due});
  final int? due;
  final VoidCallback onStart;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          due == null ? l.homeSpeakingAction : l.vocabTitle,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          due == null ? l.homeConversationSuggestion : l.vocabDueCount(due!),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          due == null ? l.homeConversationHint : l.homeReviewHint,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.space4),
        FilledButton.icon(
          key: const Key('homeRecommendationAction'),
          onPressed: onStart,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(l.homeBegin),
          iconAlignment: IconAlignment.end,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
          ),
        ),
      ],
    );
    const illustration = AspectRatio(
      aspectRatio: 1,
      child: _LearnerArt(id: 'homeRecommendationArt'),
    );
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked = MediaQuery.textScalerOf(context).scale(14) > 19;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(width: 128, child: illustration),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  copy,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: constraints.maxWidth >= 600 ? 144 : 92,
                  child: illustration,
                ),
                const SizedBox(width: AppSpacing.space4),
                Expanded(child: copy),
              ],
            );
          },
        ),
      ),
    );
  }
}

final class _SectionBand extends StatelessWidget {
  const _SectionBand({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space1),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: title, trailing: trailing),
        const SizedBox(height: AppSpacing.space1),
        child,
      ],
    ),
  );
}

final class _Loading extends StatelessWidget {
  const _Loading({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
    child: NexLingoSkeleton(label: label, rows: 1),
  );
}

final class _Retry extends StatelessWidget {
  const _Retry({required this.label, required this.onRetry, required this.id});
  final String label, id;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => NexLingoNotice(
    message: label,
    tone: NexLingoNoticeTone.error,
    action: TextButton.icon(
      key: ValueKey('homeRetry-$id'),
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(context.l10n.tryAgain),
    ),
  );
}
