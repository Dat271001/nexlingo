import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_page.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_test_view.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final language in <String>['en', 'vi']) {
    for (final config in <(double, double)>[(347, 1), (320, 1.6)]) {
      final (width, scale) = config;
      testWidgets('logout actions align $language $width/$scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final (session: session, auth: auth) = await _sessionFixture();
        addTearDown(session.close);
        final captureKey = GlobalKey();
        await tester.pumpPlacement(
          _PlacementRepositorySpy(),
          session: session,
          language: language,
          scale: scale,
          captureKey: captureKey,
          useSetupHost: true,
        );
        await tester.tap(find.byKey(const Key('placementLogoutButton')));
        await tester.pumpAndSettle();
        final cancel = tester.getRect(
          find.byKey(const Key('logoutCancelButton')),
        );
        final confirm = tester.getRect(
          find.byKey(const Key('logoutConfirmButton')),
        );
        final dialog = tester.getRect(
          find
              .descendant(
                of: find.byKey(const Key('logoutConfirmationDialog')),
                matching: find.byType(Material),
              )
              .first,
        );
        final title = tester
            .widget<NexLingoDialog>(
              find.byKey(const Key('logoutConfirmationDialog')),
            )
            .title;
        expect(tester.widget<Text>(find.text(title)).style?.fontSize, 22);
        expect(cancel.overlaps(confirm), isFalse);
        expect(cancel.width, closeTo(confirm.width, 1));
        expect(cancel.height, closeTo(confirm.height, 1));
        expect(cancel.top - confirm.bottom, closeTo(12, 1));
        expect(cancel.left, closeTo(confirm.left, 1));
        expect(cancel.center.dx, closeTo(dialog.center.dx, 1));
        expect(confirm.center.dx, closeTo(dialog.center.dx, 1));
        for (final rect in [cancel, confirm]) {
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(dialog.contains(rect.topLeft), isTrue);
          expect(dialog.contains(rect.bottomRight), isTrue);
        }
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          captureKey,
          'logout-$language-$width-$scale',
        );
        await tester.tap(find.byKey(const Key('logoutCancelButton')));
        await tester.pumpAndSettle();
        expect(auth.logoutCallCount, 0);
      });

      testWidgets('recording controls and result $language $width/$scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final upload = Completer<Result<PlacementQuestion>>();
        final repository = _PlacementRepositorySpy(
          startQuestion: _question(
            type: PlacementQuestionType.pronunciation,
            prompt: language == 'vi'
                ? 'Đọc to từ bên dưới vào microphone'
                : 'Read the word below into the microphone',
          ),
          submitResult: upload.future,
        );
        final recorder = _StubAudioRecordingRepository();
        final captureKey = GlobalKey();
        var refreshCount = 0;
        await tester.pumpPlacement(
          repository,
          recorder: recorder,
          language: language,
          scale: scale,
          captureKey: captureKey,
          useSetupHost: true,
          onSetupStatusRefreshRequested: () => refreshCount++,
        );
        await tester.ensureVisible(
          find.byKey(const Key('placementStartSurveyButton')),
        );
        await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
        await tester.pumpAndSettle();
        final title = tester.widget<Text>(
          find.byKey(const Key('placementHeaderTitle')),
        );
        final prompt = tester.widget<Text>(
          find.byKey(const Key('placementQuestionPrompt')),
        );
        expect(title.style?.fontSize, 22);
        expect(prompt.style?.fontSize, 16);
        final submit = find.byKey(const Key('placementSubmitAnswerButton'));
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        Future<void> capture(String phase, Finder control) async {
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await captureNavigation(
            tester,
            captureKey,
            '$phase-$language-$width-$scale',
          );
        }

        final start = find.byKey(const Key('placementStartRecordingButton'));
        await capture('record-idle', start);
        expect(tester.getSize(start), const Size.square(56));
        expect(tester.widget<IconButton>(start).tooltip, isNotEmpty);
        await tester.tap(start);
        await tester.pumpAndSettle();
        final stop = find.byKey(const Key('placementStopRecordingButton'));
        await capture('record-active', stop);
        expect(tester.getSize(stop), const Size.square(56));
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        await tester.tap(stop);
        await tester.pumpAndSettle();
        final retake = find.byKey(const Key('placementRetakeRecordingButton'));
        await capture('record-ready', submit);
        expect(tester.getSize(retake), const Size.square(48));
        expect(tester.widget<IconButton>(retake).tooltip, isNotEmpty);
        expect(
          find.descendant(of: retake, matching: find.byType(Text)),
          findsNothing,
        );
        expect(
          tester
              .getRect(retake)
              .overlaps(
                tester.getRect(
                  find.byKey(const Key('placementRecordingReadyText')),
                ),
              ),
          isFalse,
        );
        expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
        expect(recorder.startCalls, 1);
        expect(repository.submitCalls, 0);
        await tester.ensureVisible(retake);
        await tester.tap(retake);
        await tester.pumpAndSettle();
        expect(recorder.startCalls, 2);
        expect(recorder.deletedPaths, ['recording.wav']);
        await tester.ensureVisible(stop);
        await tester.tap(stop);
        await tester.pumpAndSettle();
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();
        expect(repository.submitCalls, 1);
        expect(tester.widget<IconButton>(retake).onPressed, isNull);
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        upload.complete(
          Result<PlacementQuestion>.success(_question(isCompleted: true)),
        );
        await tester.pumpAndSettle();
        expect(find.text('A2'), findsOneWidget);
        final continuation = find.byKey(
          const Key('placementContinueToGoalButton'),
        );
        expect(
          find.descendant(
            of: continuation,
            matching: find.text(language == 'vi' ? 'Tiếp tục' : 'Continue'),
          ),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('placementHeaderTitle')))
              .style
              ?.fontSize,
          22,
        );
        await capture('result', continuation);
        await tester.tap(continuation);
        await tester.pump();
        expect(refreshCount, 1);
        expect(repository.completeCalls, 1);
        expect(repository.skipCalls, 0);
      });

      testWidgets('goal header stays compact $language $width/$scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final captureKey = GlobalKey();
        await tester.pumpPlacement(
          _PlacementRepositorySpy(),
          language: language,
          scale: scale,
          useSetupHost: true,
          captureKey: captureKey,
          destinationKind: AccountSetupDestinationKind.goalSurvey,
        );
        await tester.pumpAndSettle();
        final title = tester.widget<Text>(
          find.byKey(const Key('goalSurveyTitle')),
        );
        expect(title.style?.fontSize, 22);
        expect(title.style?.fontWeight, FontWeight.w700);
        await captureNavigation(
          tester,
          captureKey,
          'goal-$language-$width-$scale',
        );
        await tester.ensureVisible(
          find.byKey(const Key('goalSurveySubmitButton')),
        );
        expect(
          find.byKey(const Key('goalSurveySubmitButton')).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      for (final skip in [false, true]) {
        testWidgets(
          'intro ${skip ? 'Skip' : 'Start'} uses safe MaterialBanner $language $width/$scale',
          (tester) async {
            tester.view.physicalSize = Size(width, 740);
            tester.view.devicePixelRatio = 1;
            tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.view.resetPadding);
            const failure = AppFailure(
              code: AppErrorCode.server,
              message: 'The server could not complete the request; code 9999',
            );
            final repository = _PlacementRepositorySpy(
              startResult: const Result<PlacementQuestion>.failure(failure),
              skipResult: const Result<void>.failure(failure),
            );
            final captureKey = GlobalKey();
            await tester.pumpPlacement(
              repository,
              language: language,
              scale: scale,
              captureKey: captureKey,
              useSetupHost: true,
            );
            final action = find.byKey(
              Key(skip ? 'placementSkipButton' : 'placementStartSurveyButton'),
            );
            await tester.ensureVisible(action);
            await tester.tap(action);
            await tester.pumpAndSettle();
            expect(find.byType(MaterialBanner), findsOneWidget);
            expect(find.textContaining('9999'), findsNothing);
            expect(find.textContaining('The server could not'), findsNothing);
            final banner = tester.getRect(find.byType(MaterialBanner));
            final card = tester.getRect(
              find.byKey(const Key('placementIntroCard')),
            );
            expect(banner.bottom, lessThan(card.top));
            expect(tester.takeException(), isNull);
            await tester.ensureVisible(find.byType(MaterialBanner));
            await captureNavigation(
              tester,
              captureKey,
              'intro-${skip ? 'skip' : 'start'}-$language-$width-$scale',
            );
            await tester.tap(
              find.byKey(const Key('placementIntroErrorCloseButton')),
            );
            await tester.pumpAndSettle();
            expect(find.byType(MaterialBanner), findsNothing);
            expect(repository.startCalls + repository.skipCalls, 1);
            await tester.ensureVisible(action);
            await tester.tap(action);
            await tester.pumpAndSettle();
            expect(find.byType(MaterialBanner), findsOneWidget);
            expect(repository.startCalls + repository.skipCalls, 2);
            expect(repository.submitCalls, 0);
            expect(repository.completeCalls, 0);
          },
        );
      }
    }
  }
  testWidgets('intro logout confirms once before delegating to session', (
    tester,
  ) async {
    final (:session, :auth) = await _sessionFixture();
    addTearDown(session.close);
    await tester.pumpPlacement(_PlacementRepositorySpy(), session: session);
    final logout = tester.widget<IconButton>(
      find.byKey(const Key('placementLogoutButton')),
    );
    logout.onPressed!();
    logout.onPressed!();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
    expect(auth.logoutCallCount, 0);
    await tester.tap(find.byKey(const Key('logoutCancelButton')));
    await tester.pumpAndSettle();
    expect(auth.logoutCallCount, 0);
    await tester.tap(find.byKey(const Key('placementLogoutButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logoutConfirmButton')));
    await tester.pumpAndSettle();
    expect(auth.logoutCallCount, 1);
  });
  testWidgets(
    'verified placement intro renders Start and Skip without auto-starting',
    (tester) async {
      final repository = _PlacementRepositorySpy();

      await tester.pumpPlacement(repository);

      expect(
        find.byKey(const Key('placementStartSurveyButton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('placementSkipButton')), findsOneWidget);
      expect(repository.startCalls, 0);
      expect(repository.skipCalls, 0);
    },
  );

  testWidgets(
    'resume mounts once and uses backend question identity after view recreation',
    (tester) async {
      final pending = Completer<Result<PlacementQuestion>>();
      final repository = _PlacementRepositorySpy()
        ..startPending = pending.future;
      final recorder = _StubAudioRecordingRepository();
      Future<void> mount({String language = 'en'}) => tester.pumpPlacement(
        repository,
        recorder: recorder,
        language: language,
        useSetupHost: true,
        destinationKind: AccountSetupDestinationKind.placementResume,
      );
      await mount();
      await tester.pump();
      expect(repository.startCalls, 1);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      final start = find.byKey(const Key('placementStartSurveyButton'));
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await mount(language: 'vi');
      await tester.pump();
      expect(repository.startCalls, 1);
      pending.complete(Result.success(_question(id: 77, index: 7)));
      await tester.pumpAndSettle();
      final owner = tester.element(
        find.byKey(const Key('placementQuestionPrompt')),
      );
      final bloc = owner.read<PlacementTestBloc>();
      expect(bloc.state.question?.id, 77);
      expect(bloc.state.question?.sessionId, 91);
      expect(
        find.text(AppLocalizations.of(owner).placementProgress(7, 12)),
        findsOneWidget,
      );
      bloc.add(const PlacementAnswerChanged('went'));
      await tester.pumpAndSettle();
      expect(bloc.state.selectedAnswer, 'went');
      await mount();
      await tester.pumpAndSettle();
      expect(repository.startCalls, 1);
      expect(
        tester
            .element(find.byKey(const Key('placementQuestionPrompt')))
            .read<PlacementTestBloc>(),
        same(bloc),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(bloc.isClosed, isTrue);
      repository.startPending = null;
      repository.startResult = Result.success(_question(id: 88, index: 8));
      await mount();
      await tester.pumpAndSettle();
      final restored = tester
          .element(find.byKey(const Key('placementQuestionPrompt')))
          .read<PlacementTestBloc>();
      expect(repository.startCalls, 2);
      expect(restored.state.question?.id, 88);
      expect(find.text('Question 8 of 12'), findsOneWidget);
      expect(restored.state.selectedAnswer, isNull);
      expect(repository.skipCalls, 0);
      expect(repository.submitCalls, 0);
      expect(repository.completeCalls, 0);
      expect(recorder.startCalls, 0);
    },
  );

  testWidgets('resume failure waits for explicit retry without rebuild loop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _PlacementRepositorySpy(
      startResult: const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'fixture'),
      ),
    );
    final captureKey = GlobalKey();
    Future<void> mount() => tester.pumpPlacement(
      repository,
      captureKey: captureKey,
      useSetupHost: true,
      destinationKind: AccountSetupDestinationKind.placementResume,
      language: 'vi',
    );
    await mount();
    await tester.pumpAndSettle();
    expect(repository.startCalls, 1);
    expect(find.byKey(const Key('placementIntroErrorBanner')), findsOneWidget);
    expect(find.byKey(const Key('placementSkipButton')), findsNothing);
    await mount();
    await tester.pumpAndSettle();
    expect(repository.startCalls, 1);
    repository.startResult = Result.success(_question(id: 77, index: 7));
    await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
    await tester.pumpAndSettle();
    expect(repository.startCalls, 2);
    expect(find.byKey(const Key('placementIntroErrorBanner')), findsNothing);
    expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
    await captureNavigation(tester, captureKey, 'placement-resumed-question');
    expect(repository.skipCalls, 0);
    expect(repository.submitCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resume completed response retains existing result handling', (
    tester,
  ) async {
    final repository = _PlacementRepositorySpy(
      startQuestion: _question(isCompleted: true),
    );
    await tester.pumpPlacement(
      repository,
      useSetupHost: true,
      destinationKind: AccountSetupDestinationKind.placementResume,
    );
    await tester.pumpAndSettle();
    expect(repository.startCalls, 1);
    expect(repository.resultCalls, 1);
    expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);
    expect(find.byKey(const Key('placementSkipButton')), findsNothing);
  });

  testWidgets(
    'completed resume without IDs opens result without Complete POST',
    (tester) async {
      final repository = _PlacementRepositorySpy(
        startQuestion: _question(
          sessionId: null,
          id: null,
          isCompleted: true,
          result: _placementResult(),
          type: PlacementQuestionType.unknown,
        ),
      );
      final captureKey = GlobalKey();
      await tester.pumpPlacement(
        repository,
        captureKey: captureKey,
        language: 'vi',
        useSetupHost: true,
        destinationKind: AccountSetupDestinationKind.placementResume,
      );
      await tester.pumpAndSettle();

      expect(repository.startCalls, 1);
      expect(repository.resultCalls, 1);
      expect(repository.completeCalls, 0);
      expect(repository.submitCalls, 0);
      expect(repository.skipCalls, 0);
      expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsNothing);
      expect(find.byKey(const Key('placementIntroErrorBanner')), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        captureKey,
        'placement-completed-without-ids',
      );
    },
  );

  testWidgets(
    'unknown placement unsupported state renders neither Start nor Skip',
    (tester) async {
      await tester.pumpAccountSetupUnsupported();

      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      expect(find.textContaining('UNKNOWN_STEP'), findsOneWidget);
    },
  );

  testWidgets(
    'skip success requests backend setup status re-resolution without rendering Placement Result',
    (tester) async {
      var refreshCount = 0;
      final repository = _PlacementRepositorySpy();

      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );
      await tester.tap(find.byKey(const Key('placementSkipButton')));
      await tester.pump();
      await tester.pump();

      expect(refreshCount, 1);
      expect(repository.skipCalls, 1);
      expect(find.byKey(const Key('placementCefrLevelText')), findsNothing);
    },
  );

  testWidgets('skip success does not perform getPlacementResult', (
    tester,
  ) async {
    final repository = _PlacementRepositorySpy();

    await tester.pumpPlacement(repository);
    await tester.tap(find.byKey(const Key('placementSkipButton')));
    await tester.pump();
    await tester.pump();

    expect(repository.skipCalls, 1);
    expect(repository.resultCalls, 0);
  });

  testWidgets(
    'result CTA requests setup status retry instead of local Goal Survey guessing',
    (tester) async {
      var refreshCount = 0;
      final repository = _PlacementRepositorySpy(
        submitQuestion: _question(isCompleted: true),
      );

      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);

      await tester.tap(find.byKey(const Key('placementContinueToGoalButton')));
      await tester.pump();

      expect(refreshCount, 1);
      expect(find.byKey(const Key('goalSurveySubmitButton')), findsNothing);
    },
  );

  testWidgets(
    'placement question remains visible while submit is loading and after submit failure',
    (tester) async {
      const failure = AppFailure(
        code: AppErrorCode.server,
        message: 'Could not submit answer',
      );
      final submitCompleter = Completer<Result<PlacementQuestion>>();
      final repository = _PlacementRepositorySpy(
        submitResult: submitCompleter.future,
      );

      await tester.pumpPlacement(repository);
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pump();

      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);

      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('placementCloseButton')))
            .onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byKey(const Key('placementExitDialog')), findsNothing);

      submitCompleter.complete(
        const Result<PlacementQuestion>.failure(failure),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(find.text('went'), findsOneWidget);
      expect(find.text('Could not submit answer'), findsNothing);
      expect(
        find.byKey(const Key('placementSubmitFailureDialog')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('placementErrorContinueButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(
        find.byKey(const Key('placementSubmitFailureDialog')),
        findsNothing,
      );
      expect(repository.submitCalls, 1);
      // Changing an answer does not re-open a dismissed error or send a POST.
      await tester.tap(find.text('goed'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('placementSubmitFailureDialog')),
        findsNothing,
      );
      expect(repository.submitCalls, 1);
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      expect(repository.submitCalls, 2);
      expect(
        find.byKey(const Key('placementSubmitFailureDialog')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('placementErrorExitButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      expect(repository.skipCalls, 0);
      expect(repository.completeCalls, 0);
      expect(repository.startCalls, 1);
    },
  );
  testWidgets(
    'close and system Back share confirmation; exit only returns to intro',
    (tester) async {
      final repository = _PlacementRepositorySpy();
      await tester.pumpPlacement(repository);
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementCloseButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementExitDialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('placementExitCancelButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(
        tester
            .element(find.byKey(const Key('placementQuestionPrompt')))
            .read<PlacementTestBloc>()
            .state
            .selectedAnswer,
        'went',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementExitDialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('placementExitConfirmButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
      expect(find.byKey(const Key('placementLogoutButton')), findsOneWidget);
      expect(repository.startCalls, 1);
      expect(repository.skipCalls, 0);
      expect(repository.submitCalls, 0);
      expect(repository.completeCalls, 0);
    },
  );

  for (final type in <PlacementQuestionType>[
    PlacementQuestionType.fillBlank,
    PlacementQuestionType.pronunciation,
  ]) {
    testWidgets('$type failure retains answer/audio; dismiss never resubmits', (
      tester,
    ) async {
      final repository = _PlacementRepositorySpy(
        startQuestion: _question(type: type),
        submitResult: Future.value(
          const Result<PlacementQuestion>.failure(
            AppFailure(
              code: AppErrorCode.server,
              message: 'HTTP 500 code 9999 provider detail',
            ),
          ),
        ),
      );
      final recorder = _StubAudioRecordingRepository();
      await tester.pumpPlacement(repository, recorder: recorder);
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      if (type == PlacementQuestionType.pronunciation) {
        await tester.tap(
          find.byKey(const Key('placementStartRecordingButton')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('placementStopRecordingButton')));
        await tester.pumpAndSettle();
      } else {
        await tester.enterText(find.byType(TextField), 'my answer');
        tester.testTextInput.hide();
      }
      final bloc = tester
          .element(find.byKey(const Key('placementQuestionPrompt')))
          .read<PlacementTestBloc>();
      final question = bloc.state.question;
      final audio = bloc.state.recordedAudio;
      await tester.ensureVisible(
        find.byKey(const Key('placementSubmitAnswerButton')),
      );
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('placementSubmitFailureDialog')),
        findsOneWidget,
      );
      expect(find.textContaining('9999'), findsNothing);
      await tester.tap(find.byKey(const Key('placementErrorContinueButton')));
      await tester.pumpAndSettle();
      expect(bloc.state.question, same(question));
      expect(bloc.state.recordedAudio, same(audio));
      if (type == PlacementQuestionType.fillBlank) {
        expect(bloc.state.selectedAnswer, 'my answer');
      }
      expect(repository.submitCalls, 1);
      expect(recorder.deletedPaths, isEmpty);
      await tester.tap(find.byKey(const Key('placementCloseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('placementExitConfirmButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
      expect(
        recorder.deletedPaths,
        type == PlacementQuestionType.pronunciation
            ? <String>['recording.wav']
            : isEmpty,
      );
      expect(repository.submitCalls, 1);
      expect(repository.completeCalls, 0);
    });
  }
}

extension on WidgetTester {
  Future<void> pumpPlacement(
    _PlacementRepositorySpy repository, {
    VoidCallback? onSetupStatusRefreshRequested,
    _StubAudioRecordingRepository? recorder,
    SessionBloc? session,
    String language = 'en',
    double scale = 1,
    GlobalKey? captureKey,
    bool useSetupHost = false,
    AccountSetupDestinationKind destinationKind =
        AccountSetupDestinationKind.placementIntro,
  }) async {
    await pumpWidget(
      MaterialApp(
        theme: navigationCaptureTheme(AppTheme.light()),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: captureKey,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: session == null
                ? child!
                : BlocProvider<SessionBloc>.value(
                    value: session,
                    child: child!,
                  ),
          ),
        ),
        home: useSetupHost
            ? AccountSetupPage(
                destination: AccountSetupDestination(kind: destinationKind),
                onboardingRepository: FakeOnboardingRepository(),
                goalSurveyRepository: const _StubGoalSurveyRepository(),
                placementTestRepository: repository,
                audioPlaybackRepository: const _StubAudioPlaybackRepository(),
                audioRecordingRepository:
                    recorder ?? _StubAudioRecordingRepository(),
                onRetry: onSetupStatusRefreshRequested ?? () {},
                onCompleted: () {},
              )
            : Scaffold(
                body: SingleChildScrollView(
                  child: PlacementTestView(
                    repository: repository,
                    audioPlaybackRepository:
                        const _StubAudioPlaybackRepository(),
                    audioRecordingRepository:
                        recorder ?? _StubAudioRecordingRepository(),
                    onSetupStatusRefreshRequested:
                        onSetupStatusRefreshRequested ?? () {},
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> pumpAccountSetupUnsupported() async {
    await pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AccountSetupPage(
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
          onboardingRepository: FakeOnboardingRepository(),
          goalSurveyRepository: const _StubGoalSurveyRepository(),
          placementTestRepository: _PlacementRepositorySpy(),
          audioPlaybackRepository: const _StubAudioPlaybackRepository(),
          audioRecordingRepository: _StubAudioRecordingRepository(),
          onRetry: () {},
          onCompleted: () {},
        ),
      ),
    );
    await pumpAndSettle();
  }
}

Future<({SessionBloc session, FakeAuthenticationRepository auth})>
_sessionFixture() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final cache = SharedPreferencesAccountSetupCache(
    await SharedPreferences.getInstance(),
  );
  final auth = FakeAuthenticationRepository(
    logoutResult: const Result<void>.success(null),
  );
  return (
    auth: auth,
    session: SessionBloc(
      appPreferences: FakeAppPreferences(),
      restoreSession: RestoreSessionUseCase(auth),
      logout: LogoutUseCase(auth),
      accountSetupResolver: AccountSetupResolver(
        repository: FakeOnboardingRepository(),
        cache: cache,
      ),
      accountSetupCache: cache,
      sessionExpirationNotifier: SessionExpirationNotifier(),
    ),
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
    placementTestCompleted: placementTestCompleted,
    goalSurveyCompleted: goalSurveyCompleted,
    settingsCompleted: settingsCompleted,
    onboardingCompleted: onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: null,
    dailyGoalXp: null,
    roadmapGenerated: false,
  );
}

final class _PlacementRepositorySpy implements PlacementTestRepository {
  _PlacementRepositorySpy({
    PlacementQuestion? startQuestion,
    PlacementQuestion? submitQuestion,
    Future<Result<PlacementQuestion>>? submitResult,
    this.startResult,
    this.skipResult,
  }) : _startQuestion = startQuestion ?? _question(),
       _submitQuestion = submitQuestion ?? _question(id: 2, index: 2),
       _submitResult = submitResult;

  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final Future<Result<PlacementQuestion>>? _submitResult;
  Result<PlacementQuestion>? startResult;
  Future<Result<PlacementQuestion>>? startPending;
  final Result<void>? skipResult;
  int startCalls = 0;
  int skipCalls = 0;
  int submitCalls = 0;
  int completeCalls = 0;
  int resultCalls = 0;

  @override
  Future<Result<void>> completePlacementTest(int sessionId) async {
    completeCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    resultCalls += 1;
    return Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<void>> skipPlacementTest() async {
    skipCalls += 1;
    return skipResult ?? const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    startCalls += 1;
    return startPending ??
        startResult ??
        Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    submitCalls += 1;
    final result = _submitResult;
    if (result != null) return result;
    return Future<Result<PlacementQuestion>>.value(
      Result<PlacementQuestion>.success(_submitQuestion),
    );
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async {
    submitCalls += 1;
    if (_submitResult case final result?) return result;
    return Result<PlacementQuestion>.success(_submitQuestion);
  }
}

PlacementQuestion _question({
  int? sessionId = 91,
  int? id = 1,
  int index = 1,
  bool isCompleted = false,
  PlacementQuestionType type = PlacementQuestionType.multipleChoice,
  String? prompt,
  PlacementResult? result,
}) {
  return PlacementQuestion(
    sessionId: sessionId,
    id: id,
    type: type,
    rawType: 'MULTIPLE_CHOICE',
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    timeoutSeconds: 30,
    content: PlacementQuestionContent(
      prompt: prompt ?? 'What is the past tense of go?',
      passage: null,
      audioUrl: null,
      word: 'hello',
      ipaTranscription: type == PlacementQuestionType.pronunciation
          ? '/həˈləʊ/'
          : null,
      instruction: null,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: type != PlacementQuestionType.multipleChoice
        ? const []
        : const <PlacementAnswer>[
            PlacementAnswer(id: '0', label: 'A', value: 'went'),
            PlacementAnswer(id: '1', label: 'B', value: 'goed'),
          ],
    progress: PlacementProgress(current: index, total: 12),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: isCompleted,
    result: result,
  );
}

PlacementResult _placementResult() {
  return const PlacementResult(
    cefrLevel: 'A2',
    totalQuestions: 12,
    correctAnswers: 8,
    vocabScore: 8,
    grammarScore: 7,
    readingScore: 6,
    listeningScore: 5,
    pronunciationScore: 4,
    radarChartData: <String, int>{},
    message: 'Your placement result is ready.',
    cefrDescription: 'Elementary',
    strengths: <String>['Grammar'],
    weaknesses: <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: <String>[],
    diagnosticTips: <String>[],
  );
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
  final deletedPaths = <String>[];
  int startCalls = 0;

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> startRecording() async {
    startCalls += 1;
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
