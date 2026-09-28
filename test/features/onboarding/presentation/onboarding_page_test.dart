import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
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
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_page.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  testWidgets(
    'shows placement intro without fetching status or starting placement',
    (tester) async {
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(),
      );
      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
      expect(repository.statusCalls, 0);
      expect(repository.startCalls, 0);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsNothing);
    },
  );

  testWidgets('starts placement exactly once when intro CTA is tapped', (
    tester,
  ) async {
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _question(),
      submitQuestion: _question(),
    );

    await tester.pumpOnboarding(
      repository,
      destination: _destination(OnboardingDestinationKind.placementIntro),
    );
    await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
    await tester.pumpAndSettle();

    expect(repository.startCalls, 1);
    expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
  });

  testWidgets(
    'placement intro back opens logout confirmation and cancel stays',
    (tester) async {
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(),
      );
      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('logoutCancelButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
    },
  );

  testWidgets('confirming placement intro logout delegates to SessionBloc', (
    tester,
  ) async {
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _question(),
      submitQuestion: _question(),
    );
    final fixture = await tester.pumpOnboarding(
      repository,
      destination: _destination(OnboardingDestinationKind.placementIntro),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logoutConfirmButton')));
    await tester.pumpAndSettle();

    expect(fixture.sessionBloc.state, isA<SessionUnauthenticated>());
  });

  testWidgets('unsupported destination renders a recoverable retry action', (
    tester,
  ) async {
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _question(),
      submitQuestion: _question(),
    );
    await tester.pumpOnboarding(
      repository,
      destination: OnboardingDestination(
        kind: OnboardingDestinationKind.unsupported,
        status: _placementStatus(),
        failure: const AppFailure(
          code: AppErrorCode.server,
          message: 'Unsupported onboarding evidence',
        ),
      ),
    );

    expect(find.text('Unsupported onboarding evidence'), findsNothing);
    expect(
      find.text(
        'Backend status: nextStep=PLACEMENT_TEST; placement completed=false; '
        'goal survey completed=false; settings completed=false; '
        'onboarding completed=false.',
      ),
      findsNothing,
    );
    expect(
      find.byKey(const Key('onboardingStatusRetryButton')),
      findsOneWidget,
    );
  });

  testWidgets(
    'renders placement question and advances to goal after backend result',
    (tester) async {
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(
          isCompleted: true,
          result: _placementResult(),
        ),
      );
      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();

      expect(find.text('English placement test'), findsOneWidget);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(find.text('went'), findsOneWidget);

      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      expect(
        find.text('Choose or enter an answer to continue.'),
        findsOneWidget,
      );
      expect(repository.submitCalls, 0);

      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 1);
      expect(find.text('Your placement result'), findsOneWidget);
      expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);

      await tester.tap(find.byKey(const Key('placementContinueToGoalButton')));
      await tester.pumpAndSettle();

      expect(find.text('Tell us your goal'), findsOneWidget);
      expect(find.byKey(const Key('goalLearningPurposeField')), findsOneWidget);
    },
  );

  testWidgets(
    'submit failure keeps placement question visible with retryable error',
    (tester) async {
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(),
        submitResult: const Result<PlacementQuestion>.failure(
          AppFailure(code: AppErrorCode.server, message: 'Submit failed'),
        ),
      );

      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(find.text('Submit failed'), findsOneWidget);
      expect(find.text('went'), findsOneWidget);
    },
  );

  testWidgets(
    'final placement completion failure keeps question visible with retryable error',
    (tester) async {
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(isCompleted: true),
        placementCompleteResult: const Result<PlacementResult>.failure(
          AppFailure(code: AppErrorCode.server, message: 'Completion failed'),
        ),
      );

      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(find.text('Completion failed'), findsOneWidget);
      expect(find.text('went'), findsOneWidget);
    },
  );

  testWidgets(
    'visible retry after final completion failure does not resubmit the answer',
    (tester) async {
      const failure = AppFailure(
        code: AppErrorCode.server,
        message: 'Completion failed',
      );
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(isCompleted: true),
        placementCompleteResults: <Result<PlacementResult>>[
          const Result<PlacementResult>.failure(failure),
          Result<PlacementResult>.success(_placementResult()),
        ],
      );

      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(find.text('Completion failed'), findsOneWidget);
      expect(repository.submitCalls, 1);
      expect(repository.placementCompleteCalls, 1);

      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 1);
      expect(repository.placementCompleteCalls, 2);
      expect(
        find.byKey(const Key('placementContinueToGoalButton')),
        findsOneWidget,
      );
    },
  );

  testWidgets('renders pronunciation recording controls and submits audio', (
    tester,
  ) async {
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _pronunciationQuestion(),
      submitQuestion: _question(isCompleted: true, result: _placementResult()),
    );
    final recordingRepository = _OnboardingPageRecordingRepository();
    await tester.pumpOnboarding(
      repository,
      destination: _destination(OnboardingDestinationKind.placementIntro),
      recordingRepository: recordingRepository,
    );
    await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('placementPronunciationWord')), findsOneWidget);
    expect(
      find.byKey(const Key('placementStartRecordingButton')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('placementSubmitAnswerButton')),
      findsOneWidget,
    );
    final placementBloc = tester
        .element(find.byKey(const Key('placementPronunciationWord')))
        .read<PlacementTestBloc>();

    await tester.tap(find.byKey(const Key('placementStartRecordingButton')));
    await tester.pumpAndSettle();
    expect(recordingRepository.startCalls, 1);
    expect(
      find.byKey(const Key('placementStopRecordingButton')),
      findsOneWidget,
    );

    final recordedState = expectLater(
      placementBloc.stream,
      emitsThrough(
        isA<PlacementTestState>().having(
          (state) => state.recordedAudio,
          'recorded audio',
          isNotNull,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('placementStopRecordingButton')));
    await recordedState;
    await tester.pumpAndSettle();
    expect(recordingRepository.stopCalls, 1);
    expect(
      find.byKey(const Key('placementRecordingReadyText')),
      findsOneWidget,
    );

    final submitButtonFinder = find.byKey(
      const Key('placementSubmitAnswerButton'),
    );
    await tester.ensureVisible(submitButtonFinder);
    expect(
      tester.widget<FilledButton>(submitButtonFinder).onPressed,
      isNotNull,
    );
    final resultState = expectLater(
      placementBloc.stream,
      emitsThrough(_hasPlacementStatus(PlacementTestStatus.result)),
    );
    await tester.tap(submitButtonFinder);
    await resultState;
    await tester.pumpAndSettle();

    expect(repository.submitCalls, 0);
    expect(repository.pronunciationSubmitCalls, 1);
    expect(recordingRepository.deletedPaths, <String>['placement.wav']);
    expect(find.text('Your placement result'), findsOneWidget);
  });

  testWidgets('plays backend audio for listening placement questions', (
    tester,
  ) async {
    final playbackRepository = _OnboardingPagePlaybackRepository();
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _listeningQuestion(),
      submitQuestion: _question(),
    );
    await tester.pumpOnboarding(
      repository,
      destination: _destination(OnboardingDestinationKind.placementIntro),
      playbackRepository: playbackRepository,
    );
    await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
    await tester.pumpAndSettle();

    final playButtonFinder = find.byKey(
      const Key('placementPlayListeningAudioButton'),
    );
    expect(playButtonFinder, findsOneWidget);

    await tester.tap(playButtonFinder);
    await tester.pumpAndSettle();

    expect(playbackRepository.playedUrls, <String>[
      'https://cdn.example.com/listening.mp3',
    ]);
  });

  testWidgets(
    'placement question remains reachable on narrow large-text layout',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = _OnboardingPageRepository(
        status: _placementStatus(),
        startQuestion: _question(),
        submitQuestion: _question(),
      );

      await tester.pumpOnboarding(
        repository,
        destination: _destination(OnboardingDestinationKind.placementIntro),
        textScaler: const TextScaler.linear(1.6),
      );
      final startButtonFinder = find.byKey(
        const Key('placementStartSurveyButton'),
      );
      await tester.ensureVisible(startButtonFinder);
      await tester.tap(startButtonFinder);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('placementSubmitAnswerButton')),
      );
      expect(
        find.byKey(const Key('placementSubmitAnswerButton')),
        findsOneWidget,
      );
    },
  );

  testWidgets('saves goal and settings through backend repository', (
    tester,
  ) async {
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _question(),
      submitQuestion: _question(),
    );
    await tester.pumpOnboarding(
      repository,
      destination: _destination(OnboardingDestinationKind.goalSurvey),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('goalSurveySubmitButton')));
    await tester.tap(find.byKey(const Key('goalSurveySubmitButton')));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsWidgets);
    expect(repository.goalSurveyCalls, 0);

    await tester.enterText(
      find.byKey(const Key('goalLearningPurposeField')),
      'Work communication',
    );
    await tester.enterText(
      find.byKey(const Key('goalFocusSkillsField')),
      'speaking, listening',
    );
    await tester.enterText(
      find.byKey(const Key('goalEnvironmentField')),
      'mobile commute',
    );
    await tester.enterText(
      find.byKey(const Key('goalExperienceField')),
      'beginner classes',
    );
    await tester.ensureVisible(find.byKey(const Key('goalSurveySubmitButton')));
    await tester.tap(find.byKey(const Key('goalSurveySubmitButton')));
    await tester.pumpAndSettle();

    expect(repository.goalSurveyCalls, 1);
    expect(find.text('Choose a daily goal'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dailyGoalChip-30')));
    await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
    await tester.tap(find.byKey(const Key('settingsSubmitButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.settingsCalls, 1);
    expect(repository.lastDailyGoalXp, 30);
    expect(repository.completeCalls, 1);
  });

  testWidgets('shows settings error when onboarding completion fails', (
    tester,
  ) async {
    final repository = _OnboardingPageRepository(
      status: _placementStatus(),
      startQuestion: _question(),
      submitQuestion: _question(),
      completeResult: const Result<void>.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Could not complete onboarding',
        ),
      ),
    );
    await tester.pumpOnboarding(
      repository,
      destination: _destination(OnboardingDestinationKind.goalSurvey),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('goalLearningPurposeField')),
      'Work communication',
    );
    await tester.enterText(
      find.byKey(const Key('goalFocusSkillsField')),
      'speaking',
    );
    await tester.enterText(
      find.byKey(const Key('goalEnvironmentField')),
      'mobile',
    );
    await tester.enterText(
      find.byKey(const Key('goalExperienceField')),
      'beginner',
    );
    await tester.ensureVisible(find.byKey(const Key('goalSurveySubmitButton')));
    await tester.tap(find.byKey(const Key('goalSurveySubmitButton')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
    await tester.tap(find.byKey(const Key('settingsSubmitButton')));
    await tester.pumpAndSettle();

    expect(repository.completeCalls, 1);
    expect(find.text('Choose a daily goal'), findsOneWidget);
    expect(find.text('Could not complete onboarding'), findsOneWidget);
  });
}

Matcher _hasPlacementStatus(PlacementTestStatus status) {
  return isA<PlacementTestState>().having(
    (state) => state.status,
    'placement status',
    status,
  );
}

extension on WidgetTester {
  Future<_OnboardingPageFixture> pumpOnboarding(
    _OnboardingPageRepository repository, {
    required OnboardingDestination destination,
    AudioRecordingRepository? recordingRepository,
    AudioPlaybackRepository? playbackRepository,
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
    final authRepository = FakeAuthenticationRepository(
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
    );
    final sessionBloc = SessionBloc(
      appPreferences: FakeAppPreferences(),
      restoreSession: RestoreSessionUseCase(authRepository),
      logout: LogoutUseCase(authRepository),
      accountSetupResolver: AccountSetupResolver(
        repository: repository,
        cache: accountSetupCache,
      ),
      accountSetupCache: accountSetupCache,
      sessionExpirationNotifier: SessionExpirationNotifier(),
    );
    addTearDown(sessionBloc.close);
    await pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: sessionBloc,
        child: MediaQuery(
          data: MediaQueryData(textScaler: textScaler),
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) =>
                AppNotificationHost(child: child ?? const SizedBox()),
            home: OnboardingPage(
              destination: destination,
              onboardingRepository: repository,
              audioRecordingRepository:
                  recordingRepository ?? _OnboardingPageRecordingRepository(),
              audioPlaybackRepository:
                  playbackRepository ?? _OnboardingPagePlaybackRepository(),
            ),
          ),
        ),
      ),
    );
    return _OnboardingPageFixture(sessionBloc: sessionBloc);
  }
}

