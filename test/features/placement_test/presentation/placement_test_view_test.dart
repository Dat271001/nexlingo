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
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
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
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/mascot/src/mascot_controller.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/setup_overview_card.dart';
import 'package:rive/rive.dart' as rive;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);
  for (final language in ['vi', 'en']) {
    for (final kind in ['choices', 'typed', 'server-instruction', 'blank']) {
      testWidgets('reading card and task guidance $language $kind', (
        tester,
      ) async {
        final width = language == 'vi' ? 320.0 : 720.0;
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        const passage =
            'Mina studies English each evening.\n\n'
            'She reads a short story and practises new words with her friends.';
        final repo = _PlacementRepositorySpy(
          startQuestion: _question(
            type: PlacementQuestionType.readingComprehension,
            prompt: 'When does Mina study English?',
            passage: kind == 'blank' ? '  \n ' : passage,
            instruction: kind == 'server-instruction'
                ? '  Read carefully and answer in one word.  '
                : ' ',
            freeText: kind == 'typed',
          ),
          submitQuestion: _question(
            id: 2,
            index: 2,
            previousCorrect: false,
            previousExplanation: 'The passage says she studies each evening.',
          ),
        );
        final capture = GlobalKey();
        await tester.pumpPlacement(
          repo,
          language: language,
          scale: 1.6,
          dark: language == 'en',
          captureKey: capture,
          useSetupHost: true,
        );
        await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
        await tester.pumpAndSettle();
        await _dismissReaction(tester);
        final l = AppLocalizations.of(
          tester.element(find.byType(PlacementTestView)),
        );
        final card = find.byKey(const Key('placementReadingCard'));
        expect(find.byKey(const Key('placementCoachMessage')), findsNothing);
        expect(find.text(l.setupCoachReady), findsNothing);
        expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
        if (kind == 'blank') {
          expect(card, findsNothing);
          expect(
            find.byKey(const Key('placementReadingInstruction')),
            findsNothing,
          );
        } else {
          expect(card, findsOneWidget);
          final text = tester.widget<Text>(
            find.byKey(const Key('placementReadingPassage')),
          );
          expect(text.data, passage);
          expect(text.maxLines, isNull);
          expect(text.overflow, isNull);
          expect(find.text(l.placementReadingPassage), findsOneWidget);
          expect(
            find.text(switch (kind) {
              'server-instruction' => 'Read carefully and answer in one word.',
              'typed' => l.placementReadingEnter,
              _ => l.placementReadingChoose,
            }),
            findsOneWidget,
          );
          await captureNavigation(tester, capture, 'reading-$language-$kind');
        }
        if (kind == 'typed') {
          final field = find.byKey(const Key('placementFreeTextAnswerField'));
          await tester.ensureVisible(field);
          await tester.enterText(field, 'evening');
          tester.testTextInput.hide();
        } else {
          await tester.ensureVisible(find.text('went'));
          await tester.tap(find.text('went'));
        }
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
        await tester.pumpAndSettle();
        expect(repo.submitCalls, 1);
        expect(find.text(l.setupCoachEncourage), findsNothing);
        expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
        final explanation = find.byKey(
          const ValueKey('placementExplanation-2'),
        );
        expect(explanation, findsOneWidget);
        await tester.tap(explanation);
        await tester.pumpAndSettle();
        expect(
          find.text('The passage says she studies each evening.').hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
  for (final config in [(320.0, 740.0, 1.6, 'vi'), (720.0, 480.0, 1.6, 'en')]) {
    testWidgets('shared mascot follows verified placement feedback $config', (
      tester,
    ) async {
      tester.view.physicalSize = Size(config.$1, config.$2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final capture = GlobalKey();
      final repo = _PlacementRepositorySpy()
        ..submitQuestions.addAll([
          for (var i = 2; i <= 4; i++)
            _question(id: i, index: i, previousCorrect: true),
          for (var i = 5; i <= 6; i++)
            _question(id: i, index: i, previousCorrect: false),
          _question(id: 7, index: 7),
          _question(id: 8, index: 8, isCompleted: true),
        ]);
      await tester.pumpPlacement(
        repo,
        language: config.$4,
        scale: config.$3,
        dark: config.$1 > 600,
        captureKey: capture,
        useSetupHost: true,
      );
      expect(find.byKey(const Key('placementReactionVisible')), findsNothing);
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      final reaction = find.byKey(const Key('placementReactionVisible'));
      final l = AppLocalizations.of(
        tester.element(find.byType(PlacementTestView)),
      );
      expect(
        find.descendant(of: reaction, matching: find.text(l.setupCoachReady)),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('placementSubmitAnswerButton')).hitTestable(),
        findsNothing,
      );
      await captureNavigation(
        tester,
        capture,
        'placement-shared-${config.$1}-greeting',
      );
      await _dismissReaction(tester);
      final bloc = tester
          .element(find.byKey(const Key('placementQuestionPrompt')))
          .read<PlacementTestBloc>();
      final stage = tester.element(
        find.byKey(const Key('placementQuestionScroll')),
      );
      Future<void> answer() async {
        final selected = bloc.stream.firstWhere(
          (s) => s.selectedAnswer == 'went',
        );
        bloc.add(const PlacementAnswerChanged('went'));
        await selected;
        await tester.pump();
        await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
        await tester.pumpAndSettle();
      }

      for (var i = 0; i < 3; i++) {
        await answer();
        if (i < 2) expect(reaction, findsNothing);
      }
      expect(bloc.state.coach.correctStreak, 3);
      expect(
        tester.element(find.byKey(const Key('placementQuestionScroll'))),
        same(stage),
      );
      expect(
        find.descendant(
          of: reaction,
          matching: find.text(l.setupCoachStreak(3)),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<NexLingoMascot>(find.byType(NexLingoMascot)).state,
        NexLingoMascotState.celebrating,
      );
      await captureNavigation(
        tester,
        capture,
        'placement-shared-${config.$1}-celebrate',
      );
      await _dismissReaction(tester);
      for (var i = 0; i < 2; i++) {
        await answer();
        if (i == 0) expect(reaction, findsNothing);
      }
      expect(bloc.state.coach.wrongStreak, 2);
      expect(
        tester.widget<NexLingoMascot>(find.byType(NexLingoMascot)).state,
        NexLingoMascotState.encouraging,
      );
      expect(
        find.descendant(of: reaction, matching: find.text(l.setupCoachSupport)),
        findsOneWidget,
      );
      await captureNavigation(
        tester,
        capture,
        'placement-shared-${config.$1}-encourage',
      );
      await _dismissReaction(tester);
      await answer();
      expect(bloc.state.coach.correct, isNull);
      expect(reaction, findsNothing);
      expect(repo.submitCalls, 6);
      await tester.pumpPlacement(
        repo,
        language: config.$4,
        scale: config.$3,
        dark: config.$1 > 600,
        captureKey: capture,
        useSetupHost: true,
      );
      await tester.pump();
      expect(reaction, findsNothing);
      expect(repo.startCalls, 1);
      await answer();
      expect(bloc.state.status, PlacementTestStatus.result);
      expect(reaction, findsOneWidget);
      expect(repo.submitCalls, 7);
      await _dismissReaction(tester);
      expect(
        find.byKey(const Key('placementContinueToGoalButton')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('resumed question greets once; failed submit never celebrates', (
    tester,
  ) async {
    final repo = _PlacementRepositorySpy(
      submitResult: Future.value(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        ),
      ),
    );
    await tester.pumpPlacement(
      repo,
      useSetupHost: true,
      destinationKind: AccountSetupDestinationKind.placementResume,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('placementReactionVisible')), findsOneWidget);
    await _dismissReaction(tester);
    await tester.tap(find.text('went'));
    await tester.pump();
    expect(find.byKey(const Key('placementReactionVisible')), findsNothing);
    await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('placementReactionVisible')), findsNothing);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(repo.submitCalls, 1);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'listening can stop before play Future completes and stops on question change',
    (tester) async {
      tester.view.physicalSize = const Size(390, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final capture = GlobalKey();
      final playback = _ControlledPlayback();
      addTearDown(playback.states.close);
      final repository = _PlacementRepositorySpy(
        startQuestion: _question(type: PlacementQuestionType.listening),
        submitQuestion: _question(
          id: 2,
          index: 2,
          type: PlacementQuestionType.listening,
          audioUrl: 'https://example.test/second.mp3',
        ),
      );
      await tester.pumpPlacement(
        repository,
        playback: playback,
        language: 'vi',
        captureKey: capture,
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await _dismissReaction(tester);
      final action = find.byKey(const Key('placementPlayListeningAudioButton'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(playback.plays, 1);
      expect(playback.pending.single.isCompleted, false);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(44));
      await captureNavigation(tester, capture, 'listening-playing-390');
      expect(
        find.descendant(of: action, matching: find.byIcon(Icons.stop_rounded)),
        findsOneWidget,
      );
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(playback.stops, 1);
      expect(
        find.descendant(
          of: action,
          matching: find.byIcon(Icons.play_arrow_rounded),
        ),
        findsOneWidget,
      );
      expect(repository.submitCalls, 0);
      await tester.tap(action);
      await tester.pumpAndSettle();
      final bloc = tester
          .element(find.byKey(const Key('placementQuestionPrompt')))
          .read<PlacementTestBloc>();
      final selected = bloc.stream.firstWhere(
        (s) => s.selectedAnswer == 'went',
      );
      bloc.add(const PlacementAnswerChanged('went'));
      await selected;
      await tester.pump();
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(action);
      expect(
        find.descendant(
          of: action,
          matching: find.byIcon(Icons.play_arrow_rounded),
        ),
        findsOneWidget,
      );
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(playback.plays, 3);
      expect(playback.stops, 2);
      expect(playback.pauses, 0);
      await tester.pumpWidget(const SizedBox());
      expect(playback.stops, 3);
    },
  );
  testWidgets(
    'late audio load failure cannot affect the next question or its playback',
    (tester) async {
      final playback = _ControlledPlayback(loadingOnly: true);
      addTearDown(playback.states.close);
      await tester.pumpPlacement(
        _PlacementRepositorySpy(
          startQuestion: _question(type: PlacementQuestionType.listening),
          submitQuestion: _question(
            id: 2,
            type: PlacementQuestionType.listening,
          ),
        ),
        playback: playback,
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await _dismissReaction(tester);
      final action = find.byKey(const Key('placementPlayListeningAudioButton'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(playback.pending.single.isCompleted, false);
      expect(
        find.descendant(of: action, matching: find.byIcon(Icons.stop_rounded)),
        findsOneWidget,
      );
      final bloc = tester
          .element(find.byKey(const Key('placementQuestionPrompt')))
          .read<PlacementTestBloc>();
      final selected = bloc.stream.firstWhere(
        (s) => s.selectedAnswer == 'went',
      );
      bloc.add(const PlacementAnswerChanged('went'));
      await selected;
      await tester.pump();
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      expect(playback.stops, 1);
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      playback.pending.first.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.server, message: 'late audio error'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('late audio error'), findsNothing);
      expect(
        find.descendant(of: action, matching: find.byIcon(Icons.stop_rounded)),
        findsOneWidget,
      );
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(playback.stops, 2);
      playback.pending.last.complete(const Result.success(null));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: action,
          matching: find.byIcon(Icons.play_arrow_rounded),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'one real Rive controller survives answer selection and next question',
    (tester) async {
      await tester.pumpPlacement(
        _PlacementRepositorySpy(),
        reducedMotion: false,
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pump();
      await tester.pump();
      final artboard = find.byType(
        rive.RiveArtboardWidget,
        skipOffstage: false,
      );
      // Poll native readiness with a bound, not animation settlement or a fixed delay.
      for (var i = 0; i < 100 && artboard.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(artboard, findsOneWidget);
      final controller =
          tester.widget<rive.RiveArtboardWidget>(artboard).painter
              as MascotController;
      final bloc = tester
          .element(find.byKey(const Key('placementQuestionPrompt')))
          .read<PlacementTestBloc>();
      final selected = bloc.stream.firstWhere(
        (s) => s.selectedAnswer == 'went',
      );
      bloc.add(const PlacementAnswerChanged('went'));
      await selected;
      await tester.pump();
      expect(
        tester.widget<rive.RiveArtboardWidget>(artboard).painter,
        same(controller),
      );
      await _dismissReaction(tester);
      final next = bloc.stream.firstWhere((s) => s.question?.id == 2);
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await next;
      await tester.pump();
      expect(find.byType(NexLingoMascot, skipOffstage: false), findsOneWidget);
      expect(artboard, findsOneWidget);
      expect(
        tester.widget<rive.RiveArtboardWidget>(artboard).painter,
        same(controller),
      );
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpWidget(const SizedBox());
      expect(controller.active, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  for (final exit in [false, true]) {
    testWidgets(
      'audio stops when ${exit ? 'exiting to intro' : 'showing results'}',
      (tester) async {
        final playback = _ControlledPlayback();
        addTearDown(playback.states.close);
        await tester.pumpPlacement(
          _PlacementRepositorySpy(
            startQuestion: _question(type: PlacementQuestionType.listening),
            submitQuestion: _question(isCompleted: true),
          ),
          playback: playback,
        );
        await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
        await tester.pumpAndSettle();
        await _dismissReaction(tester);
        await tester.tap(
          find.byKey(const Key('placementPlayListeningAudioButton')),
        );
        await tester.pumpAndSettle();
        if (exit) {
          await tester.tap(find.byKey(const Key('placementCloseButton')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('placementExitConfirmButton')));
        } else {
          final bloc = tester
              .element(find.byKey(const Key('placementQuestionPrompt')))
              .read<PlacementTestBloc>();
          final selected = bloc.stream.firstWhere(
            (s) => s.selectedAnswer == 'went',
          );
          bloc.add(const PlacementAnswerChanged('went'));
          await selected;
          await tester.pump();
          await tester.tap(
            find.byKey(const Key('placementSubmitAnswerButton')),
          );
        }
        await tester.pumpAndSettle();
        expect(playback.stops, 1);
        expect(playback.pending.single.isCompleted, true);
        expect(
          find.byKey(
            Key(exit ? 'placementIntroCard' : 'placementCefrLevelText'),
          ),
          findsOneWidget,
        );
        if (!exit) {
          expect(
            find.byKey(const Key('placementReactionVisible')),
            findsOneWidget,
          );
        }
      },
    );
  }

  for (final width in [320.0, 360.0, 390.0, 430.0, 720.0]) {
    for (final type in PlacementQuestionType.values.where(
      (t) => t != PlacementQuestionType.unknown,
    )) {
      testWidgets(
        'question frame $type at $width with large text and keyboard',
        (tester) async {
          tester.view.physicalSize = Size(width, 740);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetViewInsets);
          final capture = GlobalKey();
          await tester.pumpPlacement(
            _PlacementRepositorySpy(startQuestion: _question(type: type)),
            language: width == 430 ? 'en' : 'vi',
            scale: 1.6,
            dark: width == 430,
            captureKey: capture,
            useSetupHost: true,
          );
          await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
          await tester.pumpAndSettle();
          await _dismissReaction(tester);
          final submit = find.byKey(const Key('placementSubmitAnswerButton'));
          if (type == PlacementQuestionType.fillBlank) {
            final input = find.byKey(const Key('placementFreeTextAnswerField'));
            await tester.ensureVisible(input);
            await tester.enterText(input, 'went');
            tester.view.viewInsets = const FakeViewPadding(bottom: 280);
            await tester.pumpAndSettle();
            expect(tester.getRect(submit).bottom, lessThanOrEqualTo(460));
          }
          expect(submit.hitTestable(), findsOneWidget);
          expect(find.byType(NexLingoMascot), findsNothing);
          expect(find.byKey(const Key('placementCoachMessage')), findsNothing);
          expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
          if (type == PlacementQuestionType.readingComprehension) {
            expect(
              find.byKey(const Key('placementReadingCard')),
              findsOneWidget,
            );
            expect(
              find.byKey(const Key('placementReadingInstruction')),
              findsOneWidget,
            );
          }
          expect(tester.takeException(), isNull);
          await captureNavigation(
            tester,
            capture,
            'placement-${type.name}-$width',
          );
        },
      );
    }
  }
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
        expect(
          tester.widget<Text>(find.text(title)).style?.fontSize,
          AppTheme.light().textTheme.titleLarge!.fontSize,
        );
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
        await _dismissReaction(tester);
        final title = tester.widget<Text>(
          find.byKey(const Key('placementHeaderTitle')),
        );
        final prompt = tester.widget<Text>(
          find.byKey(const Key('placementQuestionPrompt')),
        );
        expect(
          title.style?.fontSize,
          AppTheme.light().textTheme.titleMedium!.fontSize,
        );
        expect(
          prompt.style?.fontSize,
          AppTheme.light().textTheme.titleLarge!.fontSize,
        );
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
        expect(tester.getSize(start), const Size.square(64));
        expect(tester.widget<IconButton>(start).tooltip, isNotEmpty);
        expect(
          tester.widget<IconButton>(start).style!.backgroundColor!.resolve({}),
          AppColors.primary,
        );
        expect(
          tester.widget<IconButton>(start).style!.foregroundColor!.resolve({}),
          AppColors.onPrimary,
        );
        await tester.tap(start);
        await tester.pumpAndSettle();
        final stop = find.byKey(const Key('placementStopRecordingButton'));
        await capture('record-active', stop);
        expect(tester.getSize(stop), const Size.square(64));
        expect(
          tester.widget<IconButton>(stop).style!.backgroundColor!.resolve({}),
          AppColors.primary,
        );
        expect(
          tester.widget<IconButton>(stop).style!.foregroundColor!.resolve({}),
          AppColors.onPrimary,
        );
        final discard = find.byKey(const Key('placementCancelRecordingButton'));
        expect(discard, findsNothing);
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        await tester.tap(stop);
        await tester.pumpAndSettle();
        final retake = find.byKey(const Key('placementRetakeRecordingButton'));
        await capture('record-ready', submit);
        expect(tester.getSize(retake), const Size.square(48));
        expect(tester.widget<IconButton>(retake).tooltip, isNotEmpty);
        expect(discard, findsOneWidget);
        for (final control in [retake, discard]) {
          final surface = tester.widget<Material>(
            find.descendant(of: control, matching: find.byType(Material)),
          );
          expect(surface.color, anyOf(isNull, Colors.transparent));
          expect(
            (surface.shape! as OutlinedBorder).side.style,
            BorderStyle.none,
          );
        }
        expect(
          tester.getRect(discard).left,
          greaterThanOrEqualTo(tester.getRect(retake).right),
        );
        expect(
          tester.getRect(discard).center.dy,
          tester.getRect(retake).center.dy,
        );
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
        expect(tester.widget<IconButton>(discard).onPressed, isNull);
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        upload.complete(
          Result<PlacementQuestion>.success(_question(isCompleted: true)),
        );
        await tester.pumpAndSettle();
        expect(find.text('A2'), findsOneWidget);
        expect(
          find.byKey(const Key('placementReactionVisible')),
          findsOneWidget,
        );
        await _dismissReaction(tester);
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
          AppTheme.light().textTheme.headlineMedium!.fontSize,
        );
        await capture('result', continuation);
        expect(find.byType(NexLingoMascot), findsNothing);
        final skills = find.text(
          language == 'vi' ? 'Tổng quan kỹ năng' : 'Your skills',
        );
        await capture('result-skills', skills);
        await tester.tap(continuation);
        await tester.pump();
        expect(refreshCount, 1);
        expect(repository.completeCalls, 0);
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
        await tester.tap(find.byKey(const Key('onboardingGetStarted')));
        await tester.pumpAndSettle();
        final title = tester.widget<Text>(
          find.byKey(const Key('goalSurveyTitle')),
        );
        expect(
          title.style?.fontSize,
          AppTheme.light().textTheme.titleLarge!.fontSize,
        );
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
          'intro ${skip ? 'Skip' : 'Start'} uses shared notification $language $width/$scale',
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
            expect(find.byType(SetupOverviewCard), findsNWidgets(3));
            for (final card in tester.widgetList<SetupOverviewCard>(
              find.byType(SetupOverviewCard),
            )) {
              expect(
                find.descendant(
                  of: find.byWidget(card),
                  matching: find.text(card.label),
                ),
                findsOneWidget,
              );
            }
            final action = find.byKey(
              Key(skip ? 'placementSkipButton' : 'placementStartSurveyButton'),
            );
            await tester.ensureVisible(action);
            await tester.pumpAndSettle();
            final introBeforeFailure = tester.getRect(
              find.byKey(const Key('placementIntroCard')),
            );
            await tester.tap(action);
            await tester.pumpAndSettle();
            final banner = find.byKey(const Key('appNotificationBanner'));
            expect(banner, findsOneWidget);
            expect(find.byType(MaterialBanner), findsNothing);
            expect(find.textContaining('9999'), findsNothing);
            expect(find.textContaining('The server could not'), findsNothing);
            expect(
              tester.getRect(find.byKey(const Key('placementIntroCard'))),
              introBeforeFailure,
            );
            expect(tester.getRect(banner).top, greaterThanOrEqualTo(24));
            expect(
              find.byKey(const Key('appNotificationCloseButton')).hitTestable(),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
            await captureNavigation(
              tester,
              captureKey,
              'intro-${skip ? 'skip' : 'start'}-$language-$width-$scale',
            );
            await tester.tap(
              find.byKey(const Key('appNotificationCloseButton')),
            );
            await tester.pumpAndSettle();
            expect(banner, findsNothing);
            await tester.pumpPlacement(
              repository,
              language: language,
              scale: scale,
              captureKey: captureKey,
              useSetupHost: true,
            );
            await tester.pumpAndSettle();
            expect(banner, findsNothing);
            expect(repository.startCalls + repository.skipCalls, 1);
            await tester.ensureVisible(action);
            await tester.tap(action);
            await tester.pumpAndSettle();
            expect(banner, findsOneWidget);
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
      final skip = find.byKey(const Key('placementSkipButton'));
      expect(
        tester.widget<TextButton>(skip).style?.foregroundColor?.resolve({}),
        Theme.of(tester.element(skip)).colorScheme.primary,
      );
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
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(find.byKey(const Key('placementSkipButton')), findsNothing);
    await mount();
    await tester.pumpAndSettle();
    expect(repository.startCalls, 1);
    repository.startResult = Result.success(_question(id: 77, index: 7));
    await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
    await tester.pumpAndSettle();
    await _dismissReaction(tester);
    expect(repository.startCalls, 2);
    expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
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
    expect(repository.resultCalls, 0);
    expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);
    expect(find.byKey(const Key('placementSkipButton')), findsNothing);
  });

  for (final replaceNotification in [false, true]) {
    testWidgets(
      'leaving intro clears only its notification (replaced: $replaceNotification)',
      (tester) async {
        final repository = _PlacementRepositorySpy(
          startResult: const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'fixture',
            ),
          ),
        );
        await tester.pumpPlacement(repository, useSetupHost: true);
        await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
        await tester.pumpAndSettle();
        await _dismissReaction(tester);
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        if (replaceNotification) {
          AppNotification.showSuccess(message: 'Another operation succeeded');
          await tester.pumpAndSettle();
        }
        final current = AppNotification.listenable.value;
        await tester.pumpPlacement(
          repository,
          useSetupHost: true,
          destinationKind: AccountSetupDestinationKind.goalSurvey,
        );
        await tester.pumpAndSettle();
        expect(
          AppNotification.listenable.value,
          replaceNotification ? same(current) : isNull,
        );
        expect(
          find.byKey(const Key('appNotificationBanner')),
          replaceNotification ? findsOneWidget : findsNothing,
        );
        expect(repository.startCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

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
      expect(repository.resultCalls, 0);
      expect(repository.completeCalls, 0);
      expect(repository.submitCalls, 0);
      expect(repository.skipCalls, 0);
      expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsNothing);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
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
      var retries = 0;
      await tester.pumpAccountSetupUnsupported(onRetry: () => retries++);

      expect(find.byKey(const Key('onboardingHubCheckAgain')), findsOneWidget);
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      expect(find.textContaining('UNKNOWN_STEP'), findsNothing);
      expect(find.byKey(const Key('onboardingRecoveryHub')), findsOneWidget);
      await tester.tap(find.byKey(const Key('onboardingHubCheckAgain')));
      expect(retries, 1);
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

  testWidgets(
    'skip keeps intro and selected-button spinner until status resolves',
    (tester) async {
      final pending = Completer<Result<void>>();
      final repository = _PlacementRepositorySpy()
        ..skipPending = pending.future;
      var refreshes = 0;
      void refresh() => refreshes++;
      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: refresh,
      );
      final intro = tester.element(find.byKey(const Key('placementIntroCard')));
      final skip = find.byKey(const Key('placementSkipButton'));
      final start = find.byKey(const Key('placementStartSurveyButton'));
      await tester.tap(skip);
      await tester.pump();
      expect(
        find.descendant(
          of: skip,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      pending.complete(const Result.success(null));
      await tester.pump();
      await tester.pumpPlacement(
        repository,
        isRefreshing: true,
        onSetupStatusRefreshRequested: refresh,
      );
      expect(
        tester.element(find.byKey(const Key('placementIntroCard'))),
        same(intro),
      );
      expect(
        find.descendant(
          of: skip,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<TextButton>(skip).onPressed, isNull);
      expect(find.byKey(const Key('placementCefrLevelText')), findsNothing);
      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: refresh,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await tester.tap(skip);
      await tester.pump();
      expect(refreshes, 2);
      expect(repository.skipCalls, 1);
      expect(repository.resultCalls, 0);
    },
  );

  for (final cause in [
    OnboardingFailure.questionMismatch,
    OnboardingFailure.roadmapGenerating,
  ]) {
    testWidgets('placement retains question during $cause recovery', (
      tester,
    ) async {
      final submit = Completer<Result<PlacementQuestion>>();
      final resume = Completer<Result<PlacementQuestion>>();
      final repository = _PlacementRepositorySpy(submitResult: submit.future);
      var refreshes = 0;
      void refresh() => refreshes++;
      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: refresh,
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await _dismissReaction(tester);
      await tester.tap(find.text('went'));
      await tester.pump();
      final question = tester.element(
        find.byKey(const Key('placementQuestionPrompt')),
      );
      final button = find.byKey(const Key('placementSubmitAnswerButton'));
      repository.startPending = resume.future;
      await tester.tap(button);
      await tester.pump();
      submit.complete(
        Result.failure(
          AppFailure(
            code: AppErrorCode.server,
            message: 'fixture',
            cause: cause,
          ),
        ),
      );
      await tester.pump();
      if (cause == OnboardingFailure.roadmapGenerating) {
        await tester.pumpPlacement(
          repository,
          isRefreshing: true,
          onSetupStatusRefreshRequested: refresh,
        );
      }
      expect(
        tester.element(find.byKey(const Key('placementQuestionPrompt'))),
        same(question),
      );
      expect(find.byKey(const Key('placementIntroCard')), findsNothing);
      expect(
        find.descendant(
          of: button,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      if (cause == OnboardingFailure.questionMismatch) {
        expect(repository.startCalls, 2);
        resume.complete(Result.success(_question(id: 2, index: 2)));
        await tester.pumpAndSettle();
        expect(refreshes, 0);
      } else {
        await tester.pumpPlacement(
          repository,
          onSetupStatusRefreshRequested: refresh,
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<IconButton>(find.byKey(const Key('placementCloseButton')))
              .onPressed,
          isNull,
        );
        await tester.binding.handlePopRoute();
        await tester.pump();
        expect(find.byKey(const Key('placementExitDialog')), findsNothing);
        expect(
          tester.element(find.byKey(const Key('placementQuestionPrompt'))),
          same(question),
        );
        await tester.tap(button);
        await tester.pump();
        expect(refreshes, 2);
        expect(repository.startCalls, 1);
      }
      expect(repository.submitCalls, 1);
    });
  }

  testWidgets(
    'placement state survives host status error and intro-to-resume resolution',
    (tester) async {
      final repository = _PlacementRepositorySpy();
      await tester.pumpPlacement(repository, useSetupHost: true);
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await _dismissReaction(tester);
      await tester.tap(find.text('went'));
      await tester.pump();
      final state = tester.state(find.byType(PlacementTestView));
      await tester.pumpPlacement(
        repository,
        useSetupHost: true,
        destinationKind: AccountSetupDestinationKind.placementResume,
        statusFailure: const AppFailure(
          code: AppErrorCode.timeout,
          message: 'fixture',
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(PlacementTestView)), same(state));
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(repository.startCalls, 1);
      await tester.pumpPlacement(
        repository,
        useSetupHost: true,
        destinationKind: AccountSetupDestinationKind.placementResume,
      );
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(PlacementTestView)), same(state));
      expect(repository.startCalls, 1);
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

  testWidgets('discard finished recording restores idle without submitting', (
    tester,
  ) async {
    final recorder = _StubAudioRecordingRepository();
    final repository = _PlacementRepositorySpy(
      startQuestion: _question(type: PlacementQuestionType.pronunciation),
    );
    await tester.pumpPlacement(repository, recorder: recorder);
    await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
    await tester.pumpAndSettle();
    await _dismissReaction(tester);
    for (final key in [
      'placementStartRecordingButton',
      'placementStopRecordingButton',
      'placementCancelRecordingButton',
    ]) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    expect(recorder.deletedPaths, ['recording.wav']);
    expect(repository.submitCalls, 0);
    expect(
      find.byKey(const Key('placementStartRecordingButton')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('placementCancelRecordingButton')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('placementRetakeRecordingButton')),
      findsNothing,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('placementSubmitAnswerButton')),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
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
      await _dismissReaction(tester);
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);
      expect(refreshCount, 0);
      await _dismissReaction(tester);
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
      await _dismissReaction(tester);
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
        findsNothing,
      );
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 4500));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      expect(repository.submitCalls, 1);
      // Changing an answer does not re-open a dismissed error or send a POST.
      await tester.tap(find.text('goed'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      expect(repository.submitCalls, 1);
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      expect(repository.submitCalls, 2);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('placementCloseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('placementExitConfirmButton')));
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
      await _dismissReaction(tester);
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
      await _dismissReaction(tester);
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
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.textContaining('9999'), findsNothing);
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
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
    AudioPlaybackRepository? playback,
    SessionBloc? session,
    String language = 'en',
    double scale = 1,
    GlobalKey? captureKey,
    bool useSetupHost = false,
    bool reducedMotion = true,
    bool dark = false,
    bool isRefreshing = false,
    AppFailure? statusFailure,
    AccountSetupDestinationKind destinationKind =
        AccountSetupDestinationKind.placementIntro,
  }) async {
    await pumpWidget(
      MaterialApp(
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: captureKey,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reducedMotion,
            ),
            child: AppNotificationHost(
              child: session == null
                  ? child!
                  : BlocProvider<SessionBloc>.value(
                      value: session,
                      child: child!,
                    ),
            ),
          ),
        ),
        home: useSetupHost
            ? AccountSetupPage(
                destination: AccountSetupDestination(
                  kind: destinationKind,
                  isRefreshing: isRefreshing,
                  failure: statusFailure,
                ),
                onboardingRepository: FakeOnboardingRepository(),
                goalSurveyRepository: const _StubGoalSurveyRepository(),
                placementTestRepository: repository,
                audioPlaybackRepository:
                    playback ?? const _StubAudioPlaybackRepository(),
                audioRecordingRepository:
                    recorder ?? _StubAudioRecordingRepository(),
                onRetry: onSetupStatusRefreshRequested ?? () {},
                onCompleted: () {},
              )
            : Scaffold(
                body: SafeArea(
                  child: PlacementTestView(
                    isRefreshing: isRefreshing,
                    repository: repository,
                    audioPlaybackRepository:
                        playback ?? const _StubAudioPlaybackRepository(),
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

  Future<void> pumpAccountSetupUnsupported({
    required VoidCallback onRetry,
  }) async {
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
          onRetry: onRetry,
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
      deleteAccount: DeleteAccountUseCase(auth),
      logout: LogoutUseCase(auth),
      accountSetupResolver: AccountSetupResolver(
        repository: FakeOnboardingRepository(),
        cache: cache,
      ),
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
  Future<Result<void>>? skipPending;
  int startCalls = 0;
  int skipCalls = 0;
  int submitCalls = 0;
  int completeCalls = 0;
  int resultCalls = 0;
  final submitQuestions = <PlacementQuestion>[];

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
    return skipPending ?? skipResult ?? const Result<void>.success(null);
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
    if (submitQuestions.isNotEmpty) {
      return Future.value(Result.success(submitQuestions.removeAt(0)));
    }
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
  String? audioUrl,
  bool? previousCorrect,
  String? previousExplanation,
  String? passage,
  String? instruction,
  bool freeText = false,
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
      passage: type == PlacementQuestionType.readingComprehension
          ? passage ??
                List.filled(
                  8,
                  'Mina studies English each evening. She reads a short story and practises new words with her friends.',
                ).join(' ')
          : null,
      audioUrl: type == PlacementQuestionType.listening
          ? audioUrl ?? 'https://example.test/fixture.mp3'
          : null,
      word: 'hello',
      ipaTranscription: type == PlacementQuestionType.pronunciation
          ? '/həˈləʊ/'
          : null,
      instruction: instruction,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers:
        freeText ||
            type == PlacementQuestionType.fillBlank ||
            type == PlacementQuestionType.pronunciation
        ? const []
        : const <PlacementAnswer>[
            PlacementAnswer(id: '0', label: 'A', value: 'went'),
            PlacementAnswer(id: '1', label: 'B', value: 'goed'),
          ],
    progress: PlacementProgress(current: index, total: 12),
    previousAnswerCorrect: previousCorrect,
    previousExplanation: previousExplanation,
    isCompleted: isCompleted,
    result: result ?? (isCompleted ? _placementResult() : null),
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

final class _ControlledPlayback implements AudioPlaybackRepository {
  _ControlledPlayback({this.loadingOnly = false});
  final bool loadingOnly;
  final states = StreamController<PlaybackState>.broadcast();
  final pending = <Completer<Result<void>>>[];
  int plays = 0, pauses = 0, stops = 0;
  @override
  Stream<PlaybackState> get playbackState => states.stream;
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Future<Result<void>> playFromUrl(String url) async {
    plays++;
    final completion = Completer<Result<void>>();
    pending.add(completion);
    states.add(loadingOnly ? PlaybackState.loading : PlaybackState.playing);
    return completion.future;
  }

  @override
  Future<Result<void>> playFromFile(String path) => playFromUrl(path);
  @override
  Future<Result<void>> pause() async {
    pauses++;
    states.add(PlaybackState.paused);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> stop() async {
    stops++;
    if (!loadingOnly) {
      for (final completion in pending.where((p) => !p.isCompleted)) {
        completion.complete(const Result.success(null));
      }
    }
    return const Result.success(null);
  }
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

Future<void> _dismissReaction(WidgetTester tester) async {
  final close = find.byKey(const Key('placementDismissReaction'));
  if (close.evaluate().isNotEmpty) {
    await tester.tap(close);
    await tester.pump();
  }
}
