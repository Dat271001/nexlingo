import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';

final class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = _appColors(
      Theme.of(context),
    );

    final bottomNavigationClearance =
    AppBottomNavigationBar.contentClearance(
      context,
    );

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: ResponsiveBuilder(
          builder: (context, info) {
            return ListView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              padding: ContentConstraints.pagePadding(
                info.width,
              ).copyWith(
                bottom: bottomNavigationClearance,
              ),
              children: <Widget>[
                Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    key: const Key(
                      'homeContentContainer',
                    ),
                    constraints: const BoxConstraints(
                      maxWidth: 560,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const _HomeHeader(),

                        const SizedBox(
                          height: AppSpacing.space5,
                        ),

                        _PronunciationHero(
                          onStart: () {
                            context.go(
                              AppRoutes.pronunciationList,
                            );
                          },
                        ),

                        const SizedBox(
                          height: AppSpacing.space4,
                        ),

                        _DialoguePracticeAction(
                          onTap: () {
                            context.go(
                              AppRoutes.pronunciationDialogues,
                            );
                          },
                        ),

                        const SizedBox(
                          height: AppSpacing.space3,
                        ),

                        _PronunciationHistoryAction(
                          onTap: () {
                            context.go(
                              AppRoutes.pronunciationHistory,
                            );
                          },
                        ),
                      ],
                    ),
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

String _homeGreeting(
    AppLocalizations l10n,
    SessionState state,
    ) {
  if (state is! SessionAuthenticated) {
    return l10n.homeGenericGreeting;
  }

  final fullName = state.user.fullName.trim();

  if (fullName.isNotEmpty) {
    return l10n.homeGreetingWithName(
      fullName,
    );
  }

  final email = state.user.email.trim();

  if (email.isNotEmpty) {
    return l10n.homeGreetingWithName(
      email,
    );
  }

  return l10n.homeGenericGreeting;
}

AppColorScheme _appColors(
    ThemeData theme,
    ) {
  return theme.extension<AppColorScheme>() ??
      AppColorScheme.light();
}

/// =============================================================================
/// HEADER
/// =============================================================================

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _appColors(theme);
    final l10n = context.l10n;

    return BlocBuilder<SessionBloc, SessionState>(
      buildWhen: (previous, current) {
        return previous != current;
      },
      builder: (context, state) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            /*
             * =========================================================
             * GREETING
             * =========================================================
             */
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _homeGreeting(
                      l10n,
                      state,
                    ),
                    key: const Key(
                      'homeGreetingText',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme
                        .textTheme
                        .titleMedium
                        ?.copyWith(
                      color: colors.title,
                      fontSize: 17,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.25,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    /*
                     * Nếu app đã có localization cho câu này
                     * thì có thể đổi lại thành:
                     *
                     * l10n.homePracticePrompt
                     */
                    'Bạn muốn luyện gì hôm nay?',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme
                        .textTheme
                        .bodySmall
                        ?.copyWith(
                      color: colors.muted,
                      fontSize: 12.5,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            /*
             * =========================================================
             * PRO
             * =========================================================
             */
            _UpgradeProButton(
              onPressed: () {
                context.push(AppRoutes.premium);
              },
            ),

            const SizedBox(width: 8),

            /*
             * =========================================================
             * NOTIFICATION
             * =========================================================
             */
            _NotificationButton(
              onPressed: () {
                /*
                 * Khi có route Notification:
                 *
                 * context.push(AppRoutes.notifications);
                 */
              },
            ),
          ],
        );
      },
    );
  }
}

/// =============================================================================
/// UPGRADE PRO
/// =============================================================================

