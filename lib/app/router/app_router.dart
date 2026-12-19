import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_page.dart';
import 'package:nexlingo/app/account_setup/session_destination.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_branch_transition.dart';
import 'package:nexlingo/app/router/app_shell.dart';
import 'package:nexlingo/app/router/chat_routes.dart';
import 'package:nexlingo/app/router/classroom_routes.dart';
import 'package:nexlingo/app/router/router_refresh_notifier.dart';
import 'package:nexlingo/app/router/tutor_routes.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/pages/today_plan_page.dart';
import 'package:nexlingo/features/app_onboarding/presentation/app_onboarding_page.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_callback.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/change_password_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/login_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/classroom/domain/repositories/classroom_repository.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_pages.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_personalization_page.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/notifications/presentation/notification_page.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/features/premium/presentation/premium_page.dart';
import 'package:nexlingo/features/profile/presentation/personal_information_page.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/features/progress/domain/league.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/league_page.dart';
import 'package:nexlingo/features/progress/presentation/progress_page.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/use_cases/resolve_assigned_example.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_assignment_entry.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_history_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_history_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_library_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_mastery_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_practice_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/minimal_pairs_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_home_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart';
import 'package:nexlingo/features/roadmap/domain/roadmap_history.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_history_page.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_page.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:nexlingo/features/settings/presentation/settings_preference_page.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_routes.dart';
import 'package:nexlingo/features/speaking/presentation/pages/custom_scenario_pages.dart';
import 'package:nexlingo/features/speaking/presentation/pages/scenario_editor_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_history_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_report_page.dart';
import 'package:nexlingo/features/speaking/presentation/speaking_entry.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_progress_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/vocabulary_routes.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String appIntro = '/intro';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String todayPlan = '/today-plan';
  static const String notifications = '/notifications';
  static const String roadmap = '/roadmap';
  static const String learning = '/learning';
  static const String speaking = '/practice/speaking';
  static const String speakingHistory = '$speaking/history';
  static const String speakingScenarios = '$speaking/scenarios';
  static const String speakingScenarioCreate = '$speakingScenarios/new';
  static String speakingScenario(int id) => '$speakingScenarios/$id';
  static String speakingScenarioEdit(int id) => '$speakingScenarios/$id/edit';
  static String speakingHistoryReport(int id) => '$speakingHistory/$id';
  static String speakingReport(int id) => '$speaking/reports/$id';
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
  static String pronunciationIpaHistoryDetail(int phonemeId, int practiceId) =>
      '/practice/pronunciation/ipa/$phonemeId/history/$practiceId';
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
  static const String profileInformation = '/profile/information';
  static const String homePersonalization = '/home/personalization';
  static const String progress = '/progress';
  static const String league = '/progress/league';
  static const String progressActivity = '/progress/activity';
  static const String progressSkills = '/progress/skills';
  static const String progressMilestones = '/progress/milestones';
  static const String progressVocabulary = '/progress/vocabulary';
  static const String progressHistory = '/progress/history';
  static const String progressPronunciation = '/progress/pronunciation';
  static const String settings = '/profile/settings';
  static const String settingsAppearance = '$settings/appearance';
  static const String settingsLanguage = '$settings/language';
  static const String changePassword = '/profile/settings/change-password';
  static const String premium = '/premium';
  static const tabRootPaths = {home, roadmap, practice, progress, profile};
}

