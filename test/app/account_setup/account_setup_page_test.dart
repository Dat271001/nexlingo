import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_page.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../../helpers/fakes/fake_placement_test_repository.dart';
import '../router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final (width, scale, language) in [
    (390.0, 1.0, 'vi'),
    (320.0, 1.6, 'vi'),
    (740.0, 1.6, 'en'),
  ]) {
    testWidgets(
      'roadmap generation fetch and review keep one frame $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, width == 740 ? 390 : 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final pending = Completer<Result<OnboardingRoadmap>>();
        final repository = FakeOnboardingRepository(
          roadmapLoader: () => pending.future,
        );
        final capture = GlobalKey();
        await tester.pumpAccountSetup(
          repository,
          destination: AccountSetupDestination(
            kind: AccountSetupDestinationKind.roadmapWaiting,
            status: _status(nextStep: 'ROADMAP_GENERATING'),
          ),
          capture: capture,
          scale: scale,
          language: language,
        );
        final header = find.byKey(const Key('onboardingRoadmapHeader'));
        final button = find.byKey(const Key('roadmapContinueButton'));
        final headerRect = tester.getRect(header);
        final buttonRect = tester.getRect(button);
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
        expect(
          find.byKey(const Key('onboardingRoadmapProgress')),
          findsOneWidget,
        );
        await captureNavigation(tester, capture, 'roadmap-generating-$width');

        await tester.pumpAccountSetup(
          repository,
          destination: AccountSetupDestination(
            kind: AccountSetupDestinationKind.settings,
            status: _status(settingsCompleted: false),
          ),
          capture: capture,
          scale: scale,
          language: language,
        );
        expect(find.byKey(const Key('roadmapLoading')), findsOneWidget);
        expect(tester.getRect(header), headerRect);
        expect(tester.getRect(button), buttonRect);
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
        pending.complete(
          const Result.success(
            OnboardingRoadmap(cefrLevel: 'A2', totalWeeks: 8),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(header), headerRect);
        expect(tester.getRect(button), buttonRect);
        expect(find.byKey(const Key('roadmapLoading')), findsNothing);
        expect(find.text('A2'), findsOneWidget);
        expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
        expect(repository.roadmapCallCount, 1);
        final context = tester.element(header);
        expect(
          find.text(AppLocalizations.of(context).setupRoadmapNext),
          findsNothing,
        );
        await captureNavigation(tester, capture, 'roadmap-loaded-$width');
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('settingsSubmitButton')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  for (final (width, scale, dark) in [
    (320.0, 1.6, false),
    (390.0, 1.0, false),
    (430.0, 1.0, true),
    (720.0, 1.6, false),
  ]) {
    testWidgets('ready is readable and actionable $width/$scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final capture = GlobalKey();
      await tester.pumpAccountSetup(
        FakeOnboardingRepository(),
        destination: AccountSetupDestination(
          kind: AccountSetupDestinationKind.completionPending,
          status: _status(
            nextStep: 'COMPLETE',
            dailyGoalXp: 20,
            cefrLevel: 'A2',
          ),
        ),
        capture: capture,
        scale: scale,
        dark: dark,
        language: 'vi',
      );
      expect(
        find.byKey(const Key('accountSetupStartLearningButton')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, capture, 'setup-ready-$width');
      expect(find.text('XP mỗi ngày'), findsOneWidget);
      final l = AppLocalizations.of(
        tester.element(find.byKey(const Key('accountSetupCongratulations'))),
      );
      expect(find.text(l.onboardingFinishBody), findsNothing);
    });
  }

  for (final kind in [
    AccountSetupDestinationKind.roadmapWaiting,
    AccountSetupDestinationKind.completionPending,
  ]) {
    testWidgets('Back never reopens committed steps from $kind', (
      tester,
    ) async {
      final repository = FakeOnboardingRepository();
      final placement = FakePlacementTestRepository();
      await tester.pumpAccountSetup(
        repository,
        placement: placement,
        destination: AccountSetupDestination(
          kind: kind,
          status: _status(
            nextStep: kind == AccountSetupDestinationKind.roadmapWaiting
                ? 'ROADMAP_GENERATING'
                : 'COMPLETE',
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.binding.handlePopRoute();
        await tester.pump();
      }
      expect(find.byKey(const Key('placementCefrLevelText')), findsNothing);
      expect(find.byKey(const Key('settingsSubmitButton')), findsNothing);
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(
        find.byKey(
          Key(
            kind == AccountSetupDestinationKind.roadmapWaiting
                ? 'onboardingRoadmapProgress'
                : 'accountSetupCongratulations',
          ),
        ),
        findsOneWidget,
      );
      expect(repository.settingsCallCount, 0);
      expect(repository.completeCallCount, 0);
      expect(placement.resultCallCount, 0);
      expect(placement.startCallCount, 0);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'unknown setup destination opens the safe hub without a technical sync page',
    (tester) async {
      final repository = FakeOnboardingRepository();
      await tester.pumpAccountSetup(
        repository,
        destination: AccountSetupDestination(
          kind: AccountSetupDestinationKind.unsupported,
          status: _status(
            placementTestCompleted: false,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'UNKNOWN_STEP',
          ),
          failure: const AppFailure(
            code: AppErrorCode.parsing,
            message: 'Unsupported onboarding next step',
          ),
        ),
      );

      expect(find.byKey(const Key('onboardingHubCheckAgain')), findsOneWidget);
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      expect(find.textContaining('UNKNOWN_STEP'), findsNothing);
      expect(find.textContaining('Unsupported onboarding'), findsNothing);
      expect(find.byKey(const Key('onboardingRecoveryBack')), findsNothing);
      expect(find.byKey(const Key('onboardingRecoveryHub')), findsOneWidget);
      expect(find.byKey(const Key('onboardingHubCheckAgain')), findsOneWidget);
      expect(repository.completeCallCount, 0);
    },
  );

  testWidgets(
    'COMPLETE renders final review without automatically completing or entering Home',
    (tester) async {
      var acknowledgementCount = 0;
      final repository = FakeOnboardingRepository();

      await tester.pumpAccountSetup(
        repository,
        destination: AccountSetupDestination(
          kind: AccountSetupDestinationKind.completionPending,
          status: _status(nextStep: 'COMPLETE'),
        ),
        onCompleted: () => acknowledgementCount += 1,
      );

      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsOneWidget,
      );
      expect(find.byType(HomePage), findsNothing);
      expect(acknowledgementCount, 0);
      expect(repository.completeCallCount, 0);
    },
  );

  testWidgets('Finish CTA delegates explicit completion to SessionBloc', (
    tester,
  ) async {
    var acknowledgementCount = 0;
    final repository = FakeOnboardingRepository();

    await tester.pumpAccountSetup(
      repository,
      destination: AccountSetupDestination(
        kind: AccountSetupDestinationKind.completionPending,
        status: _status(nextStep: 'COMPLETE'),
      ),
      onCompleted: () => acknowledgementCount += 1,
    );

    await tester.tap(find.byKey(const Key('accountSetupStartLearningButton')));
    await tester.pump();

    expect(acknowledgementCount, 1);
    expect(repository.completeCallCount, 0);
  });

  testWidgets(
    'goal survey destination renders feature-owned GoalSurveyView instead of legacy text fields',
    (tester) async {
      final repository = FakeOnboardingRepository();

      await tester.pumpAccountSetup(
        repository,
        destination: AccountSetupDestination(
          kind: AccountSetupDestinationKind.goalSurvey,
          status: _status(
            placementTestCompleted: true,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'GOAL_SURVEY',
          ),
        ),
      );

      expect(find.byKey(const Key('goalSurveyView')), findsOneWidget);
      expect(find.byKey(const Key('goalLearningPurposeField')), findsNothing);
      expect(find.byKey(const Key('goalFocusSkillsField')), findsNothing);
    },
  );

  testWidgets('Goal choices survive Back and failed status recheck', (
    tester,
  ) async {
    final repository = FakeOnboardingRepository();
    final destination = AccountSetupDestination(
      kind: AccountSetupDestinationKind.goalSurvey,
      status: _status(goalSurveyCompleted: false, nextStep: 'GOAL_SURVEY'),
    );
    var checks = 0;
    await tester.pumpAccountSetup(
      repository,
      destination: destination,
      onRetry: () => checks++,
    );
    await tester.tap(find.byKey(const Key('onboardingGetStarted')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('goalSurveyOption-learningPurpose-work')),
    );
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboardingRecoveryHub')), findsNothing);
    expect(find.byKey(const Key('onboardingGetStarted')), findsOneWidget);
    expect(checks, 0);
    await tester.pumpAccountSetup(
      repository,
      destination: destination.withActivity(
        failure: const AppFailure(
          code: AppErrorCode.timeout,
          message: 'private status diagnostic',
        ),
      ),
    );
    expect(find.byKey(const Key('onboardingRecoveryHub')), findsNothing);
    await tester.tap(find.byKey(const Key('onboardingGetStarted')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-work')),
      findsOneWidget,
    );
    expect(find.text('private status diagnostic'), findsNothing);
    expect(repository.completeCallCount, 0);
  });
}

extension on WidgetTester {
  Future<void> pumpAccountSetup(
    FakeOnboardingRepository repository, {
    required AccountSetupDestination destination,
    VoidCallback? onRetry,
    VoidCallback? onCompleted,
    FakePlacementTestRepository? placement,
    GlobalKey? capture,
    double scale = 1,
    String language = 'en',
    bool dark = false,
  }) async {
    final sessionBloc = SessionBloc(
      appPreferences: FakeAppPreferences(),
      restoreSession: RestoreSessionUseCase(
        FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
          logoutResult: const Result<void>.success(null),
        ),
      ),
      deleteAccount: DeleteAccountUseCase(FakeAuthenticationRepository()),
      logout: LogoutUseCase(
        FakeAuthenticationRepository(
          logoutResult: const Result<void>.success(null),
        ),
      ),
      accountSetupResolver: AccountSetupResolver(
        repository: repository,
        cache: _MemoryAccountSetupCache(),
      ),
      sessionExpirationNotifier: SessionExpirationNotifier(),
    );
    addTearDown(sessionBloc.close);

    await pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: sessionBloc,
        child: MaterialApp(
          builder: (context, child) => RepaintBoundary(
            key: capture,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(scale),
              ),
              child: child!,
            ),
          ),
          locale: Locale(language),
          theme: navigationCaptureTheme(
            dark ? AppTheme.dark() : AppTheme.light(),
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AccountSetupPage(
            destination: destination,
            onboardingRepository: repository,
            goalSurveyRepository: const _StubGoalSurveyRepository(),
            placementTestRepository: placement ?? FakePlacementTestRepository(),
            audioPlaybackRepository: const _StubAudioPlaybackRepository(),
            audioRecordingRepository: const _StubAudioRecordingRepository(),
            onRetry: onRetry ?? () {},
            onCompleted: onCompleted ?? () {},
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }
}

OnboardingStatus _status({
  bool placementTestCompleted = true,
  bool goalSurveyCompleted = true,
  bool settingsCompleted = true,
  bool onboardingCompleted = false,
  String nextStep = 'SETTINGS',
  int? dailyGoalXp,
  String? cefrLevel,
}) {
  return OnboardingStatus(
    placementTestCompleted: placementTestCompleted,
    goalSurveyCompleted: goalSurveyCompleted,
    settingsCompleted: settingsCompleted,
    onboardingCompleted: onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: 0,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: cefrLevel,
    dailyGoalXp: dailyGoalXp,
    roadmapGenerated: false,
  );
}

final class _MemoryAccountSetupCache implements AccountSetupCache {
  final Map<String, AccountSetupSnapshot> snapshots =
      <String, AccountSetupSnapshot>{};

  @override
  Future<void> clear(String accountKey) async {
    snapshots.remove(accountKey);
  }

  @override
  Future<void> markCompletionAcknowledged(String accountKey) async {
    final current = snapshots[accountKey];
    if (current == null) return;
    snapshots[accountKey] = AccountSetupSnapshot(
      backendOnboardingCompleted: current.backendOnboardingCompleted,
      placementCompleted: current.placementCompleted,
      goalCompleted: current.goalCompleted,
      settingsCompleted: current.settingsCompleted,
      completionAcknowledged: true,
      cachedAt: current.cachedAt,
    );
  }

  @override
  Future<AccountSetupSnapshot?> read(String accountKey) async {
    return snapshots[accountKey];
  }

  @override
  Future<void> write(String accountKey, AccountSetupSnapshot snapshot) async {
    snapshots[accountKey] = snapshot;
  }
}

final class _StubAudioPlaybackRepository implements AudioPlaybackRepository {
  const _StubAudioPlaybackRepository();

  @override
  Stream<PlaybackState> get playbackState =>
      const Stream<PlaybackState>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}

final class _StubAudioRecordingRepository implements AudioRecordingRepository {
  const _StubAudioRecordingRepository();

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> startRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    return Result<RecordedAudio>.success(
      RecordedAudio(
        filePath: 'recording.wav',
        duration: const Duration(seconds: 1),
        format: AudioFormat.standard(),
      ),
    );
  }
}

final class _StubGoalSurveyRepository implements GoalSurveyRepository {
  const _StubGoalSurveyRepository();

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    return const Result<void>.success(null);
  }
}
