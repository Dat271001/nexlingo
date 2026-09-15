import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_page.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/router/router_refresh_notifier.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/app_onboarding/presentation/app_onboarding_page.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/change_password_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/login_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/features/premium/presentation/premium_page.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_history_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_library_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_mastery_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_practice_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/minimal_pairs_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_home_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:nexlingo/features/speaking/presentation/speaking_entry.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/vocabulary_routes.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String appIntro = '/intro';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String learning = '/learning';
  static const String speaking = '/learning/speaking';
  static const String vocabulary = '/learning/vocabulary';
  static const String vocabularyTopics = '/learning/vocabulary/topics';
  static const String vocabularyWords = '/learning/vocabulary/words';
  static String vocabularyTopic(int id) => '/learning/vocabulary/topics/$id';
  static String vocabularyDetail(int id) => '/learning/vocabulary/words/$id';
  static const String vocabularyProgress = '/learning/vocabulary/progress';
  static const String vocabularyFlashcards = '/learning/vocabulary/flashcards';
  static const String vocabularyReview = '/learning/vocabulary/review';
  static const String vocabularyGames = '/learning/vocabulary/games';
  static String vocabularyGame(String type) =>
      '/learning/vocabulary/games/$type';
  static const String vocabularyGameHistory =
      '/learning/vocabulary/game-history';
  static const String practice = '/practice';
  static const String pronunciationList = '/practice/pronunciation';
  static const String pronunciationIpaLibrary = '/practice/pronunciation/ipa';
  static String pronunciationIpaDetail(int phonemeId) =>
      '/practice/pronunciation/ipa/$phonemeId';
  static String pronunciationIpaHistory(int phonemeId) =>
      '/practice/pronunciation/ipa/$phonemeId/history';
  static String pronunciationIpaPractice(int phonemeId, int exampleWordId) =>
      '/practice/pronunciation/ipa/$phonemeId/examples/$exampleWordId/practice';
  static const String pronunciationRules = '/practice/pronunciation/rules';
  static String pronunciationRuleDetail(int ruleId) =>
      '/practice/pronunciation/rules/$ruleId';
  static const String pronunciationMinimalPairs =
      '/practice/pronunciation/minimal-pairs';
  static const String pronunciationMastery = '/practice/pronunciation/mastery';
  static const String pronunciationBookmarks =
      '/practice/pronunciation/bookmarks';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String changePassword = '/settings/change-password';
  static const String premium = '/premium';
}

