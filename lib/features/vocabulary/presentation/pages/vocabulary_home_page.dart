import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class VocabularyHomePage extends StatefulWidget {
  const VocabularyHomePage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyHomePage> createState() => _VocabularyHomePageState();
}

final class _VocabularyHomePageState extends State<VocabularyHomePage> {
  late final cubit = VocabularyHomeCubit(repository: widget.repository);
  Future<void>? _reading;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  // The overview needs only summary counts; catalogs load at their destinations.
  Future<void> _refresh({bool force = false}) => _reading ??= cubit
      .loadSummary(force: force)
      .whenComplete(() => _reading = null);

  Future<void> _open(String path) async {
    await context.push<void>(path);
    if (mounted) _onReturn();
  }

  void _onReturn() => unawaited(_refresh());

  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    onReturn: _onReturn,
    onResume: _onReturn,
    child: StatusBarRegion(
      backgroundColor: _background(context),
      child: Scaffold(
        backgroundColor: _background(context),
        body: SafeArea(
          top: false,
          child: VocabularyBody(
            child: BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
              bloc: cubit,
              buildWhen: (previous, current) =>
                  previous.summary != current.summary,
              builder: (context, state) {
                final l = context.l10n;
                final summary = state.summary.data;
                final due = summary?.dueTodayCount;
                return RefreshIndicator(
                  onRefresh: () => _refresh(force: true),
                  child: ListView(
                    key: const PageStorageKey('learnOverview'),
                    padding: ContentConstraints.pagePadding(
                      MediaQuery.sizeOf(context).width,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      if (state.summary.loading && summary == null)
                        const NexLingoSkeleton(rows: 1)
                      else if (state.summary.loading)
                        const LinearProgressIndicator(),
                      if (state.summary.failure != null)
                        VocabularyNotice(
                          key: const Key('learnSummaryError'),
                          message: l.vocabLoadError,
                          error: true,
                          onRetry: () => _refresh(force: true),
                        ),
                      _LearningProgress(
                        summary: summary,
                        onTap: () => _open(AppRoutes.vocabularyProgress),
                        onReview: () => _open(AppRoutes.vocabularyReview),
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      AppSectionHeader(title: l.learnModes),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('vocabBrowseWords'),
                        icon: Icons.auto_stories_rounded,
                        title: l.vocabDictionary,
                        subtitle: l.vocabDictionarySubtitle,
                        metric: summary?.total == null
                            ? null
                            : l.vocabWordCount(summary!.total!),
                        onTap: () => _open(AppRoutes.vocabularyWords),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('vocabReviewNow'),
                        icon: Icons.replay_rounded,
                        accent: Theme.of(context).colorScheme.primary,
                        title: l.vocabReviewTitle,
                        subtitle: l.learnReviewSubtitle,
                        metric: due == null
                            ? null
                            : due == 0
                            ? l.vocabReviewClear
                            : l.vocabDueCount(due),
                        onTap: () => _open(AppRoutes.vocabularyReview),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('learnGames'),
                        icon: Icons.sports_esports_rounded,
                        accent: Theme.of(context).colorScheme.primary,
                        title: l.vocabGames,
                        subtitle: l.homeGamesSubtitle,
                        onTap: () => _open(AppRoutes.vocabularyGames),
                      ),
                      const SizedBox(height: AppSpacing.space5),
                      AppSectionHeader(title: l.learnExplore),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningExplore(
                        onTopics: () => _open(AppRoutes.vocabularyTopics),
                        onFlashcards: () =>
                            _open(AppRoutes.vocabularyFlashcards),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

Color _background(BuildContext context) =>
    Theme.of(context).scaffoldBackgroundColor;

final class _LearningProgress extends StatelessWidget {
  const _LearningProgress({
    required this.summary,
    required this.onTap,
    required this.onReview,
  });
  final VocabularySummary? summary;
  final VoidCallback onTap;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final trackColor = colors.primary.withValues(alpha: .09);
    final total = summary?.total;
    final mastered = summary?.masteredCount;
    final valid =
        total != null &&
        total > 0 &&
        mastered != null &&
        mastered >= 0 &&
        mastered <= total;
    final ratio = valid ? mastered / total : null;
    final description = valid
        ? l.learnProgressCount(mastered, total)
        : total == 0
        ? l.learnProgressEmpty
        : l.learnProgressUnavailable;
    final ring = ExcludeSemantics(
      child: SizedBox.square(
        dimension: 76,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (ratio != null) ...[
              SizedBox.expand(
                child: CircularProgressIndicator(
                  key: const Key('learnProgressRing'),
                  value: ratio,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  color: colors.primary,
                  backgroundColor: trackColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$mastered/$total',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ] else
              Icon(
                Icons.school_outlined,
                size: AppMetrics.icon,
                color: colors.primary,
              ),
          ],
        ),
      ),
    );
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            description,
            key: valid ? const Key('learnProgressCount') : null,
            maxLines: 1,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        if (ratio != null) ...[
          const SizedBox(height: AppSpacing.space2),
          LinearProgressIndicator(
            value: ratio,
            key: const Key('learnProgressBar'),
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            semanticsLabel: description,
            color: colors.primary,
            backgroundColor: trackColor,
          ),
        ],
      ],
    );
    return _LearningSurface(
      key: const Key('learnProgressSummary'),
      framed: true,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space3,
              vertical: AppSpacing.space4,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l.learnProgressTitle,
                          maxLines: 1,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    _Chevron(color: colors.primary),
                  ],
                ),
                const SizedBox(height: AppSpacing.space3),
                Row(
                  children: [
                    ring,
                    const SizedBox(width: AppSpacing.space2),
                    Expanded(child: detail),
                  ],
                ),
              ],
            ),
          ),
          const Divider(
            key: Key('learnStatusDivider'),
            height: 1,
            indent: 0,
            endIndent: 0,
          ),
          LayoutBuilder(
            key: const Key('learnStatusCounts'),
            builder: (context, constraints) {
              final columns =
                  constraints.maxWidth >= 300 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 18
                  ? 4
                  : 2;
              final counts = [
                (l.vocabNew, summary?.newCount),
                (l.vocabLearning, summary?.learningCount),
                (l.vocabMastered, summary?.masteredCount),
                (l.vocabReviewToday, summary?.dueTodayCount),
              ];
              return Column(
                children: [
                  for (
                    var start = 0;
                    start < counts.length;
                    start += columns
                  ) ...[
                    if (start > 0) const Divider(height: 1),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = start; i < start + columns; i++) ...[
                            if (i > start)
                              const VerticalDivider(
                                width: 1,
                                indent: 0,
                                endIndent: 0,
                              ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space1,
                                  vertical: AppSpacing.space3,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        counts[i].$1,
                                        maxLines: 1,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.space1),
                                    Text(
                                      counts[i].$2 == null || counts[i].$2! < 0
                                          ? '\u2014'
                                          : '${counts[i].$2}',
                                      key: ValueKey('learnStatusCount-$i'),
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: i == 1 || i == 2
                                                ? colors.primary
                                                : colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          if (summary?.dueTodayCount != 0) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: FilledButton.icon(
                key: const Key('vocabPrimaryStudy'),
                onPressed: onReview,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                ),
                icon: const Icon(Icons.replay_rounded),
                label: Text(
                  summary?.dueTodayCount == null
                      ? l.vocabReviewNow
                      : l.vocabReviewDueCount(summary!.dueTodayCount!),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _LearningModeCard extends StatelessWidget {
  const _LearningModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent,
    this.metric,
    super.key,
  });
  final IconData icon;
  final String title, subtitle;
  final String? metric;
  final Color? accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    final iconBox = ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            color.withValues(alpha: .12),
            theme.colorScheme.surface,
          ),
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: SizedBox.square(
          dimension: 60,
          child: Icon(icon, size: 32, color: color),
        ),
      ),
    );
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (metric != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.bar_chart_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.space1),
              Expanded(
                child: Text(
                  metric!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
    return _LearningSurface(
      framed: true,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 260 ||
              MediaQuery.textScalerOf(context).scale(16) > 20.8) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [iconBox, const Spacer(), const _Chevron()]),
                const SizedBox(height: AppSpacing.space3),
                copy,
              ],
            );
          }
          return Row(
            children: [
              iconBox,
              const SizedBox(width: AppSpacing.space4),
              Expanded(child: copy),
              const SizedBox(width: AppSpacing.space2),
              const _Chevron(),
            ],
          );
        },
      ),
    );
  }
}

final class _LearningExplore extends StatelessWidget {
  const _LearningExplore({required this.onTopics, required this.onFlashcards});
  final VoidCallback onTopics, onFlashcards;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l = context.l10n;
      final theme = Theme.of(context);
      final scaler = MediaQuery.textScalerOf(context);
      final stacked = constraints.maxWidth < 320 || scaler.scale(16) > 20.8;
      final width = stacked
          ? constraints.maxWidth
          : (constraints.maxWidth - AppSpacing.space3) / 2;
      final textWidth = width - AppSpacing.space4 * 2;

      double textHeight(String text, TextStyle? style) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          textScaler: scaler,
          textDirection: Directionality.of(context),
          locale: Localizations.localeOf(context),
        )..layout(maxWidth: textWidth);
        final height = painter.height.ceilToDouble();
        painter.dispose();
        return height;
      }

