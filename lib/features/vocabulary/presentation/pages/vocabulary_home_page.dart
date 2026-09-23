import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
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
          bottom: false,
          child: VocabularyBody(
            child: BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
              bloc: cubit,
              buildWhen: (previous, current) =>
                  previous.summary != current.summary,
              builder: (context, state) {
                final l = context.l10n;
                final summary = state.summary.data;
                final due = summary?.dueTodayCount;
                final hasDue = due != null && due > 0;
                return RefreshIndicator(
                  onRefresh: () => _refresh(force: true),
                  child: ListView(
                    key: const PageStorageKey('learnOverview'),
                    padding: ContentConstraints.pagePadding(
                      MediaQuery.sizeOf(context).width,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const _LearningHeader(),
                      const SizedBox(height: AppSpacing.space4),
                      if (state.summary.loading)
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
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      Text(
                        l.learnModes,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('vocabBrowseWords'),
                        icon: Icons.auto_stories_rounded,
                        title: l.vocabTitle,
                        subtitle: l.homeVocabularySubtitle,
                        metric: summary?.total == null
                            ? null
                            : l.vocabWordCount(summary!.total!),
                        onTap: () => _open(AppRoutes.vocabularyWords),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('vocabReviewNow'),
                        icon: Icons.replay_rounded,
                        accent: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.teal500
                            : AppColors.teal700,
                        title: l.vocabReviewTitle,
                        subtitle: l.learnReviewSubtitle,
                        metric: due == null
                            ? null
                            : due == 0
                            ? l.vocabReviewClear
                            : l.vocabDueCount(due),
                        onTap: () => _open(
                          hasDue
                              ? AppRoutes.vocabularyReview
                              : AppRoutes.vocabularyWords,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('learnGames'),
                        icon: Icons.sports_esports_rounded,
                        accent: AppColors.accentDark,
                        title: l.vocabGames,
                        subtitle: l.homeGamesSubtitle,
                        onTap: () => _open(AppRoutes.vocabularyGames),
                      ),
                      const SizedBox(height: AppSpacing.space5),
                      Text(
                        l.learnExplore,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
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

Color _background(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    colors.primary.withValues(alpha: .035),
    colors.surface,
  );
}

final class _LearningHeader extends StatelessWidget {
  const _LearningHeader();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.learningTab,
          key: const Key('learnTitle'),
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          l.learnSubtitle,
          key: const Key('learnSubtitle'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          key: const Key('learnHeader'),
          children: [
            Expanded(child: copy),
            const SizedBox(width: AppSpacing.space3),
            NexLingoMascot(
              key: const Key('learnMascot'),
              state: NexLingoMascotState.greeting,
              size: constraints.maxWidth < 320 ? 72 : 88,
            ),
          ],
        );
      },
    );
  }
}

final class _LearningProgress extends StatelessWidget {
  const _LearningProgress({required this.summary, required this.onTap});
  final VocabularySummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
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
        dimension: 64,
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
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$mastered/$total',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
            ] else
              Icon(
                Icons.school_outlined,
                size: 28,
                color: theme.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          description,
          key: valid ? const Key('learnProgressCount') : null,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (ratio != null) ...[
          const SizedBox(height: AppSpacing.space2),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            borderRadius: BorderRadius.circular(AppRadius.small),
            semanticsLabel: description,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ],
      ],
    );
    return _LearningSurface(
      key: const Key('learnProgressSummary'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.learnProgressTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const _Chevron(),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          Row(
            children: [
              ring,
              const SizedBox(width: AppSpacing.space3),
              Expanded(child: detail),
            ],
          ),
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
          44 +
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
              accent: const Color(0xFF6C4AD6),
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
  const _LearningSurface({required this.child, required this.onTap, super.key});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.xLarge);
    return Semantics(
      button: true,
      child: Material(
        color: colors.surface,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: child,
          ),
        ),
      ),
    );
  }
}

final class _Chevron extends StatelessWidget {
  const _Chevron();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      Icons.chevron_right_rounded,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
