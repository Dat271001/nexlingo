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
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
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

void main() {
  testWidgets(
    'ambiguous placement destination shows recoverable evidence and no Start or Skip',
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
            nextStep: 'PLACEMENT_TEST',
          ),
          failure: const AppFailure(
            code: AppErrorCode.parsing,
            message: 'Ambiguous placement state',
          ),
        ),
      );

      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      expect(find.textContaining('PLACEMENT_TEST'), findsOneWidget);
    },
  );

  testWidgets(
    'completion pending renders Congratulations and does not enter Home until acknowledgement',
    (tester) async {
      var acknowledgementCount = 0;
      final repository = FakeOnboardingRepository();

      await tester.pumpAccountSetup(
        repository,
        destination: AccountSetupDestination(
          kind: AccountSetupDestinationKind.completionPending,
          status: _status(onboardingCompleted: true, nextStep: 'COMPLETED'),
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

  testWidgets(
    'Congratulations CTA delegates account setup acknowledgement to SessionBloc',
    (tester) async {
      var acknowledgementCount = 0;
      final repository = FakeOnboardingRepository();

      await tester.pumpAccountSetup(
        repository,
        destination: AccountSetupDestination(
          kind: AccountSetupDestinationKind.completionPending,
          status: _status(onboardingCompleted: true, nextStep: 'COMPLETED'),
        ),
        onCompleted: () => acknowledgementCount += 1,
      );

      await tester.tap(
        find.byKey(const Key('accountSetupStartLearningButton')),
      );
      await tester.pump();

      expect(acknowledgementCount, 1);
      expect(repository.completeCallCount, 0);
    },
  );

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
}

extension on WidgetTester {
  Future<void> pumpAccountSetup(
    FakeOnboardingRepository repository, {
    required AccountSetupDestination destination,
    VoidCallback? onRetry,
    VoidCallback? onCompleted,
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
      logout: LogoutUseCase(
        FakeAuthenticationRepository(
          logoutResult: const Result<void>.success(null),
        ),
      ),
      accountSetupResolver: AccountSetupResolver(
        repository: repository,
        cache: _MemoryAccountSetupCache(),
      ),
      accountSetupCache: _MemoryAccountSetupCache(),
      sessionExpirationNotifier: SessionExpirationNotifier(),
    );
    addTearDown(sessionBloc.close);

    await pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: sessionBloc,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AccountSetupPage(
            destination: destination,
            onboardingRepository: repository,
            goalSurveyRepository: const _StubGoalSurveyRepository(),
            placementTestRepository: FakePlacementTestRepository(),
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
    placementCefrLevel: null,
    dailyGoalXp: null,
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
