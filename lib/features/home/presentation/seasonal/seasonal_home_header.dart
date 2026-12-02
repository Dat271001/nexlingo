import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/notifications/presentation/notification_widgets.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

import 'seasonal_artwork.dart';

/// Shared Home/preview composition; this widget never reads learning data.
final class SeasonalHomeHeader extends StatelessWidget {
  const SeasonalHomeHeader({
    required this.artwork,
    required this.onPersonalize,
    required this.onUpgrade,
    required this.onNotifications,
    this.onChat,
    this.onLeaderboard,
    this.bottomOverlap = 0,
    this.transitionColor,
    this.ambientEnabled = true,
    this.fadeEdges = true,
    super.key,
  });
  final String? artwork;
  final double bottomOverlap;
  final Color? transitionColor;
  final bool ambientEnabled;
  final bool fadeEdges;
  final VoidCallback onPersonalize, onUpgrade, onNotifications;
  final VoidCallback? onChat, onLeaderboard;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    final theme = Theme.of(context);
    final fadeColor = transitionColor ?? theme.scaffoldBackgroundColor;
    final scrim = Stack(
      children: [
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 180,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xE6F5F9FF),
                  Color(0x99F5F9FF),
                  Color(0x00F5F9FF),
                ],
                stops: [0, .55, 1],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 48 + bottomOverlap,
          child: DecoratedBox(
            key: const Key('homeScenicTransition'),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fadeColor.withValues(alpha: 0),
                  fadeColor.withValues(alpha: .08),
                  fadeColor.withValues(alpha: .42),
                  fadeColor,
                ],
                stops: const [0, .35, .72, 1],
              ),
            ),
          ),
        ),
      ],
    );
    return StatusBarRegion(
      style: StatusBarStyle.dark,
      navigationBarIconBrightness: theme.brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          clipBehavior: Clip.none,
          children: [
            // Only decoration extends: the following card keeps its natural
            // layout height and paints above this background, without a gap.
            Positioned.fill(
              bottom: -bottomOverlap,
              child: IgnorePointer(
                child: ColoredBox(
                  key: const Key('homeScenicHeader'),
                  color: AppColors.blue20,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, imageConstraints) {
                            final logicalWidth =
                                imageConstraints.maxWidth >
                                    imageConstraints.maxHeight * 1.5
                                ? imageConstraints.maxWidth
                                : imageConstraints.maxHeight * 1.5;
                            return artwork == null
                                ? scrim
                                : SeasonalArtwork(
                                    overlay: fadeEdges ? scrim : null,
                                    artwork: artwork!,
                                    ambientEnabled: ambientEnabled,
                                    // Exclude the naturally sized identity and
                                    // palette, including large-text layouts.
                                    ambientRegion: Rect.fromLTRB(
                                      0,
                                      imageConstraints.maxHeight -
                                          bottomOverlap -
                                          AppSpacing.space3 -
                                          AppMetrics.touchTarget -
                                          (constraints.maxWidth * .18).clamp(
                                            64,
                                            104,
                                          ) +
                                          AppSpacing.space2,
                                      imageConstraints.maxWidth,
                                      imageConstraints.maxHeight -
                                          bottomOverlap -
                                          AppSpacing.space3 -
                                          AppMetrics.touchTarget -
                                          AppSpacing.space2,
                                    ),
                                    cacheWidth:
                                        (logicalWidth *
                                                MediaQuery.devicePixelRatioOf(
                                                  context,
                                                ))
                                            .ceil()
                                            .clamp(1, 1536),
                                  );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.space5 + insets.left,
                insets.top + AppSpacing.space3,
                AppSpacing.space5 + insets.right,
                AppSpacing.space3,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppMetrics.homeContentMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HomeHeader(
                        onUpgrade: onUpgrade,
                        onNotifications: onNotifications,
                        onChat: onChat,
                        onLeaderboard: onLeaderboard,
                      ),
                      SizedBox(
                        height: (constraints.maxWidth * .18).clamp(64, 104),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          key: const Key('homePersonalizeAction'),
                          tooltip: context.l10n.homePersonalize,
                          onPressed: onPersonalize,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.white.withValues(
                              alpha: .75,
                            ),
                            foregroundColor: AppColors.blue100,
                            minimumSize: const Size.square(
                              AppMetrics.touchTarget,
                            ),
                            shape: const CircleBorder(),
                          ),
                          icon: const Icon(
                            Icons.palette_outlined,
                            size: AppMetrics.iconSmall,
                          ),
                        ),
                      ),
                    ],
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

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.onUpgrade,
    required this.onNotifications,
    this.onChat,
    this.onLeaderboard,
  });
  final VoidCallback onUpgrade, onNotifications;
  final VoidCallback? onChat, onLeaderboard;

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionBloc?>();
    return session == null
        ? _content(context, null)
        : BlocSelector<SessionBloc, SessionState, AuthenticatedUser?>(
            bloc: session,
            selector: (state) =>
                state is SessionAuthenticated ? state.user : null,
            builder: _content,
          );
  }

  Widget _content(BuildContext context, AuthenticatedUser? user) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l.homeGreetingMorning
        : hour < 18
        ? l.homeGreetingAfternoon
        : l.homeGreetingEvening;
    final fullName = user?.fullName.trim() ?? '';
    final name = fullName.isEmpty ? 'NexLingo' : fullName;
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          key: const Key('homeGreetingText'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.blue100),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          name,
          key: const Key('homeUserName'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Tooltip(
            message: l.homeUpgradePro,
            child: TextButton.icon(
              key: const Key('homeUpgradeAction'),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.white.withValues(alpha: .75),
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: AppSpacing.space1,
                ),
                minimumSize: const Size(48, 36),
                tapTargetSize: MaterialTapTargetSize.padded,
                visualDensity: VisualDensity.standard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              onPressed: onUpgrade,
              icon: SvgPicture.asset(
                'assets/svg/ic_crown.svg',
                width: 16,
                height: 16,
                excludeFromSemantics: true,
                colorFilter: const ColorFilter.mode(
                  AppColors.primaryDark,
                  BlendMode.srcIn,
                ),
              ),
              label: Text(
                'PRO',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space1),
        IconButtonTheme(
          data: IconButtonThemeData(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size.square(
                AppMetrics.homeCompactButtonHeight,
              ),
              fixedSize: const Size.square(AppMetrics.homeCompactButtonHeight),
              iconSize: AppMetrics.iconSmall,
              padding: const EdgeInsets.all(AppSpacing.space2),
              tapTargetSize: MaterialTapTargetSize.padded,
              visualDensity: VisualDensity.standard,
              shape: const CircleBorder(),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onChat != null)
                IconButton(
                  key: const Key('homeTutorAction'),
                  tooltip: l.tutorTitle,
                  onPressed: onChat,
                  padding: const EdgeInsets.all(AppSpacing.space1),
                  icon: Image.asset(
                    'assets/rive/image.png',
                    width: 28,
                    height: 28,
                    cacheWidth: 96,
                    excludeFromSemantics: true,
                  ),
                ),
              if (onLeaderboard != null)
                IconButton(
                  key: const Key('homeLeaderboardAction'),
                  tooltip: l.leaderboardTitle,
                  onPressed: onLeaderboard,
                  icon: const Icon(Icons.emoji_events_outlined),
                ),
              NotificationBell(onPressed: onNotifications),
            ],
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 260 ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        return SizedBox(
          key: const Key('homeHeader'),
          width: double.infinity,
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    identity,
                    const SizedBox(height: AppSpacing.space2),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: actions,
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: identity),
                    const SizedBox(width: AppSpacing.space2),
                    actions,
                  ],
                ),
        );
      },
    );
  }
}
