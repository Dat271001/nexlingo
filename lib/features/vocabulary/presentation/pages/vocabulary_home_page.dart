import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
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
                        const _VocabularyOverviewSkeleton(),
                      if (state.summary.failure != null)
                        VocabularyNotice(
                          key: const Key('learnSummaryError'),
                          message: l.vocabLoadError,
                          error: true,
                          onRetry: () => _refresh(force: true),
                        ),
                      if (!state.summary.loading || summary != null) ...[
                        _LearningProgress(
                          summary: summary,
                          onTap: () => _open(AppRoutes.vocabularyProgress),
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        _VocabularyReview(
                          due: due,
                          onTap: () => _open(AppRoutes.vocabularyReview),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space5),
                      AppSectionHeader(title: l.learnModes),
                      const SizedBox(height: AppSpacing.space3),
                      _LearningModeCard(
                        key: const Key('vocabBrowseWords'),
                        icon: Icons.auto_stories_rounded,
                        title: l.vocabDictionary,
                        subtitle: l.vocabDictionarySubtitle,
                        onTap: () => _open(AppRoutes.vocabularyWords),
                      ),
                      const Divider(height: 1),
                      _LearningModeCard(
                        key: const Key('learnGames'),
                        icon: Icons.sports_esports_rounded,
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
  const _LearningProgress({required this.summary, required this.onTap});
  final VocabularySummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = summary?.total, mastered = summary?.masteredCount;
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
    final counts = [
      (l.vocabNew, summary?.newCount),
      (l.vocabLearning, summary?.learningCount),
      (l.vocabMastered, summary?.masteredCount),
      (l.vocabDue, summary?.dueTodayCount),
    ];
    return NexLingoCard(
      key: const Key('learnProgressSummary'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.learnProgressTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      const _Chevron(),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    description,
                    key: valid ? const Key('learnProgressCount') : null,
                    style: valid
                        ? theme.textTheme.titleLarge?.copyWith(
                            color: colors.primary,
                          )
                        : theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                  ),
                  if (ratio != null) ...[
                    const SizedBox(height: AppSpacing.space3),
                    LinearProgressIndicator(
                      key: const Key('learnProgressBar'),
                      value: ratio,
                      minHeight: AppSpacing.space2,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      semanticsLabel: description,
                      backgroundColor: colors.primary.withValues(alpha: .09),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(key: Key('learnStatusDivider'), height: 1),
            LayoutBuilder(
              key: const Key('learnStatusCounts'),
              builder: (context, constraints) {
                final columns =
                    constraints.maxWidth >= 340 &&
                        MediaQuery.textScalerOf(context).scale(14) <= 18
                    ? 4
                    : 2;
                return Wrap(
                  children: [
                    for (var i = 0; i < counts.length; i++)
                      SizedBox(
                        width: constraints.maxWidth / columns,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space1,
                            vertical: AppSpacing.space3,
                          ),
                          child: Column(
                            children: [
                              Text(
                                counts[i].$2 == null || counts[i].$2! < 0
                                    ? '\u2014'
                                    : '${counts[i].$2}',
                                key: ValueKey('learnStatusCount-$i'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: i == 3 && (counts[i].$2 ?? 0) > 0
                                      ? colors.primary
                                      : colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space1),
                              Text(
                                counts[i].$1,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

final class _VocabularyReview extends StatelessWidget {
  const _VocabularyReview({required this.due, required this.onTap});
  final int? due;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final ready = due != null && due! > 0;
    final title = ready
        ? l.vocabDueCount(due!)
        : due == 0
        ? l.vocabReviewClear
        : l.vocabReviewTitle;
    return NexLingoCard(
      color: ready ? context.appColors.primarySubtle : null,
      border: ready
          ? BorderSide(
              color: context.appColors.selectedBorder.withValues(alpha: .5),
            )
          : null,
      child: InkWell(
        key: const Key('vocabReviewNow'),
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.vocabReviewToday,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: ready ? theme.colorScheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  const LearningArt(LearningArtwork.flashcards, size: 48),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              LayoutBuilder(
                builder: (context, constraints) {
                  final copy = Text(
                    l.learnReviewSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                  final action = ready
                      ? FilledButton(
                          key: const Key('vocabPrimaryStudy'),
                          onPressed: onTap,
                          child: Text(l.vocabReviewNow),
                        )
                      : TextButton(
                          onPressed: onTap,
                          child: Text(l.vocabReviewNow),
                        );
                  if (constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        copy,
                        const SizedBox(height: AppSpacing.space2),
                        action,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: copy),
                      const SizedBox(width: AppSpacing.space3),
                      action,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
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
    super.key,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  icon,
                  size: AppMetrics.icon,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              const _Chevron(),
            ],
          ),
        ),
      ),
    );
  }
}

final class _LearningExplore extends StatelessWidget {
  const _LearningExplore({required this.onTopics, required this.onFlashcards});
  final VoidCallback onTopics, onFlashcards;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        _LearningModeCard(
          key: const Key('learnTopics'),
          icon: Icons.category_outlined,
          title: l.vocabAllTopics,
          subtitle: l.learnTopicsSubtitle,
          onTap: onTopics,
        ),
        const Divider(height: 1),
        _LearningModeCard(
          key: const Key('learnFlashcards'),
          icon: Icons.style_outlined,
          title: l.vocabFlashcards,
          subtitle: l.learnFlashcardsSubtitle,
          onTap: onFlashcards,
        ),
      ],
    );
  }
}

final class _VocabularyOverviewSkeleton extends StatelessWidget {
  const _VocabularyOverviewSkeleton();

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    key: const Key('vocabularyOverviewSkeleton'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NexLingoCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonLine(fraction: .5),
                const SizedBox(height: AppSpacing.space4),
                const SkeletonBox(height: 28),
                const SizedBox(height: AppSpacing.space3),
                const SkeletonBox(height: 8),
                const SizedBox(height: AppSpacing.space4),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.space1),
                          child: SkeletonBox(height: 40),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        const NexLingoCard(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonLine(fraction: .4),
                SizedBox(height: AppSpacing.space3),
                SkeletonLine(fraction: .7),
                SizedBox(height: AppSpacing.space3),
                SkeletonBox(height: 48),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

final class _Chevron extends StatelessWidget {
  const _Chevron();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      Icons.chevron_right_rounded,
      size: AppMetrics.iconSmall,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