final class _UpgradeProButton extends StatelessWidget {
  const _UpgradeProButton({
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Nâng cấp Pro',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(13),
          splashColor: Colors.white.withValues(
            alpha: 0.10,
          ),
          highlightColor: Colors.white.withValues(
            alpha: 0.06,
          ),
          child: Ink(
            height: 38,
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
            ),
            decoration: BoxDecoration(
              /*
               * Vàng sáng bên trái ->
               * vàng cam đậm dần về bên phải.
               */
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  Color(0xFFFFCC42),
                  Color(0xFFFFB11B),
                  Color(0xFFF28A00),
                ],
                stops: <double>[
                  0,
                  0.52,
                  1,
                ],
              ),
              borderRadius: BorderRadius.circular(
                13,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(
                    0xFFF59E0B,
                  ).withValues(
                    alpha: 0.24,
                  ),
                  blurRadius: 9,
                  offset: const Offset(
                    0,
                    3,
                  ),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 17,
                  color: Colors.white,
                ),

                SizedBox(width: 5),

                Text(
                  'Nâng cấp Pro',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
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

/// =============================================================================
/// NOTIFICATION
/// =============================================================================

final class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = _appColors(
      Theme.of(context),
    );

    return Semantics(
      button: true,
      label: 'Thông báo',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceRaised,
              border: Border.all(
                color: colors.outline,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(
                  Icons.notifications_none_rounded,
                  size: 21,
                  color: colors.title,
                ),

                /*
                 * Badge thông báo nhỏ.
                 */
                Positioned(
                  top: 7,
                  right: 8,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFEF4444,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.surfaceRaised,
                        width: 1.3,
                      ),
                    ),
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

/// =============================================================================
/// PRONUNCIATION HERO
/// =============================================================================

final class _PronunciationHero extends StatelessWidget {
  const _PronunciationHero({
    required this.onStart,
  });

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Container(
      key: const Key(
        'homePronunciationHero',
      ),
      padding: const EdgeInsets.all(
        AppSpacing.space5,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(
          AppRadius.xLarge,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            crossAxisAlignment:
            WrapCrossAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.mic_rounded,
                color: AppColors.white,
              ),

              Text(
                l10n.homeHeroEyebrow,
                style: theme
                    .textTheme
                    .labelLarge
                    ?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: AppSpacing.space4,
          ),

          Text(
            l10n.homeHeroTitle,
            style: theme
                .textTheme
                .headlineSmall
                ?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(
            height: AppSpacing.space2,
          ),

          Text(
            l10n.homeHeroPromise,
            style: theme
                .textTheme
                .titleMedium
                ?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(
            height: AppSpacing.space2,
          ),

          Text(
            l10n.homeHeroDescription,
            style: theme
                .textTheme
                .bodyMedium
                ?.copyWith(
              color: AppColors.white.withValues(
                alpha: 0.88,
              ),
            ),
          ),

          const SizedBox(
            height: AppSpacing.space5,
          ),

          Semantics(
            button: true,
            label:
            l10n.homeSentencePronunciationSemantics,
            child: FilledButton.icon(
              key: const Key(
                'homeSentencePronunciationCta',
              ),
              style: FilledButton.styleFrom(
                backgroundColor:
                AppColors.white,
                foregroundColor:
                AppColors.primary,
              ),
              onPressed: onStart,
              icon: const Icon(
                Icons.mic_rounded,
              ),
              label: Text(
                l10n.homeSentencePronunciationCta,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// =============================================================================
/// DIALOGUE PRACTICE
/// =============================================================================

final class _DialoguePracticeAction
    extends StatelessWidget {
  const _DialoguePracticeAction({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _appColors(theme);
    final l10n = context.l10n;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.homeDialogueSemantics,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key(
            'homeDialoguePracticeAction',
          ),
          borderRadius: BorderRadius.circular(
            AppRadius.large,
          ),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.all(
              AppSpacing.space4,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceRaised,
              borderRadius: BorderRadius.circular(
                AppRadius.large,
              ),
              border: Border.all(
                color: colors.outline,
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(
                    AppSpacing.space3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius:
                    BorderRadius.circular(
                      AppRadius.medium,
                    ),
                  ),
                  child: const Icon(
                    Icons.forum_rounded,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(
                  width: AppSpacing.space3,
                ),

                Flexible(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.homeDialogueTitle,
                        style: theme
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                          color: colors.title,
                          fontWeight:
                          FontWeight.w800,
                        ),
                      ),

                      const SizedBox(
                        height: AppSpacing.space1,
                      ),

                      Text(
                        l10n.homeDialogueDescription,
                        style: theme
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                          color: colors.muted,
                        ),
                      ),

                      const SizedBox(
                        height: AppSpacing.space2,
                      ),

                      Text(
                        l10n.homeDialogueAction,
                        style: theme
                            .textTheme
                            .labelLarge
                            ?.copyWith(
                          color:
                          AppColors.primary,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  width: AppSpacing.space2,
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// =============================================================================
/// HISTORY
/// =============================================================================

final class _PronunciationHistoryAction
    extends StatelessWidget {
  const _PronunciationHistoryAction({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _appColors(theme);
    final l10n = context.l10n;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.homeHistorySemantics,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key(
            'homePronunciationHistoryAction',
          ),
          borderRadius: BorderRadius.circular(
            AppRadius.medium,
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal:
              AppSpacing.space2,
              vertical:
              AppSpacing.space3,
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.history_rounded,
                  color: AppColors.primary,
                ),

                const SizedBox(
                  width: AppSpacing.space3,
                ),

                Flexible(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.homeHistoryAction,
                        style: theme
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                          color: colors.title,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      const SizedBox(
                        height: AppSpacing.space1,
                      ),

                      Text(
                        l10n.homeHistoryDescription,
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  width: AppSpacing.space2,
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}