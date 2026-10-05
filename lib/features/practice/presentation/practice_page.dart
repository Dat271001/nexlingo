import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class PracticePage extends StatelessWidget {
  const PracticePage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final titleStyle = AppTypography.appBarTitle(
      theme.colorScheme.onSurface,
    ).copyWith(fontFamily: theme.textTheme.titleMedium?.fontFamily);
    final subtitleStyle = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final media = MediaQuery.of(context);
    final subtitlePainter =
        TextPainter(
          text: TextSpan(text: l.practiceSubtitle, style: subtitleStyle),
          textScaler: media.textScaler,
          textDirection: Directionality.of(context),
        )..layout(
          maxWidth:
              media.size.width - media.padding.horizontal - AppSpacing.space8,
        );
    final headerHeight =
        media.textScaler.scale(titleStyle.fontSize!) * titleStyle.height! +
        AppSpacing.space1 +
        subtitlePainter.height +
        AppSpacing.space4;
    subtitlePainter.dispose();
    return Scaffold(
      appBar: nexLingoTabAppBar(
        context,
        toolbarHeight: headerHeight,
        title: MediaQuery(
          data: media,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.practiceTitle, style: titleStyle),
              const SizedBox(height: AppSpacing.space1),
              Text(
                l.practiceSubtitle,
                style: subtitleStyle,
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ContentConstraints.readableMaxWidth,
          ),
          child: SafeArea(
            top: false,
            child: ListView(
              key: const PageStorageKey('practiceOverview'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space4,
                AppSpacing.space4,
                AppSpacing.space6,
              ),
              children: [
                _SkillGrid(
                  children: [
                    _SkillCard(
                      key: const Key('practiceVocabulary'),
                      icon: Icons.menu_book_outlined,
                      badge: 'SRS',
                      title: l.vocabTitle,
                      subtitle: l.practiceVocabularyCardDescription,
                      route: AppRoutes.learning,
                    ),
                    _SkillCard(
                      key: const Key('practicePronunciation'),
                      icon: Icons.graphic_eq_rounded,
                      badge: 'IPA',
                      title: l.pronunciationTitle,
                      subtitle: l.practicePronunciationCardDescription,
                      route: AppRoutes.pronunciationList,
                    ),
                    _SkillCard(
                      key: const Key('practiceSpeaking'),
                      icon: Icons.chat_bubble_outline_rounded,
                      badge: 'AI',
                      title: l.practiceSpeakingCardTitle,
                      subtitle: l.practiceSpeakingCardDescription,
                      route: AppRoutes.speaking,
                    ),
                    _SkillCard(
                      key: const Key('practiceGames'),
                      icon: Icons.sports_esports_outlined,
                      title: l.practiceGamesCardTitle,
                      subtitle: l.practiceGamesCardDescription,
                      route: AppRoutes.vocabularyGames,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space8),
                _SectionTitle(l.practiceOtherActivities),
                _Destination(
                  key: const Key('practiceWords'),
                  icon: Icons.translate_rounded,
                  title: l.practiceWordLookup,
                  route: AppRoutes.vocabularyWords,
                ),
                const SizedBox(height: AppSpacing.space3),
                _Destination(
                  key: const Key('practiceFlashcards'),
                  icon: Icons.style_outlined,
                  title: l.vocabFlashcards,
                  route: AppRoutes.vocabularyFlashcards,
                ),
                const SizedBox(height: AppSpacing.space3),
                _Destination(
                  key: const Key('practiceTopics'),
                  icon: Icons.layers_outlined,
                  title: l.vocabLearnByTopic,
                  route: AppRoutes.vocabularyTopics,
                ),
                const SizedBox(height: AppSpacing.space3),
                _Destination(
                  key: const Key('practiceReview'),
                  icon: Icons.replay_rounded,
                  title: l.vocabReviewTitle,
                  route: AppRoutes.vocabularyReview,
                ),
              ],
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
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.badge,
    super.key,
  });
  final IconData icon;
  final String title, subtitle, route;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      child: NexLingoCard(
        level: NexLingoCardLevel.interactive,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.large),
          onTap: () => context.push(route),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: AppMetrics.touchTarget,
                        height: AppMetrics.touchTarget,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        child: Icon(icon, color: colors.primary),
                      ),
                    ),
                    if (badge != null) ...[
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space2,
                          vertical: AppSpacing.space1,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          badge!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}

final class _Destination extends StatelessWidget {
  const _Destination({
    required this.title,
    required this.icon,
    required this.route,
    super.key,
  });
  final String title, route;
  final IconData icon;
  @override
  Widget build(BuildContext context) => NexLingoCard(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
      child: NexLingoNavigationRow(
        title: title,
        icon: icon,
        tonalIcon: true,
        onTap: () => context.push(route),
      ),
    ),
  );
}