GoRouter createAppRouter(AppDependencies dependencies) {
  return GoRouter(
    observers: [vocabularyRouteObserver],
    initialLocation: AppRoutes.splash,
    refreshListenable: RouterRefreshNotifier(dependencies.sessionBloc.stream),
    redirect: (context, state) =>
        _redirect(dependencies.sessionBloc.state, state.uri.path),
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: <RouteBase>[
      vocabularyRoutes(dependencies),
      GoRoute(
        path: AppRoutes.speaking,
        builder: (context, state) => SpeakingEntry(dependencies: dependencies),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.appIntro,
        builder: (context, state) => BlocBuilder<SessionBloc, SessionState>(
          builder: (context, sessionState) {
            return AppOnboardingPage(
              hasStarted:
                  sessionState is SessionAppIntroRequired &&
                  sessionState.hasStarted,
              isStarting:
                  sessionState is SessionAppIntroRequired &&
                  sessionState.isStarting,
              isCompleting:
                  sessionState is SessionAppIntroRequired &&
                  sessionState.isCompleting,
              onStartPressed: () {
                context.read<SessionBloc>().add(const SessionAppIntroStarted());
              },
              onCompleted: () {
                context.read<SessionBloc>().add(
                  const SessionAppIntroCompleted(),
                );
              },
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) {
          final sessionState = dependencies.sessionBloc.state;
          final destination = sessionState is SessionOnboardingRequired
              ? sessionState.destination
              : sessionState is SessionOnboardingStatusFailure
              ? AccountSetupDestination(
                  kind: AccountSetupDestinationKind.unsupported,
                  status: sessionState.status ?? _unknownOnboardingStatusData(),
                  failure: sessionState.failure,
                )
              : _unsupportedOnboardingDestination();
          return AccountSetupPage(
            destination: destination,
            isCompleting:
                sessionState is SessionOnboardingRequired &&
                sessionState.isCompleting,
            onboardingRepository: dependencies.onboardingRepository,
            goalSurveyRepository: dependencies.goalSurveyRepository,
            placementTestRepository: dependencies.placementTestRepository,
            audioPlaybackRepository: dependencies.audioPlaybackRepository,
            audioRecordingRepository: dependencies.audioRecordingRepository,
            onRetry: () {
              context.read<SessionBloc>().add(
                const SessionOnboardingStatusRetryRequested(),
              );
            },
            onCompleted: () {
              context.read<SessionBloc>().add(
                const SessionAccountSetupAcknowledged(),
              );
            },
          );
        },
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
        path: AppRoutes.pronunciationList,
        builder: (context, state) => const PronunciationHomeScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'ipa',
            builder: (context, state) => const IpaLibraryScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: ':phonemeId/history',
                builder: (context, state) => IpaHistoryScreen(
                  phonemeId: _parsePositiveInt(
                    state.pathParameters['phonemeId'],
                  ),
                ),
              ),
              GoRoute(
                path: ':phonemeId',
                builder: (context, state) => IpaDetailScreen(
                  phonemeId: _parsePositiveInt(
                    state.pathParameters['phonemeId'],
                  ),
                  audioPlaybackRepository: dependencies.audioPlaybackRepository,
                ),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'examples/:exampleWordId/practice',
                    builder: (context, state) => IpaPracticeScreen(
                      phonemeId: _parsePositiveInt(
                        state.pathParameters['phonemeId'],
                      ),
                      exampleWordId: _parsePositiveInt(
                        state.pathParameters['exampleWordId'],
                      ),
                      recordingRepository:
                          dependencies.audioRecordingRepository,
                      playbackRepository: dependencies.audioPlaybackRepository,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'rules',
            builder: (context, state) => const PronunciationRulesScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: ':ruleId',
                builder: (context, state) => PronunciationRuleDetailScreen(
                  ruleId: _parsePositiveInt(state.pathParameters['ruleId']),
                  audioPlaybackRepository: dependencies.audioPlaybackRepository,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'minimal-pairs',
            builder: (context, state) => MinimalPairsScreen(
              audioPlaybackRepository: dependencies.audioPlaybackRepository,
            ),
          ),
          GoRoute(
            path: 'mastery',
            builder: (context, state) => const IpaMasteryScreen(),
          ),
          GoRoute(
            path: 'bookmarks',
            builder: (context, state) => const IpaBookmarksScreen(),
          ),
          GoRoute(
            path: 'dialogues',
            builder: (context, state) =>
                const _UnsupportedPronunciationRoutePage(),
            routes: <RouteBase>[
              GoRoute(
                path: ':dialogueId',
                builder: (context, state) =>
                    const _UnsupportedPronunciationRoutePage(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'turns/:turnId/practice',
                    builder: (context, state) =>
                        const _UnsupportedPronunciationRoutePage(),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'history',
            builder: (context, state) =>
                const _UnsupportedPronunciationRoutePage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.premium,
        builder: (context, state) => const PremiumPage(),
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
                builder: (context, state) => VocabularyEntry(
                  builder: (repo) => VocabularyHomePage(repository: repo),
                ),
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

int? _parsePositiveInt(String? value) {
  if (value == null || !RegExp(r'^[1-9]\d*$').hasMatch(value)) {
    return null;
  }
  return int.tryParse(value);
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
  final isIntro = location == AppRoutes.appIntro;
  final isOnboarding = location == AppRoutes.onboarding;

  return switch (sessionState) {
    SessionInitial() ||
    SessionRestoring() ||
    SessionOnboardingResolving() => isSplash ? null : AppRoutes.splash,
    SessionAppIntroRequired() => isIntro ? null : AppRoutes.appIntro,
    SessionOnboardingRequired() || SessionOnboardingStatusFailure() =>
      isOnboarding ? null : AppRoutes.onboarding,
    SessionUnauthenticated() => isAuthRoute ? null : AppRoutes.login,
    SessionExpired() => location == AppRoutes.login ? null : AppRoutes.login,
    SessionAuthenticated() =>
      isAuthRoute || isSplash || isOnboarding || isIntro
          ? AppRoutes.home
          : null,
  };
}

OnboardingStatus _unknownOnboardingStatusData() {
  return OnboardingStatus(
    placementTestCompleted: false,
    goalSurveyCompleted: false,
    settingsCompleted: false,
    onboardingCompleted: false,
    nextStep: OnboardingStep.fromRaw('UNKNOWN'),
    stepNumber: 0,
    totalSteps: 0,
    userName: null,
    placementCefrLevel: null,
    dailyGoalXp: null,
    roadmapGenerated: false,
  );
}

AccountSetupDestination _unsupportedOnboardingDestination() {
  return AccountSetupDestination(
    kind: AccountSetupDestinationKind.unsupported,
    status: _unknownOnboardingStatusData(),
  );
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

  static const double _barHeight = 72;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<String> labels;
  final List<IconData> icons;
  final List<IconData> selectedIcons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      key: const Key('appShellBottomBar'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.72),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _barHeight,
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Row(
              children: <Widget>[
                for (var index = 0; index < labels.length; index += 1)
                  _AppBottomNavigationItem(
                    key: Key('appShellNavItem-$index'),
                    order: index.toDouble(),
                    label: labels[index],
                    icon: icons[index],
                    selectedIcon: selectedIcons[index],
                    selected: index == selectedIndex,
                    onTap: () => onDestinationSelected(index),
                  ),
              ],
            ),
          ),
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
    required this.onTap,
    super.key,
  });

  final double order;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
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
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 140),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeOutCubic,
                  child: Icon(
                    key: ValueKey<IconData>(selected ? selectedIcon : icon),
                    selected ? selectedIcon : icon,
                    color: contentColor,
                    size: 25,
                  ),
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
    );

    return Expanded(child: item);
  }
}

final class _UnsupportedPronunciationRoutePage extends StatelessWidget {
  const _UnsupportedPronunciationRoutePage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pronunciationTitle)),
      body: AppEmptyState(
        key: const Key('pronunciationUnsupportedRouteState'),
        icon: Icons.mic_off_outlined,
        title: l10n.notFoundTitle,
        message: l10n.notFoundMessage,
        action: FilledButton.icon(
          onPressed: () => context.go(AppRoutes.pronunciationList),
          icon: const Icon(Icons.mic_outlined),
          label: Text(l10n.practicePronunciationLearningAction),
        ),
      ),
    );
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