      // Match the shared card's padding/icon/gaps and the taller localized copy.
      // Measuring this bounded pair avoids intrinsic passes or clipped fixed grids.
      final height =
          AppSpacing.space4 * 2 +
          AppMetrics.touchTarget +
          AppSpacing.space3 +
          AppSpacing.space1 +
          math.max(
            textHeight(l.vocabAllTopics, theme.textTheme.titleMedium) +
                textHeight(l.learnTopicsSubtitle, theme.textTheme.bodyMedium),
            textHeight(l.vocabFlashcards, theme.textTheme.titleMedium) +
                textHeight(
                  l.learnFlashcardsSubtitle,
                  theme.textTheme.bodyMedium,
                ),
          );
      return Wrap(
        spacing: AppSpacing.space3,
        runSpacing: AppSpacing.space3,
        children: [
          SizedBox(
            width: width,
            height: height,
            child: NexLingoFeatureCard(
              key: const Key('learnTopics'),
              icon: Icons.grid_view_rounded,
              title: l.vocabAllTopics,
              subtitle: l.learnTopicsSubtitle,
              onTap: onTopics,
            ),
          ),
          SizedBox(
            width: width,
            height: height,
            child: NexLingoFeatureCard(
              key: const Key('learnFlashcards'),
              icon: Icons.bookmark_outline_rounded,
              accent: Theme.of(context).colorScheme.primary,
              title: l.vocabFlashcards,
              subtitle: l.learnFlashcardsSubtitle,
              onTap: onFlashcards,
            ),
          ),
        ],
      );
    },
  );
}

final class _LearningSurface extends StatelessWidget {
  const _LearningSurface({
    required this.child,
    required this.onTap,
    this.framed = false,
    this.padding = const EdgeInsets.all(AppSpacing.space4),
    super.key,
  });
  final Widget child;
  final VoidCallback onTap;
  final bool framed;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.xLarge);
    final content = InkWell(
      borderRadius: radius,
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    );
    return Semantics(
      button: true,
      child: framed
          ? NexLingoCard(
              level: NexLingoCardLevel.featured,
              shadowColor: colors.shadow.withValues(
                alpha: AppMetrics.raisedCardShadowOpacity,
              ),
              child: content,
            )
          : Material(
              color: colors.surface,
              borderRadius: radius,
              child: content,
            ),
    );
  }
}

final class _Chevron extends StatelessWidget {
  const _Chevron({this.color});
  final Color? color;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      Icons.chevron_right_rounded,
      color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
