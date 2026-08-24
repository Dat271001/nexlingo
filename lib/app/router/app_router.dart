import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/router/router_refresh_notifier.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/change_password_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/login_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/learning/presentation/learning_page.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_page.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_dialogue_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_dialogue_list_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_history_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String learning = '/learning';
  static const String practice = '/practice';
  static const String pronunciationList = '/practice/pronunciation';
  static const String pronunciationDialogues =
      '/practice/pronunciation/dialogues';
  static String pronunciationDialogueDetail(String dialogueId) =>
      '/practice/pronunciation/dialogues/$dialogueId';
  static String pronunciationDialogueTurnPractice(
    String dialogueId,
    String turnId,
  ) => '/practice/pronunciation/dialogues/$dialogueId/turns/$turnId/practice';
  static const String pronunciationHistory = '/practice/pronunciation/history';
  static String pronunciationAttemptDetail(String attemptId) =>
      '/practice/pronunciation/attempts/$attemptId';
  static String pronunciationPractice(String exerciseId) =>
      '/practice/pronunciation/$exerciseId';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String changePassword = '/settings/change-password';
}

GoRouter createAppRouter(AppDependencies dependencies) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: RouterRefreshNotifier(dependencies.sessionBloc.stream),
    redirect: (context, state) =>
        _redirect(dependencies.sessionBloc.state, state.uri.path),
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => OnboardingPage(
          onboardingRepository: dependencies.onboardingRepository,
          audioPlaybackRepository: dependencies.audioPlaybackRepository,
          audioRecordingRepository: dependencies.audioRecordingRepository,
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _authTransitionPage(
          state: state,
          motion: _AuthPageMotion.login,
          child: LoginPage(
            loginBloc: LoginBloc(login: dependencies.loginUseCase),
            onRegisterPressed: () =>
                _switchAuthRoute(context, AppRoutes.register),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) {
          return _authTransitionPage(
            state: state,
            motion: _AuthPageMotion.register,
            child: RegisterPage(
              registerBloc: RegisterBloc(
                register: dependencies.registerUseCase,
              ),
              onLoginPressed: () => _switchAuthRoute(context, AppRoutes.login),
              onRegistrationSucceeded: () => context.go(AppRoutes.login),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.pronunciationDialogues,
        builder: (context, state) => const PronunciationDialogueListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: ':dialogueId',
            builder: (context, state) {
              final dialogueId = state.pathParameters['dialogueId'] ?? '';
              return PronunciationDialogueDetailScreen(dialogueId: dialogueId);
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'turns/:turnId/practice',
                builder: (context, state) {
                  final dialogueId = state.pathParameters['dialogueId'] ?? '';
                  final turnId = state.pathParameters['turnId'] ?? '';
                  return PronunciationPracticeScreen.dialogueTurn(
                    dialogueId: dialogueId,
                    turnId: turnId,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.pronunciationList,
        builder: (context, state) => const PronunciationExerciseListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'history',
            builder: (context, state) => const PronunciationHistoryScreen(),
          ),
          GoRoute(
            path: 'attempts/:attemptId',
            builder: (context, state) {
              final attemptId = state.pathParameters['attemptId'] ?? '';
              return PronunciationAttemptDetailScreen(attemptId: attemptId);
            },
          ),
          GoRoute(
            path: ':exerciseId',
            builder: (context, state) {
              final exerciseId = state.pathParameters['exerciseId'] ?? '';
              return PronunciationPracticeScreen(exerciseId: exerciseId);
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.learning,
                builder: (context, state) => const LearningPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.practice,
                builder: (context, state) => const PracticePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => SettingsPage(
                  logoutUseCase: dependencies.logoutUseCase,
                  onChangePasswordPressed: () =>
                      context.push<bool>(AppRoutes.changePassword),
                ),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'change-password',
                    builder: (context, state) => ChangePasswordPage(
                      changePasswordBloc: ChangePasswordBloc(
                        changePassword: dependencies.changePasswordUseCase,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

const Duration _authFormTransitionDuration = Duration(milliseconds: 320);
const Duration _authContainerTransitionDuration = Duration(milliseconds: 380);
const double _authIncomingSlideDistance = 0.06;
const double _authOutgoingSlideDistance = 0.025;

enum _AuthPageMotion { login, register }

bool _authRouteSwitchInProgress = false;

void _switchAuthRoute(BuildContext context, String location) {
  if (_authRouteSwitchInProgress) {
    return;
  }
  FocusManager.instance.primaryFocus?.unfocus();
  _authRouteSwitchInProgress = true;
  context.go(location);
  Future<void>.delayed(_authContainerTransitionDuration, () {
    _authRouteSwitchInProgress = false;
  });
}

CustomTransitionPage<void> _authTransitionPage({
  required GoRouterState state,
  required Widget child,
  required _AuthPageMotion motion,
}) {
  final incomingOffset = switch (motion) {
    _AuthPageMotion.login => const Offset(-_authIncomingSlideDistance, 0),
    _AuthPageMotion.register => const Offset(_authIncomingSlideDistance, 0),
  };
  final outgoingOffset = switch (motion) {
    _AuthPageMotion.login => const Offset(-_authOutgoingSlideDistance, 0),
    _AuthPageMotion.register => const Offset(_authOutgoingSlideDistance, 0),
  };
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: _authFormTransitionDuration,
    reverseTransitionDuration: const Duration(milliseconds: 280),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final disableAnimations =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      final incomingAnimation = animation.drive(
        CurveTween(curve: Curves.easeOutCubic),
      );
      if (disableAnimations) {
        return FadeTransition(opacity: incomingAnimation, child: child);
      }
      final outgoingAnimation = secondaryAnimation.drive(
        CurveTween(curve: Curves.easeInOutCubic),
      );
      return FadeTransition(
        opacity: incomingAnimation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: incomingOffset,
            end: Offset.zero,
          ).animate(incomingAnimation),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: outgoingOffset,
            ).animate(outgoingAnimation),
            child: child,
          ),
        ),
      );
    },
  );
}

String? _redirect(SessionState sessionState, String location) {
  final isAuthRoute =
      location == AppRoutes.login || location == AppRoutes.register;
  final isSplash = location == AppRoutes.splash;
  final isOnboarding = location == AppRoutes.onboarding;

  return switch (sessionState) {
    SessionInitial() ||
    SessionRestoring() => isSplash ? null : AppRoutes.splash,
    SessionOnboardingRequired() => isOnboarding ? null : AppRoutes.onboarding,
    SessionUnauthenticated() => isAuthRoute ? null : AppRoutes.login,
    SessionExpired() => location == AppRoutes.login ? null : AppRoutes.login,
    SessionAuthenticated() =>
      isAuthRoute || isSplash || isOnboarding ? AppRoutes.home : null,
  };
}

final class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StatusBarRegion(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}

final class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = <String>[
      l10n.homeTab,
      l10n.learningTab,
      l10n.practiceTab,
      l10n.profileTab,
      l10n.settingsTab,
    ];
    final icons = <IconData>[
      Icons.home_outlined,
      Icons.school_outlined,
      Icons.mic_outlined,
      Icons.person_outline,
      Icons.settings_outlined,
    ];
    final selectedIcons = <IconData>[
      Icons.home_rounded,
      Icons.school_rounded,
      Icons.mic_rounded,
      Icons.person_rounded,
      Icons.settings_rounded,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _goBranch,
                  labelType: NavigationRailLabelType.all,
                  destinations: List<NavigationRailDestination>.generate(
                    labels.length,
                    (index) => NavigationRailDestination(
                      icon: Icon(icons[index]),
                      selectedIcon: Icon(selectedIcons[index]),
                      label: Text(labels[index]),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }
        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: _AppBottomNavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _goBranch,
            labels: labels,
            icons: icons,
            selectedIcons: selectedIcons,
          ),
        );
      },
    );
  }

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

final class _AppBottomNavigationBar extends StatelessWidget {
  const _AppBottomNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.labels,
    required this.icons,
    required this.selectedIcons,
  });

  static const int _centerIndex = 2;
  static const double _barHeight = 76;
  static const double _centerButtonSize = 60;
  static const double _centerItemExtent = 84;
  static const double _centerOverlap = 20;
  static const double _horizontalMargin = AppSpacing.lg;
  static const double _bottomMargin = AppSpacing.sm;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<String> labels;
  final List<IconData> icons;
  final List<IconData> selectedIcons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: _barHeight + _centerOverlap + _bottomMargin + bottomInset,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            Positioned(
              left: _horizontalMargin,
              right: _horizontalMargin,
              bottom: _bottomMargin + bottomInset,
              height: _barHeight,
              child: DecoratedBox(
                key: const Key('appShellBottomBar'),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.72,
                    ),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.ink900.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  child: Row(
                    children: <Widget>[
                      for (final index in <int>[0, 1])
                        _AppBottomNavigationItem(
                          key: Key('appShellNavItem-$index'),
                          order: index.toDouble(),
                          label: labels[index],
                          icon: icons[index],
                          selectedIcon: selectedIcons[index],
                          selected: index == selectedIndex,
                          center: false,
                          onTap: () => onDestinationSelected(index),
                        ),
                      const SizedBox(width: _centerItemExtent),
                      for (final index in <int>[3, 4])
                        _AppBottomNavigationItem(
                          key: Key('appShellNavItem-$index'),
                          order: index.toDouble(),
                          label: labels[index],
                          icon: icons[index],
                          selectedIcon: selectedIcons[index],
                          selected: index == selectedIndex,
                          center: false,
                          onTap: () => onDestinationSelected(index),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: _AppBottomNavigationItem(
                key: const Key('appShellNavItem-2'),
                order: _centerIndex.toDouble(),
                label: labels[_centerIndex],
                icon: icons[_centerIndex],
                selectedIcon: selectedIcons[_centerIndex],
                selected: selectedIndex == _centerIndex,
                center: true,
                centerButtonSize: _centerButtonSize,
                centerItemExtent: _centerItemExtent,
                onTap: () => onDestinationSelected(_centerIndex),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _AppBottomNavigationItem extends StatelessWidget {
  const _AppBottomNavigationItem({
    required this.order,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.center,
    this.centerButtonSize = 46,
    this.centerItemExtent = 84,
    required this.onTap,
    super.key,
  });

  final double order;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final bool center;
  final double centerButtonSize;
  final double centerItemExtent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = AppColors.ink500;
    final contentColor = selected ? activeColor : inactiveColor;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: contentColor,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      height: 1.1,
    );

    final item = FocusTraversalOrder(
      order: NumericFocusOrder(order),
      child: Semantics(
        sortKey: OrdinalSortKey(order),
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.x3Large),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: center ? 0 : AppSpacing.xs,
              ),
              child: Column(
                mainAxisAlignment: center
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: <Widget>[
                  if (center)
                    AnimatedContainer(
                      key: const Key('appShellCenterNavCircle'),
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      width: centerButtonSize,
                      height: centerButtonSize,
                      decoration: BoxDecoration(
                        color: activeColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 4,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: activeColor.withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        selected ? selectedIcon : icon,
                        color: theme.colorScheme.onPrimary,
                        size: 27,
                      ),
                    )
                  else
                    Icon(
                      selected ? selectedIcon : icon,
                      color: contentColor,
                      size: 25,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: labelStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (center) {
      return SizedBox(
        width: centerItemExtent,
        height: centerItemExtent,
        child: item,
      );
    }

    return Expanded(child: item);
  }
}

final class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notFoundTitle)),
      body: AppEmptyState(
        icon: Icons.search_off_outlined,
        title: l10n.notFoundTitle,
        message: l10n.notFoundMessage,
        action: FilledButton.icon(
          onPressed: () => context.go(AppRoutes.home),
          icon: const Icon(Icons.home_outlined),
          label: Text(l10n.homeTab),
        ),
      ),
    );
  }
}
