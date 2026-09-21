import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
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
      body: Stack(
        children: [
          const Positioned.fill(child: _HomeBackground()),
          SafeArea(
            bottom: false,
            child: BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
              bloc: _cubit,
              buildWhen: (previous, current) =>
                  previous.summary != current.summary,
              builder: (context, state) => RefreshIndicator(
                onRefresh: () => _refresh(force: true),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final padding = constraints.maxWidth < 600
                        ? AppSpacing.space4
                        : AppSpacing.space6;
                    return SingleChildScrollView(
                      key: const Key('homeScroll'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(padding, 16, padding, 32),
                      child: Center(
                        child: ConstrainedBox(
                          key: const Key('homeContentContainer'),
                          constraints: const BoxConstraints(maxWidth: 1000),
                          child: _HomeContent(
                            state: state,
                            cubit: _cubit,
                            retryStats: () => _loadStats(force: true),
                            retrySummary: () => _loadSummary(force: true),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

final class _HomeBackground extends StatelessWidget {
  const _HomeBackground();
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home_background.png',
            key: const Key('homeBackground'),
            fit: BoxFit.cover,
            cacheWidth: 1080,
            filterQuality: FilterQuality.low,
          ),
          ColoredBox(
            color: dark
                ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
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
    void open(String route) => context.go(route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _HomeHeader(),
        const SizedBox(height: AppSpacing.space6),
        _Hero(
          onContinue: () => hasDue
              ? open(AppRoutes.vocabularyReview)
              : context.go(AppRoutes.learning),
        ),
        const SizedBox(height: AppSpacing.space4),
        _HomeStats(cubit: cubit, retry: retryStats),
        const SizedBox(height: AppSpacing.space4),
        _SectionBand(
          title: l.homeQuickActions,
          child: _QuickActions(open: open),
        ),
        const SizedBox(height: AppSpacing.space4),
        _SectionBand(
          title: l.homeRecommended,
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
                color: AppColors.accentDark,
              ),
            if (stats?.totalXp case final int xp)
              _HomeMetric(
                label: l.vocabXp,
                value: xp,
                icon: Icons.bolt_rounded,
                color: AppColors.primary,
              ),
            if (mastered != null)
              _HomeMetric(
                label: l.vocabMastered,
                value: mastered,
                icon: Icons.school_rounded,
                color: AppColors.teal700,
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
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) {
      final l = context.l10n;
      final user = state is SessionAuthenticated ? state.user : null;
      final name = user?.fullName.trim() ?? '';
      final display = name.isNotEmpty ? name : user?.email.trim() ?? '';
      final theme = Theme.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Nex',
                            style: TextStyle(color: theme.colorScheme.primary),
                          ),
                          const TextSpan(text: 'Lingo'),
                        ],
                      ),
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              IconButton(
                key: const Key('homeNotificationsUnavailable'),
                tooltip: l.homeNotificationsUnavailable,
                onPressed: null,
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.surface,
                ),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              IconButton(
                key: const Key('homeProfileAction'),
                tooltip: l.profileTitle,
                onPressed: () => context.go(AppRoutes.profile),
                icon: ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: display.isEmpty
                        ? const Icon(Icons.person_outline_rounded)
                        : Text(
                            display.characters.first.toUpperCase(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          Text(l.homeDailyEncouragement, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.space1),
          Text(
            display.isEmpty
                ? l.homeGenericGreeting
                : l.homeGreetingWithName(display),
            key: const Key('homeGreetingText'),
            style: theme.textTheme.bodySmall,
          ),
        ],
      );
    },
  );
}

final class _Hero extends StatelessWidget {
  const _Hero({required this.onContinue});
  final VoidCallback onContinue;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = MediaQuery.textScalerOf(context).scale(14) > 19;
        final wide = constraints.maxWidth >= 600;
        final button = FilledButton.icon(
          key: const Key('homeContinueAction'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primaryDark,
            minimumSize: const Size(0, 48),
            shape: const StadiumBorder(),
          ),
          onPressed: onContinue,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(l.vocabContinueLearning),
          iconAlignment: IconAlignment.end,
        );
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.homeContinueTitle,
              key: const Key('homeHeroTitle'),
              style: text.headlineMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              l.homeContinueSubtitle,
              key: const Key('homeHeroSubtitle'),
              style: text.bodyMedium?.copyWith(color: Colors.white),
            ),
            if (wide) ...[const SizedBox(height: AppSpacing.space5), button],
          ],
        );
        return DecoratedBox(
          key: const Key('homeHeroSurface'),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.x2Large),
          ),
          child: Stack(
            children: [
              if (!stacked)
                Positioned(
                  right: 0,
                  top: 8,
                  bottom: wide ? 0 : 76,
                  width: constraints.maxWidth * .45,
                  child: const NexLingoMascot(
                    key: Key('homeHeroArt'),
                    state: NexLingoMascotState.greeting,
                    size: 240,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (stacked)
                      const SizedBox(
                        height: 168,
                        child: NexLingoMascot(
                          key: Key('homeHeroArt'),
                          state: NexLingoMascotState.greeting,
                          size: 168,
                        ),
                      ),
                    if (stacked) const SizedBox(height: AppSpacing.space3),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: stacked
                            ? double.infinity
                            : constraints.maxWidth * .55 - 36,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: wide ? 220 : 172,
                          ),
                          child: copy,
                        ),
                      ),
                    ),
                    if (!wide) ...[
                      const SizedBox(height: AppSpacing.space4),
                      button,
                    ],
                  ],
                ),
              ),
            ],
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
      final columns = stackVertically ? 1 : metrics.length;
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
              width: width,
              child: _StatCard(
                metric: metric,
                formatter: formatter,
                horizontal: stackVertically,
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
    final dark = theme.brightness == Brightness.dark;
    final background = Color.alphaBlend(
      metric.color.withValues(alpha: dark ? 0.14 : 0.075),
      scheme.surface,
    );
    final border = metric.color.withValues(alpha: dark ? 0.28 : 0.14);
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
              fontWeight: FontWeight.w800,
              height: 1,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          metric.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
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
  const _QuickActions({required this.open});
  final ValueChanged<String> open;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (
        l.vocabTitle,
        l.homeVocabularySubtitle,
        Icons.auto_stories_rounded,
        AppColors.primary,
        AppRoutes.vocabularyWords,
        'vocabulary',
      ),
      (
        l.pronunciationTitle,
        l.homePronunciationSubtitle,
        Icons.mic_rounded,
        const Color(0xFF6C4AD6),
        AppRoutes.pronunciationList,
        'pronunciation',
      ),
      (
        l.homeSpeakingAction,
        l.homeSpeakingSubtitle,
        Icons.forum_rounded,
        AppColors.success,
        AppRoutes.speaking,
        'speaking',
      ),
      (
        l.vocabGames,
        l.homeGamesSubtitle,
        Icons.sports_esports_rounded,
        AppColors.accent,
        AppRoutes.vocabularyGames,
        'games',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        var minWidth = 136.0;
        for (final item in items) {
          final painter = TextPainter(
            text: TextSpan(
              text: item.$1,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            textScaler: scaler,
            textDirection: Directionality.of(context),
          )..layout();
          final requiredWidth =
              painter.minIntrinsicWidth + AppSpacing.space4 * 2;
          if (requiredWidth > minWidth) minWidth = requiredWidth;
          painter.dispose();
        }
        final columns = constraints.maxWidth >= minWidth * 4 + 36
            ? 4
            : constraints.maxWidth >= minWidth * 2 + 12
            ? 2
            : 1;
        final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.space3,
          runSpacing: AppSpacing.space3,
          children: [
            for (var i = 0; i < items.length; i++)
              SizedBox(
                width: width,
                child: _ActionTile(
                  id: 'homeQuick-${items[i].$6}',
                  title: items[i].$1,
                  subtitle: items[i].$2,
                  icon: items[i].$3,
                  color: items[i].$4,
                  onTap: () => open(items[i].$5),
                ),
              ),
          ],
        );
      },
    );
  }
}

final class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String id, title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => NexLingoFeatureCard(
    key: ValueKey(id),
    icon: icon,
    title: title,
    subtitle: subtitle,
    accent: color,
    onTap: onTap,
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
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
    const illustration = AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.large)),
        child: ColoredBox(
          color: AppColors.informationBackground,
          child: Padding(
            padding: EdgeInsets.only(top: 8),
            child: _LearnerArt(id: 'homeRecommendationArt'),
          ),
        ),
      ),
    );
    return LayoutBuilder(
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
    );
  }
}

final class _SectionBand extends StatelessWidget {
  const _SectionBand({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.space3),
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
    child: Row(
      children: [
        const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
      ],
    ),
  );
}

final class _Retry extends StatelessWidget {
  const _Retry({required this.label, required this.onRetry, required this.id});
  final String label, id;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.space2,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      TextButton.icon(
        key: ValueKey('homeRetry-$id'),
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(context.l10n.tryAgain),
      ),
    ],
  );
}
