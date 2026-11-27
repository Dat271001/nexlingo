import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class PracticePage extends StatelessWidget {
  const PracticePage({this.tutorRepository, super.key});
  final TutorRepository? tutorRepository;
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
              bottom: false,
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
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.space4,
                        AppSpacing.space4,
                        AppSpacing.space4,
                        AppSpacing.space6 +
                            MediaQuery.paddingOf(context).bottom,
                      ),
                      children: [
                        _SectionTitle(
                          l.practiceCommunicationSection,
                          Icons.forum_rounded,
                        ),
                        const _SpeakingFeature(key: Key('practiceSpeaking')),
                        const SizedBox(height: AppSpacing.space3),
                        StreamBuilder<bool>(
                          stream: tutorRepository?.availabilityChanges,
                          builder: (context, _) => _Destination(
                            key: const Key('practiceTutor'),
                            icon: tutorRepository?.unavailable == true
                                ? Icons.cloud_off_outlined
                                : Icons.auto_awesome_outlined,
                            title: '${l.tutorTitle} · ${l.tutorSubtitle}',
                            subtitle: tutorRepository?.unavailable == true
                                ? l.tutorError9512
                                : l.tutorEntry,
                            route: TutorLocations.root,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space5),
                        _SectionTitle(
                          l.practiceSkillsSection,
                          Icons.bar_chart_rounded,
                        ),
                        _SkillGrid(
                          children: [
                            _SkillCard(
                              key: const Key('practiceVocabulary'),
                              artwork:
                                  'assets/images/practice_vocabulary_wide.png',
                              background: const Color(0xFFE6F5FF),
                              title: l.vocabTitle,
                              subtitle: l.practiceVocabularyCardDescription,
                              route: AppRoutes.learning,
                            ),
                            _SkillCard(
                              key: const Key('practicePronunciation'),
                              artwork:
                                  'assets/images/practice_pronunciation_wide.png',
                              background: const Color(0xFFFFF3E9),
                              title: l.pronunciationTitle,
                              subtitle: l.practicePronunciationCardDescription,
                              route: AppRoutes.pronunciationList,
                            ),
                            _SkillCard(
                              key: const Key('practice-reading'),
                              artwork:
                                  'assets/images/practice_reading_wide.png',
                              background: const Color(0xFFEDF8F2),
                              title: l.rlgReading,
                              subtitle: l.practiceReadingDescription,
                              route: ExerciseLocations.catalog(
                                ExerciseSkill.reading,
                              ),
                            ),
                            _SkillCard(
                              key: const Key('practice-listening'),
                              artwork:
                                  'assets/images/practice_listening_wide.png',
                              background: const Color(0xFFF0F3FF),
                              title: l.rlgListening,
                              subtitle: l.practiceListeningDescription,
                              route: ExerciseLocations.catalog(
                                ExerciseSkill.listening,
                              ),
                            ),
                            _SkillCard(
                              key: const Key('practice-grammar'),
                              artwork:
                                  'assets/images/practice_grammar_wide.png',
                              background: const Color(0xFFFFF8EB),
                              title: l.rlgGrammar,
                              subtitle: l.practiceGrammarDescription,
                              route: ExerciseLocations.catalog(
                                ExerciseSkill.grammar,
                              ),
                              wide: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space5),
                        _SectionTitle(
                          l.practiceOtherActivities,
                          Icons.work_rounded,
                        ),
                        _Destination(
                          key: const Key('practiceClassrooms'),
                          icon: Icons.school_outlined,
                          title: l.classroomTitle,
                          subtitle: l.classroomSubtitle,
                          route: ClassroomLocations.classes,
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
                          route: AppRoutes.vocabularyFlashcards,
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
              AppMetrics.practiceSkillMinWidth * scale * 2 + AppSpacing.space3
          ? 2
          : 1;
      return Column(
        children: [
          for (var i = 0; i < children.length; i += columns) ...[
            if (i != 0) const SizedBox(height: AppSpacing.space3),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: children[i]),
                  if (columns == 2 && i + 1 < children.length) ...[
                    const SizedBox(width: AppSpacing.space3),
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
    this.wide = false,
    super.key,
  });
  final String artwork;
  final Color background;
  final String title, subtitle, route;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final base = dark ? theme.colorScheme.surfaceContainer : background;
    final radius = BorderRadius.circular(AppRadius.large);
    return NexLingoCard(
      color: base,
      border: BorderSide.none,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                widthFactor: wide ? .65 : 1,
                alignment: Alignment.centerRight,
                child: Image.asset(
                  artwork,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  cacheWidth: 600,
                  excludeFromSemantics: true,
                  color: dark ? base.withValues(alpha: .65) : null,
                  colorBlendMode: dark ? BlendMode.srcATop : null,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [base, base.withValues(alpha: 0)],
                    stops: const [.45, .8],
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => context.push(route),
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: wide ? 88 : 128),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.space1),
                        FractionallySizedBox(
                          widthFactor: .68,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: wide ? AppSpacing.space2 : AppSpacing.space3,
                        ),
                        ExcludeSemantics(
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: AppMetrics.iconSmall,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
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
    super.key,
  });
  final String title, route;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => NexLingoCard(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        horizontalTitleGap: AppSpacing.space3,
        leading: ExcludeSemantics(
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          size: AppMetrics.iconSmall,
        ),
        onTap: () => context.push(route),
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
          return _IllustratedCard(
            artwork: 'assets/images/practice_speaking.png',
            background: const Color(0xFFE8F4FF),
            onTap: open,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 144),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: SizedBox(
                    width: (constraints.maxWidth - AppSpacing.space4 * 2) * .62,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.practiceSpeakingCardTitle,
                          key: const Key('practiceSpeakingTitle'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l.practiceSpeakingCardDescription,
                          key: const Key('practiceSpeakingDescription'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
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
  });

  final String artwork;
  final Color background;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.large);
    final base = dark ? theme.colorScheme.surfaceContainer : background;
    return NexLingoCard(
      level: NexLingoCardLevel.featured,
      color: base,
      border: BorderSide.none,
      borderRadius: radius,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                widthFactor: .38,
                alignment: Alignment.centerRight,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AspectRatio(
                    key: const Key('practiceSpeakingArtwork'),
                    aspectRatio: .9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          artwork,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                          cacheWidth: 900,
                          excludeFromSemantics: true,
                          color: dark ? base.withValues(alpha: .35) : null,
                          colorBlendMode: dark ? BlendMode.srcATop : null,
                          errorBuilder: (_, _, _) => const SizedBox.expand(),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [base, base.withValues(alpha: 0)],
                              stops: const [0, .18],
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                base,
                                base.withValues(alpha: 0),
                                base.withValues(alpha: 0),
                                base,
                              ],
                              stops: const [0, .08, .92, 1],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
