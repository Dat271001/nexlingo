import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({required this.due, super.key});
  final int? due;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context), colors = theme.colorScheme;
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
                          onTap: () => context.push<void>(items[i].route),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.space4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  items[i].icon,
                                  color: items[i].color,
                                  size: 28,
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                Text(
                                  items[i].title,
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.space1),
                                Text(
                                  items[i].subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                const Spacer(),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 20,
                                    color: items[i].color,
                                  ),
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
