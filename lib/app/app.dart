import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/authentication_flow.dart';
import 'package:nexlingo/app/billing_scope.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/notification_scope.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/app/seasonal_home_scope.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_state.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/adaptive_learning_scope.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_scope.dart';
import 'package:nexlingo/features/premium/presentation/billing_copy.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class NexlingoApp extends StatefulWidget {
  const NexlingoApp({
    required this.config,
    required this.dependencies,
    super.key,
  });

  final AppConfig config;
  final AppDependencies dependencies;

  @override
  State<NexlingoApp> createState() => _NexlingoAppState();
}

final class _NexlingoAppState extends State<NexlingoApp> {
  late final GoRouter _router;
  late final LoginBloc _loginBloc;

  @override
  void initState() {
    super.initState();
    _loginBloc = LoginBloc(
      login: widget.dependencies.loginUseCase,
      exchangeOAuthCode: widget.dependencies.exchangeOAuthCode,
      oauthBrowser: widget.dependencies.oauthBrowser,
    );
    _router = createAppRouter(widget.dependencies);
  }

  @override
  void dispose() {
    _router.dispose();
    unawaited(widget.dependencies.oauthBrowser?.dispose());
    unawaited(_loginBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget app = AuthenticationFlow(
      loginBloc: _loginBloc,
      sessionBloc: widget.dependencies.sessionBloc,
      oauthBrowser: widget.dependencies.oauthBrowser,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<SessionBloc>.value(
            value: widget.dependencies.sessionBloc,
          ),
          BlocProvider<ThemeCubit>.value(value: widget.dependencies.themeCubit),
          BlocProvider<LocaleCubit>.value(
            value: widget.dependencies.localeCubit,
          ),
        ],
        child: FinalAssessmentScope(
          repository: getIt.isRegistered<FinalAssessmentRepository>()
              ? getIt<FinalAssessmentRepository>()
              : null,
          onboarding: widget.dependencies.onboardingRepository,
          child: SeasonalHomeScope(
            child: AdaptiveLearningScope(
              repository: widget.dependencies.adaptiveLearningRepository,
              child: BlocBuilder<ThemeCubit, ThemeState>(
                builder: (context, themeState) {
                  return BlocBuilder<LocaleCubit, LocaleState>(
                    builder: (context, localeState) {
                      return MaterialApp.router(
                        scrollBehavior: const MaterialScrollBehavior().copyWith(
                          physics: const ClampingScrollPhysics(),
                          overscroll: false,
                        ),
                        title: 'Nexlingo',
                        debugShowCheckedModeBanner: false,
                        scaffoldMessengerKey:
                            AppNotification.scaffoldMessengerKey,
                        routerConfig: _router,
                        builder: (context, child) => AppNotificationHost(
                          child: widget.dependencies.billingCubit == null
                              ? child ?? const SizedBox()
                              : BillingFeedback(
                                  cubit: widget.dependencies.billingCubit!,
                                  child: child ?? const SizedBox(),
                                ),
                        ),
                        theme: AppTheme.light(),
                        darkTheme: AppTheme.dark(),
                        themeMode: themeState.themeMode,
                        locale: localeState.locale,
                        localizationsDelegates:
                            AppLocalizations.localizationsDelegates,
                        supportedLocales: AppLocalizations.supportedLocales,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    final repository = widget.dependencies.notificationRepository;
    if (widget.dependencies.billingCubit case final billing?) {
      app = BillingScope(
        session: widget.dependencies.sessionBloc,
        cubit: billing,
        child: app,
      );
    }
    final service = widget.dependencies.fcmService;
    if (getIt.isRegistered<ChatRepository>() &&
        getIt.isRegistered<ChatRealtime>()) {
      app = ChatScope(
        repository: getIt<ChatRepository>(),
        realtime: getIt<ChatRealtime>(),
        session: widget.dependencies.sessionBloc,
        fcm: service,
        billing: widget.dependencies.billingRepository,
        child: app,
      );
    }
    return repository == null || service == null
        ? app
        : NotificationScope(
            repository: repository,
            assignmentRepository: getIt<MinigameRepository>(),
            service: service,
            session: widget.dependencies.sessionBloc,
            router: _router,
            child: app,
          );
  }
}
