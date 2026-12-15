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
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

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
        body: VocabularyBody(
          child: LayoutBuilder(
            builder: (context, constraints) =>
                BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                  bloc: cubit,
                  buildWhen: (previous, current) =>
                      previous.summary != current.summary,
                  builder: (context, state) {
                    final l = context.l10n;
                    final summary = state.summary.data;
                    final due = summary?.dueTodayCount;
                    return NexLingoRefreshIndicator(
                      onRefresh: () => _refresh(force: true),
                      child: ListView(
                        key: const PageStorageKey('learnOverview'),
                        padding: ContentConstraints.pagePadding(
                          constraints.maxWidth,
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
                            MotionReveal(
                              key: const ValueKey('vocabularyProgressReveal'),
                              child: _LearningProgress(
                                summary: summary,
                                onTap: () =>
                                    _open(AppRoutes.vocabularyProgress),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            MotionReveal(
                              key: const ValueKey('vocabularyReviewReveal'),
                              child: _VocabularyReview(
                                due: due,
                                onTap: () => _open(AppRoutes.vocabularyReview),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.space5),
                          _OverviewSectionTitle(l.learnModes),
                          const SizedBox(height: AppSpacing.space3),
                          MotionReveal(
                            key: const ValueKey('vocabularyDictionaryReveal'),
                            child: _LearningModeCard(
                              key: const Key('vocabBrowseWords'),
                              icon: Icons.auto_stories_rounded,
                              title: l.vocabDictionary,
                              subtitle: l.vocabDictionarySubtitle,
                              onTap: () => _open(AppRoutes.vocabularyWords),
                            ),
                          ),
                          const Divider(height: 1, indent: 72),
                          MotionReveal(
                            key: const ValueKey('vocabularyGamesReveal'),
                            child: _LearningModeCard(
                              key: const Key('learnGames'),
                              icon: Icons.sports_esports_rounded,
                              title: l.vocabGames,
                              subtitle: l.homeGamesSubtitle,
                              onTap: () => _open(AppRoutes.vocabularyGames),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space5),
                          _OverviewSectionTitle(l.learnExplore),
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
    return Material(
      key: const Key('learnProgressSummary'),
      color: theme.scaffoldBackgroundColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth < 260 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19;
                final ring = Semantics(
                  label: description,
                  child: ExcludeSemantics(
                    child: SizedBox.square(
                      key: const Key('learnProgressRingFrame'),
                      dimension: stacked
                          ? 148
                          : constraints.maxWidth < 340
                          ? 120
                          : 124,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: ratio == null
                                  ? DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.primary.withValues(
                                            alpha: .09,
                                          ),
                                          width: 9,
                                        ),
                                      ),
                                    )
                                  : MotionProgress(
                                      value: ratio,
                                      builder: (_, value) =>
                                          CircularProgressIndicator(
                                            key: const Key('learnProgressRing'),
                                            value: value,
                                            strokeWidth: 9,
                                            strokeCap: StrokeCap.round,
                                            backgroundColor: colors.primary
                                                .withValues(alpha: .10),
                                          ),
                                    ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      valid
                                          ? '$mastered/$total'
                                          : total == 0
                                          ? '0/0'
                                          : '\u2014',
                                      key: valid
                                          ? const Key('learnProgressCount')
                                          : null,
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      l.vocabMastered,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.space2),
                                  Icon(
                                    Icons.menu_book_rounded,
                                    color: colors.primary,
                                    size: 24,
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
                final copy = Column(
                  crossAxisAlignment: stacked
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.learnProgressTitle,
                      textAlign: stacked ? TextAlign.center : TextAlign.start,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      valid ? l.learnProgressJourney : description,
                      textAlign: stacked ? TextAlign.center : TextAlign.start,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (summary?.proficientCount case final count?) ...[
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        '${l.vocabProficient}: $count',
                        key: const Key('learnProficientCount'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ],
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.space3,
                  ),
                  child: stacked
                      ? Column(
                          children: [
                            ring,
                            const SizedBox(height: AppSpacing.space3),
                            copy,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: Center(child: ring)),
                            SizedBox(
                              key: const Key('learnProgressVerticalDivider'),
                              height: 72,
                              child: VerticalDivider(
                                width: 1,
                                color: colors.outlineVariant,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: AppSpacing.space4,
                                ),
                                child: copy,
                              ),
                            ),
                          ],
                        ),
                );
              },
            ),
            SizedBox(
              key: const Key('learnStatusDivider'),
              height: 20,
              child: CustomPaint(
                painter: _OverviewWave(colors.primary.withValues(alpha: .06)),
                child: const SizedBox.expand(),
              ),
            ),
            LayoutBuilder(
              key: const Key('learnStatusCounts'),
              builder: (context, constraints) {
                final columns =
                    constraints.maxWidth >= 260 &&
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
                            vertical: AppSpacing.space2,
                          ),
                          child: DecoratedBox(
                            key: ValueKey('learnStatusCell-$i'),
                            decoration: BoxDecoration(
                              border: BorderDirectional(
                                start: i % columns == 0
                                    ? BorderSide.none
                                    : BorderSide(color: colors.outlineVariant),
                              ),
                            ),
                            child: Column(
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    counts[i].$2 == null || counts[i].$2! < 0
                                        ? '\u2014'
                                        : '${counts[i].$2}',
                                    key: ValueKey('learnStatusCount-$i'),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: i == 3 && (counts[i].$2 ?? 0) > 0
                                          ? colors.primary
                                          : colors.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      counts[i].$1,
                                      key: ValueKey('learnStatusLabel-$i'),
                                      maxLines: 1,
                                      softWrap: false,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.x2Large);
    return ClipPath(
      key: const Key('vocabReviewShape'),
      clipper: const _ReviewWaveClipper(),
      child: Material(
        color: context.appColors.primarySubtle,
        child: InkWell(
          key: const Key('vocabReviewNow'),
          borderRadius: radius,
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: theme.brightness == Brightness.dark ? .08 : .7,
                    child: Image.asset(
                      'assets/images/progress_card_background.png',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 32, 18, 24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 300 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18;
                    final copy = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.event_available_outlined,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.space2),
                            Expanded(
                              child: Text(
                                l.vocabReviewToday,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l.learnReviewSubtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    );
                    final action = ready
                        ? FilledButton.icon(
                            key: const Key('vocabPrimaryStudy'),
                            onPressed: onTap,
                            style: FilledButton.styleFrom(
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              minimumSize: const Size(0, 44),
                            ),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                            ),
                            label: Text(
                              l.vocabReviewNow,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : TextButton(
                            onPressed: onTap,
                            child: Text(l.vocabReviewNow),
                          );
                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          copy,
                          const SizedBox(height: AppSpacing.space3),
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: action,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.space2),
                              const LearningArt(
                                LearningArtwork.vocabulary,
                                size: 64,
                              ),
                            ],
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              copy,
                              const SizedBox(height: AppSpacing.space3),
                              action,
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        const LearningArt(LearningArtwork.vocabulary, size: 96),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ReviewWaveClipper extends CustomClipper<Path> {
  const _ReviewWaveClipper();

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    // Keep the wave depth fixed while the content grows with accessibility text.
    return Path()
      ..moveTo(0, 42)
      ..cubicTo(0, 16, 18, 4, 42, 4)
      ..cubicTo(w * .32, 0, w * .43, 28, w * .65, 16)
      ..cubicTo(w * .79, 10, w * .85, 0, w - 34, 2)
      ..cubicTo(w - 12, 4, w, 20, w, 44)
      ..lineTo(w, h - 46)
      ..cubicTo(w, h - 16, w - 22, h, w - 50, h)
      ..cubicTo(w * .55, h - 6, w * .3, h - 8, 42, h - 6)
      ..cubicTo(16, h - 6, 0, h - 22, 0, h - 46)
      ..close();
  }

  @override
  bool shouldReclip(_ReviewWaveClipper oldClipper) => false;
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
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: context.appColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                  child: Icon(icon, size: 28, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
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
          icon: Icons.layers_rounded,
          title: l.vocabAllTopics,
          subtitle: l.learnTopicsSubtitle,
          onTap: onTopics,
        ),
        const Divider(height: 1, indent: 72),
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
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.space3),
          child: Row(
            children: [
              ClipOval(child: SkeletonBox(width: 132, height: 132)),
              SizedBox(width: AppSpacing.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(fraction: .9),
                    SizedBox(height: AppSpacing.space3),
                    SkeletonLine(fraction: 1),
                    SizedBox(height: AppSpacing.space2),
                    SkeletonLine(fraction: .7),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Row(
          children: [
            for (var i = 0; i < 4; i++)
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.space1),
                  child: SkeletonBox(height: 44),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.space5),
        ClipPath(
          clipper: const _ReviewWaveClipper(),
          child: ColoredBox(
            color: context.appColors.primarySubtle,
            child: const Padding(
              padding: EdgeInsets.fromLTRB(18, 32, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonLine(fraction: .7),
                            SizedBox(height: 16),
                            SkeletonBox(height: 28),
                            SizedBox(height: 16),
                            SkeletonBox(width: 120, height: 44),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.space3),
                      SkeletonBox(width: 64, height: 64),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

final class _OverviewSectionTitle extends StatelessWidget {
  const _OverviewSectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 4,
        height: 18,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      const SizedBox(width: AppSpacing.space2),
      Expanded(
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

final class _OverviewWave extends CustomPainter {
  const _OverviewWave(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(size.width * .42, size.height * 1.5, size.width, 0)
      ..lineTo(size.width, size.height * .45)
      ..quadraticBezierTo(
        size.width * .42,
        size.height * 1.5,
        0,
        size.height * .15,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _OverviewWave oldDelegate) =>
      color != oldDelegate.color;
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