final class _OnboardingPageFixture {
  const _OnboardingPageFixture({required this.sessionBloc});

  final SessionBloc sessionBloc;
}

final class _OnboardingPageRepository implements OnboardingRepository {
  @override
  Future<Result<OnboardingRoadmap>> getRoadmap() async =>
      throw StateError('Legacy page must not load roadmap');
  @override
  Future<Result<void>> retryRoadmap() async =>
      throw StateError('Legacy page must not retry roadmap');
  _OnboardingPageRepository({
    required OnboardingStatus status,
    required PlacementQuestion startQuestion,
    required PlacementQuestion submitQuestion,
    Result<OnboardingStatus>? statusResult,
    Result<void>? completeResult,
    Result<PlacementQuestion>? submitResult,
    Result<PlacementResult>? placementCompleteResult,
    List<Result<PlacementResult>>? placementCompleteResults,
  }) : _status = status,
       _startQuestion = startQuestion,
       _submitQuestion = submitQuestion,
       _statusResult = statusResult,
       _completeResult = completeResult,
       _submitResult = submitResult,
       _placementCompleteResult = placementCompleteResult,
       _placementCompleteResults = placementCompleteResults;

  final OnboardingStatus _status;
  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final Result<OnboardingStatus>? _statusResult;
  final Result<void>? _completeResult;
  final Result<PlacementQuestion>? _submitResult;
  final Result<PlacementResult>? _placementCompleteResult;
  final List<Result<PlacementResult>>? _placementCompleteResults;
  int submitCalls = 0;
  int pronunciationSubmitCalls = 0;
  int placementCompleteCalls = 0;
  int goalSurveyCalls = 0;
  int settingsCalls = 0;
  int completeCalls = 0;
  int statusCalls = 0;
  int startCalls = 0;
  int? lastDailyGoalXp;