GoRouter createAppRouter(AppDependencies dependencies) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    overridePlatformDefaultLocation: OAuthCallback.isOAuthUri(
      Uri.parse(WidgetsBinding.instance.platformDispatcher.defaultRouteName),
    ),
    refreshListenable: RouterRefreshNotifier(dependencies.sessionBloc.stream),
    redirect: (context, state) =>
        _redirect(dependencies.sessionBloc.state, state.uri.path),
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.league,
        builder: (context, state) {
          final session = dependencies.sessionBloc.state;
          if (session is! SessionAuthenticated) return const SizedBox.shrink();
          return LeaguePage(
            key: ValueKey(session.user.id),
            accountId: session.user.id,
            repository: getIt<LeagueRepository>(),
            initialGlobal: state.uri.queryParameters['tab'] == 'global',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.profileInformation,
        builder: (context, state) =>
            PersonalInformationPage(repository: dependencies.profileRepository),
      ),
      GoRoute(
        path: AppRoutes.homePersonalization,
        builder: (context, state) => const HomePersonalizationPage(),
      ),
      GoRoute(
        path: '/learning/speaking',
        redirect: (context, state) =>
            state.uri.replace(path: AppRoutes.speaking).toString(),
      ),
      GoRoute(
        path: '/settings',
        redirect: (context, state) =>
            state.uri.replace(path: AppRoutes.settings).toString(),
      ),
      GoRoute(
        path: '/settings/change-password',
        redirect: (context, state) =>
            state.uri.replace(path: AppRoutes.changePassword).toString(),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.appIntro,
        builder: (context, state) => BlocBuilder<SessionBloc, SessionState>(
          // Keep the current slide/CTA state while the root resolves the session.
          buildWhen: (_, current) => current is SessionAppIntroRequired,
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
          return BlocBuilder<SessionBloc, SessionState>(
            bloc: dependencies.sessionBloc,
            buildWhen: (_, current) =>
                current is SessionOnboardingRequired ||
                current is SessionOnboardingStatusFailure,
            builder: (context, sessionState) {
              final destination = sessionState is SessionOnboardingRequired
                  ? sessionState.destination
                  : sessionState is SessionOnboardingStatusFailure
                  ? AccountSetupDestination(
                      kind: AccountSetupDestinationKind.unsupported,
                      status: sessionState.status,
                      failure: sessionState.failure,
                    )
                  : _unsupportedOnboardingDestination();
              return SessionDestination(
                child: AccountSetupPage(
                  destination: destination,
                  isCompleting:
                      sessionState is SessionOnboardingRequired &&
                      sessionState.isCompleting,
                  onboardingRepository: dependencies.onboardingRepository,
                  goalSurveyRepository: dependencies.goalSurveyRepository,
                  placementTestRepository: dependencies.placementTestRepository,
                  audioPlaybackRepository: dependencies.audioPlaybackRepository,
                  audioRecordingRepository:
                      dependencies.audioRecordingRepository,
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
                  onRoadmapRetry: () => context.read<SessionBloc>().add(
                    const SessionRoadmapRetryRequested(),
                  ),
                ),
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
          child: _LoginRoute(
            canRecoverPassword: dependencies.forgotPasswordUseCase != null,
            initialEmail: state.extra is String ? state.extra! as String : '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) {
          return _authTransitionPage(
            state: state,
            motion: _AuthPageMotion.register,
            child: BlocProvider(
              create: (_) =>
                  RegisterBloc(register: dependencies.registerUseCase),
              child: Builder(
                builder: (context) => RegisterPage(
                  registerBloc: context.read<RegisterBloc>(),
                  onAuthenticated: (session) => context.read<SessionBloc>().add(
                    SessionAuthenticatedDetected(
                      session.user,
                      snapshot: session.tokenPair.snapshot,
                    ),
                  ),
                  onLoginPressed: () =>
                      _switchAuthRoute(context, AppRoutes.login),
                ),
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        redirect: (_, state) =>
            dependencies.forgotPasswordUseCase == null ? AppRoutes.login : null,
        pageBuilder: (context, state) => _authTransitionPage(
          state: state,
          motion: _AuthPageMotion.register,
          child: BlocProvider(
            create: (_) =>
                ForgotPasswordCubit(dependencies.forgotPasswordUseCase!),
            child: ForgotPasswordPage(
              initialEmail: state.extra is String ? state.extra! as String : '',
              onResetComplete: (email) {
                if (context.canPop()) {
                  context.pop(email);
                } else {
                  context.go(AppRoutes.login, extra: email);
                }
              },
              onLoginPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.login);
                }
              },
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.premium,
        builder: (context, state) =>
            PremiumPage(cubit: dependencies.billingCubit),
      ),
      GoRoute(
        path: finalAssessmentPath,
        redirect: (context, state) =>
            context.read<FinalAssessmentCubit?>() == null
            ? AppRoutes.roadmap
            : null,
        builder: (context, state) => const FinalAssessmentPage(),
        routes: [
          GoRoute(
            path: 'session',
            builder: (context, state) => FinalAssessmentSessionPage(
              allowStart: state.extra == true,
              playback: dependencies.audioPlaybackRepository,
              recording: dependencies.audioRecordingRepository,
            ),
          ),
          GoRoute(
            path: 'report/:id',
            redirect: (context, state) =>
                (int.tryParse(state.pathParameters['id'] ?? '') ?? 0) <= 0
                ? finalAssessmentPath
                : null,
            builder: (context, state) => FinalAssessmentReportPage(
              id: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      StatefulShellRoute(
        navigatorContainerBuilder: (context, shell, children) =>
            AppBranchTransition(
              currentIndex: shell.currentIndex,
              children: children,
            ),
        builder: (context, state, navigationShell) {
          return AppShell(
            navigationShell: navigationShell,
            // Root overlays must not resize the shell they cover.
            showNavigation: AppRoutes.tabRootPaths.contains(
              navigationShell
                  .shellRouteContext
                  .match
                  .matches
                  .last
                  .matchedLocation,
            ),
            onBranchChanging: dependencies.stopActivePlayback,
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            observers: [RouteObserver<ModalRoute<dynamic>>()],
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => SessionDestination(
                  child: VocabularyEntry(
                    builder: (repo) => HomePage(
                      repository: repo,
                      progressRepository: getIt<LearningProgressRepository>(),
                      showCoursesPromo: getIt
                          .isRegistered<ClassroomRepository>(),
                    ),
                  ),
                ),
              ),
              // Keep plan entries in the shell with their learning destinations;
              // pushing back into a shell from a root overlay duplicates its key.
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => SessionDestination(
                  child: NotificationPage(
                    cubit: context.read<NotificationCubit>(),
                    assignmentRepository: getIt<MinigameRepository>(),
                  ),
                ),
              ),
              GoRoute(
                path: AppRoutes.todayPlan,
                builder: (context, state) => SessionDestination(
                  child: TodayPlanPage(
                    cubit: context.read<TodayPlanCubit>(),
                    assignmentRepository: getIt<MinigameRepository>(),
                    logger: getIt.isRegistered<AppLogger>()
                        ? getIt<AppLogger>()
                        : const NoopAppLogger(),
                  ),
                ),
              ),
              // Keep the Tutor in the shell so source links can push a
              // learning route and return to the same conversation on Back.
              ...tutorRoutes(),
            ],
          ),
          StatefulShellBranch(
            observers: [RouteObserver<ModalRoute<dynamic>>()],
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.roadmap,
                builder: (context, state) =>
                    BlocBuilder<SessionBloc, SessionState>(
                      bloc: dependencies.sessionBloc,
                      builder: (context, session) =>
                          session is SessionAuthenticated
                          ? RoadmapPage(
                              key: ValueKey((
                                session.user.id,
                                state.uri.queryParameters['version'],
                              )),
                              repository: dependencies.onboardingRepository,
                            )
                          : const SizedBox.shrink(),
                    ),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => RoadmapHistoryPage(
                      repository: getIt<RoadmapHistoryRepository>(),
                    ),
                    routes: [
                      GoRoute(
                        path: ':version',
                        builder: (context, state) {
                          final version = int.tryParse(
                            state.pathParameters['version'] ?? '',
                          );
                          return version == null || version <= 0
                              ? const NotFoundPage()
                              : RoadmapHistoryPage(
                                  repository: getIt<RoadmapHistoryRepository>(),
                                  version: version,
                                );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: AppRoutes.practice,
            observers: [RouteObserver<ModalRoute<dynamic>>()],
            routes: <RouteBase>[
              ...classroomRoutes(),
              ...chatRoutes(),
              // Results push Tutor and Tutor can link back to exercises.
              // Keep both inside this shell to avoid pushing a second shell.
              ...exerciseRoutes(),
              GoRoute(
                path: AppRoutes.practice,
                builder: (context, state) => const PracticePage(),
                routes: [
                  _pronunciationRoutes(dependencies),
                  GoRoute(
                    path: 'speaking',
                    builder: (context, state) => SpeakingEntry(
                      dependencies: dependencies,
                      customScenario:
                          state.uri.queryParameters['custom'] == 'true',
                      initialMine: state.uri.queryParameters['tab'] == 'mine',
                      initialScenarioId: int.tryParse(
                        state.uri.queryParameters['scenarioId'] ?? '',
                      ),
                      courseId: int.tryParse(
                        state.uri.queryParameters['courseId'] ?? '',
                      ),
                      assignmentId: int.tryParse(
                        state.uri.queryParameters['assignmentId'] ?? '',
                      ),
                      assignmentCreatedAt: DateTime.tryParse(
                        state.uri.queryParameters['createdAt'] ?? '',
                      ),
                      assignmentSubmitted:
                          state.uri.queryParameters['assignmentStatus'] ==
                          'GRADED',
                    ),
                    routes: [
                      GoRoute(
                        path: 'scenarios',
                        redirect: (context, state) =>
                            state.uri.path == AppRoutes.speakingScenarios
                            ? '${AppRoutes.speaking}?tab=mine'
                            : null,
                        routes: [
                          GoRoute(
                            path: 'new',
                            builder: (context, state) => CustomScenariosEntry(
                              builder: (repo) => ScenarioEditorPage(
                                repository: repo,
                                profileRepository:
                                    getIt<AdaptiveLearningRepository>(),
                              ),
                            ),
                          ),
                          GoRoute(
                            path: ':id',
                            builder: (context, state) => CustomScenariosEntry(
                              builder: (repo) => CustomScenarioDetailPage(
                                repository: repo,
                                id:
                                    int.tryParse(
                                      state.pathParameters['id'] ?? '',
                                    ) ??
                                    0,
                              ),
                            ),
                            routes: [
                              GoRoute(
                                path: 'edit',
                                builder: (context, state) =>
                                    CustomScenariosEntry(
                                      builder: (repo) => ScenarioEditorPage(
                                        repository: repo,
                                        profileRepository:
                                            getIt<AdaptiveLearningRepository>(),
                                        id:
                                            int.tryParse(
                                              state.pathParameters['id'] ?? '',
                                            ) ??
                                            0,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'history',
                        builder: (context, state) => SpeakingReportsEntry(
                          builder: (repository) =>
                              SpeakingHistoryPage(repository: repository),
                        ),
                        routes: [
                          GoRoute(
                            path: ':sessionId',
                            builder: (context, state) => SpeakingReportsEntry(
                              builder: (repository) => SpeakingReportPage(
                                repository: repository,
                                sessionId:
                                    int.tryParse(
                                      state.pathParameters['sessionId'] ?? '',
                                    ) ??
                                    0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'reports/:sessionId',
                        builder: (context, state) => SpeakingReportsEntry(
                          builder: (repository) => SpeakingReportPage(
                            repository: repository,
                            sessionId:
                                int.tryParse(
                                  state.pathParameters['sessionId'] ?? '',
                                ) ??
                                0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.learning,
                builder: (context, state) => VocabularyEntry(
                  builder: (repo) => Scaffold(
                    appBar: nexLingoAppBar(
                      context,
                      title: Text(context.l10n.vocabTitle),
                      leading: BackButton(
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.practice),
                      ),
                    ),
                    body: VocabularyHomePage(repository: repo),
                  ),
                ),
                routes: vocabularyRoutes(dependencies),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [RouteObserver<ModalRoute<dynamic>>()],
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const _ProgressRoute(),
                routes: [
                  for (final view in [
                    ProgressView.activity,
                    ProgressView.skills,
                    ProgressView.milestones,
                  ])
                    GoRoute(
                      path: view.name,
                      builder: (context, state) => _ProgressRoute(
                        view: view,
                        seed: state.extra is ProgressSummarySeed
                            ? state.extra! as ProgressSummarySeed
                            : null,
                      ),
                    ),
                  GoRoute(
                    path: 'vocabulary',
                    builder: (context, state) => VocabularyEntry(
                      builder: (repo) =>
                          VocabularyProgressPage(repository: repo),
                    ),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => VocabularyEntry(
                      builder: (_) => RoundHistoryPage(
                        repository: getIt<MinigameRepository>(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'pronunciation',
                    builder: (context, state) => const IpaMasteryScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [RouteObserver<ModalRoute<dynamic>>()],
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) =>
                    BlocBuilder<SessionBloc, SessionState>(
                      bloc: dependencies.sessionBloc,
                      builder: (context, session) => ProfilePage(
                        key: ValueKey(
                          session is SessionAuthenticated
                              ? session.user.id
                              : null,
                        ),
                        repository: dependencies.profileRepository,
                        learningRepository: getIt<LearningProgressRepository>(),
                        onPlacementRequired: () {
                          if (dependencies.sessionBloc.state
                              case SessionAuthenticated(:final user)) {
                            dependencies.sessionBloc.add(
                              SessionAuthenticatedDetected(user),
                            );
                          }
                        },
                      ),
                    ),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => SettingsPage(
                      onChangePasswordPressed: () =>
                          context.push<bool>(AppRoutes.changePassword),
                    ),
                    routes: [
                      GoRoute(
                        path: 'appearance',
                        builder: (context, state) =>
                            const SettingsPreferencePage(
                              preference: SettingsPreference.appearance,
                            ),
                      ),
                      GoRoute(
                        path: 'language',
                        builder: (context, state) =>
                            const SettingsPreferencePage(
                              preference: SettingsPreference.language,
                            ),
                      ),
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

Future<Result<void>> Function(int resultRefId)? _assignmentResultCallback(
  GoRouterState state,
) {
  final courseId = int.tryParse(state.uri.queryParameters['courseId'] ?? '');
  final assignmentId = int.tryParse(
    state.uri.queryParameters['assignmentId'] ?? '',
  );
  if (courseId == null ||
      assignmentId == null ||
      courseId <= 0 ||
      assignmentId <= 0 ||
      state.uri.queryParameters['assignmentStatus'] == 'GRADED') {
    return null;
  }
  return (resultRefId) async =>
      (await getIt<MinigameRepository>().submitAssignment(
        courseId,
        assignmentId,
        resultRefId,
      )).fold(
        onSuccess: (_) => const Result.success(null),
        onFailure: Result.failure,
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
      location == AppRoutes.login ||
      location == AppRoutes.register ||
      location == AppRoutes.forgotPassword;
  final isSplash = location == AppRoutes.splash;
  final isIntro = location == AppRoutes.appIntro;
  final isOnboarding = location == AppRoutes.onboarding;

  return switch (sessionState) {
    SessionInitial() ||
    SessionRestorationFailure() => isSplash ? null : AppRoutes.splash,
    SessionRestoring() => isIntro || isSplash ? null : AppRoutes.splash,
    SessionOnboardingResolving() =>
      isAuthRoute || isIntro || isSplash ? null : AppRoutes.splash,
    SessionAppIntroRequired() => isIntro ? null : AppRoutes.appIntro,
    SessionOnboardingRequired() || SessionOnboardingStatusFailure() =>
      isOnboarding ? null : AppRoutes.onboarding,
    SessionUnauthenticated() => isAuthRoute ? null : AppRoutes.login,
    SessionExpired() => isAuthRoute ? null : AppRoutes.login,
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
      child: Scaffold(
        body: Center(
          child: BlocBuilder<SessionBloc, SessionState>(
            builder: (context, state) => state is SessionRestorationFailure
                ? SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const NexLingoWordmark(),
                          const SizedBox(height: AppSpacing.space4),
                          TextButton.icon(
                            onPressed: () => context.read<SessionBloc>().add(
                              const SessionRestorationRequested(),
                            ),
                            icon: const Icon(Icons.refresh),
                            label: Text(context.l10n.onboardingRetry),
                          ),
                          TextButton.icon(
                            onPressed: () => showLogoutConfirmation(context),
                            icon: const Icon(Icons.logout),
                            label: Text(context.l10n.logoutButton),
                          ),
                        ],
                      ),
                    ),
                  )
                : Image.asset(
                    'assets/logo/generated/nexlingo_splash_logo.png',
                    width: 88,
                    height: 88,
                    excludeFromSemantics: true,
                  ),
          ),
        ),
      ),
    );
  }
}

GoRoute _pronunciationRoutes(AppDependencies dependencies) => GoRoute(
  path: 'pronunciation',
  builder: (context, state) => const PronunciationHomeScreen(),
  routes: <RouteBase>[
    GoRoute(
      path: 'assignment/:exampleWordId',
      builder: (context, state) {
        final exampleId = _parsePositiveInt(
          state.pathParameters['exampleWordId'],
        );
        if (exampleId == null) return const NotFoundPage();
        return VocabularyEntry(
          builder: (_) => IpaAssignmentEntry(
            resolve: ResolveAssignedExample(
              getIt<PronunciationLearningRepository>(),
            ),
            exampleId: exampleId,
            builder: (phonemeId) => FocusedLearningSurface(
              child: IpaPracticeScreen(
                phonemeId: phonemeId,
                exampleWordId: exampleId,
                onAssignmentResult: _assignmentResultCallback(state),
                recordingRepository: dependencies.audioRecordingRepository,
                playbackRepository: dependencies.audioPlaybackRepository,
              ),
            ),
          ),
        );
      },
    ),
    GoRoute(
      path: 'ipa',
      builder: (context, state) => const IpaLibraryScreen(),
      routes: <RouteBase>[
        GoRoute(
          path: ':phonemeId',
          builder: (context, state) => IpaDetailScreen(
            phonemeId: _parsePositiveInt(state.pathParameters['phonemeId']),
            assignmentCourseId: int.tryParse(
              state.uri.queryParameters['courseId'] ?? '',
            ),
            assignmentId: int.tryParse(
              state.uri.queryParameters['assignmentId'] ?? '',
            ),
            assignmentStatus: state.uri.queryParameters['assignmentStatus'],
            audioPlaybackRepository: dependencies.audioPlaybackRepository,
          ),
          routes: <RouteBase>[
            GoRoute(
              path: 'history',
              builder: (context, state) => IpaHistoryScreen(
                phonemeId: _parsePositiveInt(state.pathParameters['phonemeId']),
                initialExampleWordId: _parsePositiveInt(
                  state.uri.queryParameters['exampleWordId'],
                ),
                audioPlaybackRepository: dependencies.audioPlaybackRepository,
              ),
              routes: <RouteBase>[
                GoRoute(
                  path: ':practiceId',
                  builder: (context, state) => IpaHistoryDetailScreen(
                    phonemeId: _parsePositiveInt(
                      state.pathParameters['phonemeId'],
                    ),
                    practiceId: _parsePositiveInt(
                      state.pathParameters['practiceId'],
                    ),
                    audioPlaybackRepository:
                        dependencies.audioPlaybackRepository,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'examples/:exampleWordId/practice',
              builder: (context, state) => FocusedLearningSurface(
                child: IpaPracticeScreen(
                  phonemeId: _parsePositiveInt(
                    state.pathParameters['phonemeId'],
                  ),
                  exampleWordId: _parsePositiveInt(
                    state.pathParameters['exampleWordId'],
                  ),
                  onAssignmentResult: _assignmentResultCallback(state),
                  recordingRepository: dependencies.audioRecordingRepository,
                  playbackRepository: dependencies.audioPlaybackRepository,
                ),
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
      builder: (context, state) => const _UnsupportedPronunciationRoutePage(),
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
      builder: (context, state) => const _UnsupportedPronunciationRoutePage(),
    ),
  ],
);

final class _UnsupportedPronunciationRoutePage extends StatelessWidget {
  const _UnsupportedPronunciationRoutePage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: nexLingoAppBar(context, title: Text(l10n.pronunciationTitle)),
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

final class _ProgressRoute extends StatelessWidget {
  const _ProgressRoute({this.view = ProgressView.overview, this.seed});
  final ProgressView view;
  final ProgressSummarySeed? seed;

  @override
  Widget build(
    BuildContext context,
  ) => BlocSelector<SessionBloc, SessionState, String?>(
    selector: (session) =>
        session is SessionAuthenticated ? session.user.id : null,
    builder: (context, account) => account == null
        ? const SizedBox.shrink()
        : ProgressPage(
            key: ValueKey('progress-$account-${view.name}'),
            view: view,
            accountId: account,
            initialSummary: seed?.accountId == account ? seed?.summary : null,
            initialProfile: seed?.accountId == account ? seed?.profile : null,
            initialHistory: seed?.accountId == account ? seed?.history : null,
            repository: getIt<LearningProgressRepository>(),
            onPlacementRequired: () {
              final session = context.read<SessionBloc>();
              if (session.state case SessionAuthenticated(:final user)) {
                session.add(SessionAuthenticatedDetected(user));
              }
            },
          ),
  );
}

final class _LoginRoute extends StatefulWidget {
  const _LoginRoute({required this.canRecoverPassword, this.initialEmail = ''});
  final bool canRecoverPassword;
  final String initialEmail;
  @override
  State<_LoginRoute> createState() => _LoginRouteState();
}

final class _LoginRouteState extends State<_LoginRoute> {
  late String _email = widget.initialEmail;
  @override
  Widget build(BuildContext context) => LoginPage(
    loginBloc: context.read<LoginBloc>(),
    initialEmail: _email,
    onRegisterPressed: () => _switchAuthRoute(context, AppRoutes.register),
    onForgotPasswordPressed: widget.canRecoverPassword
        ? (email) async {
            final recovered = await context.push<String>(
              AppRoutes.forgotPassword,
              extra: email,
            );
            if (mounted && recovered != null) {
              setState(() => _email = recovered);
            }
          }
        : null,
  );
}

final class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: nexLingoAppBar(context, title: Text(l10n.notFoundTitle)),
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
