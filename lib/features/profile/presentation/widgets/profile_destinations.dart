import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/learning_books_art.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class ProfileRoadmapCard extends StatelessWidget {
  const ProfileRoadmapCard({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final radius = BorderRadius.circular(AppRadius.x3Large);
    return Material(
      color: Color.alphaBlend(
        theme.colorScheme.primary.withValues(alpha: .07),
        theme.colorScheme.surface,
      ),
      borderRadius: radius,
      child: InkWell(
        key: const Key('profileRoadmap'),
        borderRadius: radius,
        onTap: () => context.go(AppRoutes.roadmap),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(14) > 20;
              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.profileRoadmapTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space1),
                  Text(l.profileRoadmapBody, style: theme.textTheme.bodyMedium),
                ],
              );
              final arrow = CircleAvatar(
                radius: 18,
                backgroundColor: theme.colorScheme.surface,
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurface,
                ),
              );
              return Row(
                children: [
                  if (!stacked) ...[
                    const LearningArt(LearningArtwork.roadmap, size: 80),
                    const SizedBox(width: AppSpacing.space3),
                  ],
                  Expanded(child: copy),
                  const SizedBox(width: AppSpacing.space2),
                  ExcludeSemantics(child: arrow),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class ProfileLeaderboardCard extends StatelessWidget {
  const ProfileLeaderboardCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = context.l10n;
    return ListTile(
      leading: Icon(Icons.emoji_events_outlined, color: colors.primary),
      title: Text(l.leaderboardTitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(AppRoutes.league),
    );
  }
}

/// Discovery only. The existing Premium page owns offers and entitlement checks.
final class ProfilePremiumCard extends StatelessWidget {
  const ProfilePremiumCard({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final colors = theme.colorScheme;
    final background = colors.primary;
    final foreground = colors.onPrimary;
    final radius = BorderRadius.circular(AppRadius.xLarge);
    return NexLingoCard(
      level: NexLingoCardLevel.featured,
      color: background,
      border: BorderSide.none,
      child: ClipRRect(
        borderRadius: radius,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showArt =
                constraints.maxWidth >= 340 &&
                MediaQuery.textScalerOf(context).scale(14) <= 20;
            return Stack(
              children: [
                if (showArt) ...[
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: Image.asset(
                        'assets/images/home_study_nook.png',
                        fit: BoxFit.cover,
                        cacheWidth:
                            (constraints.maxWidth *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        errorBuilder: (_, _, _) => const SizedBox.expand(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            background,
                            background,
                            background.withValues(alpha: .12),
                          ],
                          stops: const [0, .52, 1],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 8,
                    child: LearningBooksArt(size: 108),
                  ),
                  const Positioned(
                    right: 12,
                    bottom: 66,
                    child: LearningArt(LearningArtwork.pronunciation, size: 88),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.space5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/svg/ic_crown.svg',
                            width: 24,
                            height: 24,
                            excludeFromSemantics: true,
                            colorFilter: ColorFilter.mode(
                              foreground,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space2),
                          Expanded(
                            child: Text(
                              l.premiumTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Padding(
                        padding: EdgeInsets.only(right: showArt ? 72 : 0),
                        child: Text(
                          l.profilePremiumHeadline,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      Padding(
                        padding: EdgeInsets.only(right: showArt ? 100 : 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final label in [
                              l.profilePremiumSpeaking,
                              l.profilePremiumPronunciation,
                              l.profilePremiumPlans,
                            ])
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.space1,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: foreground,
                                      size: 18,
                                    ),
                                    const SizedBox(width: AppSpacing.space2),
                                    Expanded(
                                      child: Text(
                                        label,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(color: foreground),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      FilledButton(
                        key: const Key('profilePremium'),
                        style: FilledButton.styleFrom(
                          backgroundColor: foreground,
                          foregroundColor: background,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => context.push(AppRoutes.premium),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: Text(l.profilePremiumAction)),
                            const SizedBox(width: AppSpacing.space1),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                      ),
                    ],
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