  @override
  Future<Result<void>> completeOnboarding() async {
    completeCalls++;
    return _completeResult ?? const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> completePlacementTest(int sessionId) async {
    placementCompleteCalls++;
    final results = _placementCompleteResults;
    if (results != null && results.isNotEmpty) {
      return results.removeAt(0);
    }
    return _placementCompleteResult ??
        Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<PlacementQuestion>> getNextQuestion(int sessionId) async {
    return Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    return Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<OnboardingStatus>> getStatus() async {
    statusCalls++;
    return _statusResult ?? Result<OnboardingStatus>.success(_status);
  }

  @override
  Future<Result<void>> saveSettings(
    OnboardingSettingsSubmission submission,
  ) async {
    settingsCalls++;
    lastDailyGoalXp = submission.dailyGoalXp;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    startCalls++;
    return Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    goalSurveyCalls++;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) async {
    submitCalls++;
    return _submitResult ?? Result<PlacementQuestion>.success(_submitQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async {
    pronunciationSubmitCalls++;
    return Result<PlacementQuestion>.success(_submitQuestion);
  }
}

final class _OnboardingPageRecordingRepository
    implements AudioRecordingRepository {
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  final List<String> deletedPaths = <String>[];

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    cancelCalls++;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> startRecording() async {
    startCalls++;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    stopCalls++;
    return Result<RecordedAudio>.success(
      RecordedAudio(
        filePath: 'placement.wav',
        duration: const Duration(seconds: 1),
        format: AudioFormat.standard(),
      ),
    );
  }
}

final class _OnboardingPagePlaybackRepository
    implements AudioPlaybackRepository {
  final List<String> playedUrls = <String>[];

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
    playedUrls.add(url);
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}

OnboardingDestination _destination(OnboardingDestinationKind kind) {
  return OnboardingDestination(kind: kind, status: _placementStatus());
}

OnboardingStatus _placementStatus() {
  return _status(
    placementTestCompleted: false,
    goalSurveyCompleted: false,
    settingsCompleted: false,
    onboardingCompleted: false,
    nextStep: 'PLACEMENT_TEST',
  );
}

OnboardingStatus _status({
  required bool placementTestCompleted,
  required bool goalSurveyCompleted,
  required bool settingsCompleted,
  required bool onboardingCompleted,
  required String nextStep,
}) {
  return OnboardingStatus(
    goalSurveyCompleted: goalSurveyCompleted,
    placementTestCompleted: placementTestCompleted,
    settingsCompleted: settingsCompleted,
    onboardingCompleted: onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: placementTestCompleted ? 2 : 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: placementTestCompleted ? 'A2' : null,
    dailyGoalXp: settingsCompleted ? 20 : null,
    roadmapGenerated: onboardingCompleted,
  );
}

PlacementQuestion _question({
  bool isCompleted = false,
  PlacementResult? result,
}) {
  return PlacementQuestion(
    sessionId: 91,
    id: 1,
    type: PlacementQuestionType.multipleChoice,
    rawType: 'MULTIPLE_CHOICE',
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    timeoutSeconds: 30,
    content: const PlacementQuestionContent(
      prompt: 'What is the past tense of go?',
      passage: null,
      audioUrl: null,
      word: null,
      ipaTranscription: null,
      instruction: null,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: const <PlacementAnswer>[
      PlacementAnswer(id: '0', label: 'A', value: 'went'),
      PlacementAnswer(id: '1', label: 'B', value: 'goed'),
    ],
    progress: const PlacementProgress(current: 1, total: 12),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: isCompleted,
    result: result,
  );
}

PlacementQuestion _listeningQuestion() {
  return const PlacementQuestion(
    sessionId: 91,
    id: 7,
    type: PlacementQuestionType.listening,
    rawType: 'LISTENING',
    cefrLevel: 'A2',
    skill: 'LISTENING',
    timeoutSeconds: 30,
    content: PlacementQuestionContent(
      prompt: 'What did the speaker say?',
      passage: null,
      audioUrl: 'https://cdn.example.com/listening.mp3',
      word: null,
      ipaTranscription: null,
      instruction: null,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: <PlacementAnswer>[
      PlacementAnswer(id: '0', label: 'A', value: 'Good morning'),
      PlacementAnswer(id: '1', label: 'B', value: 'Good evening'),
    ],
    progress: PlacementProgress(current: 1, total: 12),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: false,
    result: null,
  );
}

PlacementQuestion _pronunciationQuestion() {
  return const PlacementQuestion(
    sessionId: 91,
    id: 13,
    type: PlacementQuestionType.pronunciation,
    rawType: 'PRONUNCIATION',
    cefrLevel: 'A2',
    skill: 'PRONUNCIATION',
    timeoutSeconds: 30,
    content: PlacementQuestionContent(
      prompt: 'Say the word clearly.',
      passage: null,
      audioUrl: null,
      word: 'hello',
      wordIndex: 0,
      ipaTranscription: '/həˈloʊ/',
      instruction: 'Say the word clearly.',
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: <PlacementAnswer>[],
    progress: PlacementProgress(current: 1, total: 12),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: false,
    result: null,
  );
}

PlacementResult _placementResult() {
  return const PlacementResult(
    cefrLevel: 'B1',
    totalQuestions: 12,
    correctAnswers: 8,
    vocabScore: 2,
    grammarScore: 3,
    readingScore: 2,
    listeningScore: 1,
    pronunciationScore: 0,
    radarChartData: <String, int>{},
    message: 'Nice work',
    cefrDescription: 'Intermediate',
    strengths: <String>['Grammar'],
    weaknesses: <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: <String>['Listening basics'],
    diagnosticTips: <String>['Practice listening daily'],
  );
}
