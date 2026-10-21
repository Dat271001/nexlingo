import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class PracticePage extends StatelessWidget {
  const PracticePage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return StatusBarRegion(
      backgroundColor: theme.colorScheme.surface,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.readableMaxWidth,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l.practiceTitle,
                            key: const Key('practicePinnedTitle'),
                            style: theme.textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l.practiceSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      key: const PageStorageKey('practiceOverview'),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.space4,
                        AppSpacing.space4,
                        AppSpacing.space4,
                        AppSpacing.space6,
                      ),
                      children: [
                        _SectionTitle(
                          l.practiceCommunicationSection,
                          Icons.forum_rounded,
                        ),
                        const _SpeakingFeature(key: Key('practiceSpeaking')),
                        const SizedBox(height: AppSpacing.space5),
                        _SectionTitle(
                          l.practiceSkillsSection,
                          Icons.bar_chart_rounded,
                        ),
                        _SkillGrid(
                          children: [
                            _SkillCard(
                              key: const Key('practiceVocabulary'),
                              artwork: 'assets/images/practice_vocabulary.png',
                              background: const Color(0xFFE6F5FF),
                              title: l.vocabTitle,
                              subtitle: l.practiceVocabularyCardDescription,
                              route: AppRoutes.learning,
                            ),
                            _SkillCard(
                              key: const Key('practicePronunciation'),
                              artwork:
                                  'assets/images/practice_pronunciation.png',
                              background: const Color(0xFFFFF3E9),
                              title: l.pronunciationTitle,
                              subtitle: l.practicePronunciationCardDescription,
                              route: AppRoutes.pronunciationList,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space5),
                        _SectionTitle(
                          l.practiceOtherActivities,
                          Icons.work_rounded,
                        ),
                        _Destination(
                          key: const Key('practiceAssignments'),
                          icon: Icons.assignment_outlined,
                          title: l.roundAssignments,
                          subtitle: l.practiceAssignmentsSubtitle,
                          route: '/learning/assignments',
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        _Destination(
                          key: const Key('practiceWords'),
                          icon: Icons.search_rounded,
                          title: l.practiceWordLookup,
                          subtitle: l.practiceDictionarySubtitle,
                          route: AppRoutes.vocabularyWords,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        _Destination(
                          key: const Key('practiceFlashcards'),
                          icon: Icons.style_outlined,
                          title: l.vocabFlashcards,
                          subtitle: l.practiceFlashcardsSubtitle,
                          accent: theme.colorScheme.secondary,
                          route: AppRoutes.vocabularyFlashcards,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        _Destination(
                          key: const Key('practiceTopics'),
                          icon: Icons.layers_outlined,
                          title: l.vocabLearnByTopic,
                          route: AppRoutes.vocabularyTopics,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        _Destination(
                          key: const Key('practiceReview'),
                          icon: Icons.replay_rounded,
                          title: l.vocabReviewTitle,
                          route: AppRoutes.vocabularyReview,
                        ),
                      ],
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

final class _SkillGrid extends StatelessWidget {
  const _SkillGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fontSize = Theme.of(context).textTheme.titleMedium!.fontSize!;
      final scale = MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
      final columns =
          constraints.maxWidth >=
              AppMetrics.practiceSkillMinWidth * scale * 2 + AppSpacing.space4
          ? 2
          : 1;
      return Column(
        children: [
          for (var i = 0; i < children.length; i += columns) ...[
            if (i != 0) const SizedBox(height: AppSpacing.space4),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: children[i]),
                  if (columns == 2 && i + 1 < children.length) ...[
                    const SizedBox(width: AppSpacing.space4),
                    Expanded(child: children[i + 1]),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

final class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.artwork,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.route,
    super.key,
  });
  final String artwork;
  final Color background;
  final String title, subtitle, route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      child: _IllustratedCard(
        artwork: artwork,
        background: background,
        onTap: () => context.push(route),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AspectRatio(aspectRatio: 1 / .55, child: SizedBox()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space1,
                  AppSpacing.space4,
                  AppSpacing.space3,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: AppSpacing.space2),
                    ExcludeSemantics(
                      child: SizedBox.square(
                        dimension: AppMetrics.touchTarget,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: CircleAvatar(
                            radius: AppSpacing.space4,
                            backgroundColor: theme.colorScheme.surface,
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: AppMetrics.iconSmall,
                              color: theme.colorScheme.primary,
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
    );
  }
}

final class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.icon);
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space2),
    child: Semantics(
      header: true,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: AppMetrics.iconSmall,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    ),
  );
}

final class _Destination extends StatelessWidget {
  const _Destination({
    required this.title,
    required this.icon,
    required this.route,
    this.subtitle,
    this.accent,
    super.key,
  });
  final String title, route;
  final String? subtitle;
  final IconData icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) => NexLingoCard(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
      child: Theme(
        data: Theme.of(context).copyWith(
          textTheme: Theme.of(context).textTheme.copyWith(
            bodySmall: Theme.of(context).textTheme.bodyMedium,
          ),
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primaryContainer: (accent ?? Theme.of(context).colorScheme.primary)
                .withValues(alpha: .10),
            onPrimaryContainer: accent ?? Theme.of(context).colorScheme.primary,
          ),
        ),
        child: NexLingoNavigationRow(
          title: title,
          subtitle: subtitle,
          icon: icon,
          tonalIcon: true,
          compact: true,
          onTap: () => context.push(route),
        ),
      ),
    ),
  );
}

final class _SpeakingFeature extends StatelessWidget {
  const _SpeakingFeature({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    void open() => context.push(AppRoutes.speaking);
    return Semantics(
      button: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = MediaQuery.textScalerOf(context).scale(14) > 18;
          return _IllustratedCard(
            artwork: 'assets/images/practice_speaking.png',
            background: const Color(0xFFE8F4FF),
            aspectRatio: 2,
            featured: true,
            onTap: open,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxWidth / 2),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (stacked) SizedBox(height: constraints.maxWidth / 2),
                    SizedBox(
                      width: stacked
                          ? null
                          : (constraints.maxWidth - AppSpacing.space5 * 2) *
                                .52,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.practiceSpeakingCardTitle,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            l.practiceSpeakingCardDescription,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    FilledButton.icon(
                      key: const Key('practiceSpeakingCta'),
                      onPressed: open,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space4,
                        ),
                        shape: const StadiumBorder(),
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        size: AppMetrics.iconSmall,
                      ),
                      label: Text(l.practiceStartSpeaking),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Assets reserve space for live copy; decoration never affects hit testing.
final class _IllustratedCard extends StatelessWidget {
  const _IllustratedCard({
    required this.artwork,
    required this.background,
    required this.onTap,
    required this.child,
    this.aspectRatio = 1 / .55,
    this.featured = false,
  });

  final String artwork;
  final Color background;
  final VoidCallback onTap;
  final Widget child;
  final double aspectRatio;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.large);
    final base = dark ? theme.colorScheme.surfaceContainer : background;
    return NexLingoCard(
      level: featured ? NexLingoCardLevel.featured : NexLingoCardLevel.standard,
      color: base,
      border: BorderSide.none,
      borderRadius: radius,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      artwork,
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                      cacheWidth: featured ? 1200 : 700,
                      excludeFromSemantics: true,
                      color: dark ? base.withValues(alpha: .35) : null,
                      colorBlendMode: dark ? BlendMode.srcATop : null,
                      errorBuilder: (_, _, _) => const SizedBox.expand(),
                    ),
                    if (featured)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [base, base.withValues(alpha: 0)],
                            stops: const [.38, .65],
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: featured
                            ? AppSpacing.space6
                            : AppSpacing.space3,
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [base.withValues(alpha: 0), base],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap, borderRadius: radius, child: child),
            ),
          ],
        ),
      ),
    );
  }
}
