import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_practice_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

import 'pronunciation_learning_widget_test_app.dart';

void main() {
  tearDown(AppNotification.removeCurrent);
  testWidgets('renders loading target while detail is pending', (tester) async {
    final detailCompleter = Completer<Result<IpaPhonemeDetail>>();
    final repository = FakePronunciationLearningRepository(
      detailResult: detailCompleter.future,
    );

    await pumpIpaPractice(tester, repository: repository);

    expect(find.byKey(const Key('ipaPracticeLoadingTarget')), findsOneWidget);
  });

  testWidgets('permission permanently denied shows settings action', (
    tester,
  ) async {
    final permissionRepository = FakePermissionRepository.permanentlyDenied();

    await pumpIpaPractice(tester, permissionRepository: permissionRepository);
    await tester.pumpAndSettle();

    expect(find.text('Microphone Permission Not Available'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Open Settings'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Open Settings'));
    await tester.pump();

    expect(permissionRepository.openSettingsCalls, 1);
  });

  testWidgets('ready state renders verified IPA target and record action', (
    tester,
  ) async {
    await pumpIpaPractice(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaPracticeReady')), findsOneWidget);
    expect(find.text('/i:/'), findsOneWidget);
    expect(find.text('Long ee'), findsOneWidget);
    expect(find.text('Sound #1'), findsNothing);
    expect(find.text('sheep'), findsOneWidget);
    expect(find.text('/shi:p/'), findsOneWidget);
    expect(find.text('Say this example'), findsOneWidget);
    expect(
      find.text('Record your version of the example word.'),
      findsOneWidget,
    );
    expect(find.text('Target sentence'), findsNothing);
    expect(
      find.byKey(const Key('ipaPracticeStartRecordingButton')),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(FilledButton, 'Start recording'),
      findsOneWidget,
    );
  });

  testWidgets(
    'invalid route renders localized copy without hardcoded validation text',
    (tester) async {
      await pumpIpaPractice(tester, phonemeId: -1);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaPracticeFailure')), findsOneWidget);
      expect(find.text('This practice link is not valid.'), findsOneWidget);
      expect(find.text('This IPA practice link is not valid.'), findsNothing);
      expect(
        find.text('This example does not belong to the selected IPA sound.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'target mismatch renders localized copy without hardcoded validation text',
    (tester) async {
      await pumpIpaPractice(tester, exampleWordId: 999);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaPracticeFailure')), findsOneWidget);
      expect(
        find.text('This example is not available for this IPA sound.'),
        findsOneWidget,
      );
      expect(
        find.text('This example does not belong to the selected IPA sound.'),
        findsNothing,
      );
    },
  );

  testWidgets('repository failures render generic target unavailable copy', (
    tester,
  ) async {
    await pumpIpaPractice(
      tester,
      repository: FakePronunciationLearningRepository(
        detailResult: Future<Result<IpaPhonemeDetail>>.value(
          const Result<IpaPhonemeDetail>.failure(
            AppFailure(
              code: AppErrorCode.server,
              message: 'raw backend timeout detail',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaPracticeFailure')), findsOneWidget);
    expect(
      find.text('This practice target could not be loaded.'),
      findsOneWidget,
    );
    expect(find.text('raw backend timeout detail'), findsNothing);
  });

  testWidgets(
    'practice result panel renders only backend-returned scoring fields',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: IpaPracticeResultPanel(
              result: const IpaPracticeResult(
                overallScore: 92,
                fluencyScore: 90,
                completenessScore: 91,
                stressCorrect: true,
                phonemeScores: <IpaPhonemeScore>[
                  IpaPhonemeScore(
                    phoneme: '/i:/',
                    accuracyScore: 94,
                    color: 'GREEN',
                  ),
                  IpaPhonemeScore(
                    phoneme: '/s/',
                    accuracyScore: 61,
                    color: 'ORANGE',
                  ),
                ],
              ),
              onPracticeAgain: () {},
              onDone: () {},
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('ipaPracticeResultPanel')), findsOneWidget);
      expect(find.text('Practice result'), findsOneWidget);
      expect(find.text('Overall score'), findsOneWidget);
      expect(find.text('92'), findsNWidgets(2));
      expect(find.text('Fluency score'), findsOneWidget);
      expect(find.text('90'), findsOneWidget);
      expect(find.text('Completeness score'), findsOneWidget);
      expect(find.text('91'), findsOneWidget);
      expect(find.text('Stress correct'), findsOneWidget);
      expect(find.text('Phoneme scores'), findsOneWidget);
      expect(find.text('/i:/'), findsOneWidget);
      expect(find.text('94'), findsOneWidget);
      expect(
        find.byKey(const Key('ipaAssessmentIndicator-GREEN')),
        findsOneWidget,
      );
      expect(find.text('/s/'), findsOneWidget);
      expect(find.text('61'), findsOneWidget);
      expect(
        find.byKey(const Key('ipaAssessmentIndicator-ORANGE')),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          RegExp('pass|fail|CEFR|mastery|correction', caseSensitive: false),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('recording state renders duration and amplitude', (tester) async {
    final recordingRepository = FakeAudioRecordingRepository();

    await pumpIpaPractice(tester, recordingRepository: recordingRepository);
    await tester.pumpAndSettle();

    await startActiveRecording(tester);
    recordingRepository.emitDuration(const Duration(seconds: 3));
    recordingRepository.emitAmplitude(0.65);
    await tester.pump();

    expect(find.byKey(const Key('ipaPracticeRecording')), findsOneWidget);
    expect(find.text('00:03'), findsOneWidget);
    expect(find.byKey(const Key('ipaPracticeAmplitude')), findsOneWidget);
  });

  testWidgets('recorded state shows play, record again, and submit controls', (
    tester,
  ) async {
    final recordingRepository = FakeAudioRecordingRepository();

    await pumpIpaPractice(tester, recordingRepository: recordingRepository);
    await tester.pumpAndSettle();

    await startActiveRecording(tester);
    expect(find.byKey(const Key('ipaPracticeRecording')), findsOneWidget);
    final bloc = BlocProvider.of<IpaPracticeBloc>(
      tester.element(find.byKey(const Key('ipaPracticeRecording'))),
    );
    expect(bloc.state.status, IpaPracticeStatus.recording);
    await stopActiveRecording(tester);

    expect(recordingRepository.stopCalls, 1);
    expect(find.byKey(const Key('ipaPracticeRecorded')), findsOneWidget);
    expect(
      find.byKey(const Key('ipaPracticePlayRecordingButton')),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Play'), findsOneWidget);
    expect(
      find.byKey(const Key('ipaPracticeRecordAgainButton')),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Redo'), findsOneWidget);
    expect(find.byKey(const Key('ipaPracticeSubmitButton')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Send'), findsOneWidget);
  });

  testWidgets('submit uploads recording and renders result in practice route', (
    tester,
  ) async {
    final submitCompleter = Completer<Result<IpaPracticeResult>>();
    final repository = FakePronunciationLearningRepository(
      submitResultFuture: submitCompleter.future,
    );

    await pumpIpaPractice(tester, repository: repository);
    await tester.pumpAndSettle();
    await recordAndStopPractice(tester);

    final submit = find.byKey(const Key('ipaPracticeSubmitButton'));
    final bounds = tester.getRect(submit);
    await tester.tap(submit);
    await tester.tap(submit);
    await tester.pump();

    expect(tester.getRect(submit), bounds);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(
      find.descendant(
        of: submit,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(find.text('Submitting recording'), findsNothing);
    for (final key in [
      'ipaPracticePlayRecordingButton',
      'ipaPracticeRecordAgainButton',
    ]) {
      expect(
        tester.widget<OutlinedButton>(find.byKey(Key(key))).onPressed,
        isNull,
      );
    }

    submitCompleter.complete(
      const Result<IpaPracticeResult>.success(
        IpaPracticeResult(
          overallScore: 92,
          fluencyScore: 90,
          completenessScore: 91,
          stressCorrect: true,
          phonemeScores: <IpaPhonemeScore>[],
        ),
      ),
    );
    await pumpUntilFound(
      tester,
      find.byKey(const Key('ipaPracticeResultPanel')),
    );

    expect(repository.practiceSubmissions, hasLength(1));
    expect(repository.practiceSubmissions.single.exampleWordId, 10);
    expect(repository.invalidatedPracticePhonemeIds, <int>[1]);
    expect(find.text('Practice result'), findsOneWidget);
    expect(find.text('Overall score'), findsOneWidget);
    expect(find.text('92'), findsNWidgets(2));
    expect(find.text('/i:/'), findsOneWidget);
  });

  testWidgets('assignment submits the server practice ID once', (tester) async {
    final resultIds = <int>[];
    final repository = FakePronunciationLearningRepository(
      submitResult: const IpaPracticeResult(
        practiceId: 72,
        overallScore: 92,
        phonemeScores: <IpaPhonemeScore>[],
      ),
    );
    await pumpIpaPractice(
      tester,
      repository: repository,
      onAssignmentResult: (resultRefId) async {
        resultIds.add(resultRefId);
        return const Result.success(null);
      },
    );
    await tester.pumpAndSettle();
    await recordAndStopPractice(tester);
    await tester.ensureVisible(
      find.byKey(const Key('ipaPracticeSubmitButton')),
    );
    await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
    await pumpUntilFound(
      tester,
      find.byKey(const Key('ipaPracticeResultPanel')),
    );
    await tester.pump();

    expect(resultIds, [72]);
    expect(repository.practiceSubmissions, hasLength(1));
  });

  testWidgets('assignment submits the server practice ID once', (tester) async {
    final resultIds = <int>[];
    final repository = FakePronunciationLearningRepository(
      submitResult: const IpaPracticeResult(
        practiceId: 72,
        overallScore: 92,
        phonemeScores: <IpaPhonemeScore>[],
      ),
    );
    await pumpIpaPractice(
      tester,
      repository: repository,
      onAssignmentResult: (resultRefId) async {
        resultIds.add(resultRefId);
        return const Result.success(null);
      },
    );
    await tester.pumpAndSettle();
    await recordAndStopPractice(tester);
    await tester.ensureVisible(
      find.byKey(const Key('ipaPracticeSubmitButton')),
    );
    await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
    await pumpUntilFound(
      tester,
      find.byKey(const Key('ipaPracticeResultPanel')),
    );
    await tester.pump();

    expect(resultIds, [72]);
    expect(repository.practiceSubmissions, hasLength(1));
  });

  testWidgets(
    'back during pending submit stays on practice without discard dialog',
    (tester) async {
      final submitCompleter = Completer<Result<IpaPracticeResult>>();
      final repository = FakePronunciationLearningRepository(
        submitResultFuture: submitCompleter.future,
      );
      await pumpIpaPracticeFromDetailRoute(tester, repository: repository);

      await tester.tap(find.text('open practice'));
      await tester.pumpAndSettle();
      await recordAndStopPractice(tester);

      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeSubmitButton')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
      await pumpUntilFound(
        tester,
        find.byKey(const Key('ipaPracticeSubmitting')),
      );

      try {
        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(repository.practiceSubmissions, hasLength(1));
        expect(find.byKey(const Key('ipaPracticeDiscardDialog')), findsNothing);
        expect(find.byKey(const Key('ipaPracticeSubmitting')), findsOneWidget);
        expect(find.byKey(const Key('ipaDetailRoute')), findsNothing);
      } finally {
        if (find
            .byKey(const Key('ipaPracticeDiscardDialog'))
            .evaluate()
            .isNotEmpty) {
          await tester.tap(
            find.byKey(const Key('ipaPracticeKeepPracticingButton')),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
        if (!submitCompleter.isCompleted) {
          submitCompleter.complete(
            const Result<IpaPracticeResult>.success(
              IpaPracticeResult(
                overallScore: 92,
                phonemeScores: <IpaPhonemeScore>[],
              ),
            ),
          );
        }
        await pumpUntilFound(
          tester,
          find.byKey(const Key('ipaPracticeResultPanel')),
        );
      }
    },
  );

  testWidgets(
    'rendered practice lifecycle states stay stable across viewports',
    (tester) async {
      final errors = await captureFlutterErrors(tester, () async {
        for (final configuration in <(Size, TextScaler)>[
          (const Size(320, 568), TextScaler.noScaling),
          (const Size(390, 844), TextScaler.noScaling),
          (const Size(390, 844), const TextScaler.linear(1.6)),
          (const Size(1024, 768), TextScaler.noScaling),
        ]) {
          final submitCompleter = Completer<Result<IpaPracticeResult>>();
          final repository = FakePronunciationLearningRepository(
            submitResultFuture: submitCompleter.future,
          );

          await resetPronunciationLearningWidgetTree(tester);
          await pumpIpaPractice(
            tester,
            repository: repository,
            size: configuration.$1,
            textScaler: configuration.$2,
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('ipaPracticeLoaded')), findsOneWidget);
          expect(find.byKey(const Key('ipaPracticeReady')), findsOneWidget);
          final startButton = find.byKey(
            const Key('ipaPracticeStartRecordingButton'),
          );
          await tester.ensureVisible(startButton);
          await tester.pump();
          await tester.tap(startButton.hitTestable());
          await pumpUntilFound(
            tester,
            find.byKey(const Key('ipaPracticeRecording')),
          );
          expect(find.byKey(const Key('ipaPracticeRecording')), findsOneWidget);
          expect(
            find.byKey(const Key('ipaPracticeStopRecordingButton')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('ipaPracticeCancelRecordingButton')),
            findsOneWidget,
          );

          await stopActiveRecording(tester);
          expect(find.byKey(const Key('ipaPracticeRecorded')), findsOneWidget);
          expect(
            find.byKey(const Key('ipaPracticePlayRecordingButton')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('ipaPracticeRecordAgainButton')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('ipaPracticeSubmitButton')),
            findsOneWidget,
          );

          await tester.ensureVisible(
            find.byKey(const Key('ipaPracticeSubmitButton')),
          );
          await tester.pump();
          await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
          await pumpUntilFound(
            tester,
            find.byKey(const Key('ipaPracticeSubmitting')),
          );
          expect(
            find.byKey(const Key('ipaPracticeSubmitting')),
            findsOneWidget,
          );

          submitCompleter.complete(
            const Result<IpaPracticeResult>.success(
              IpaPracticeResult(
                overallScore: 92,
                fluencyScore: 90,
                completenessScore: 91,
                stressCorrect: true,
                phonemeScores: <IpaPhonemeScore>[
                  IpaPhonemeScore(
                    phoneme: '/i:/',
                    accuracyScore: 94,
                    color: 'GREEN',
                  ),
                ],
              ),
            ),
          );
          await pumpUntilFound(
            tester,
            find.byKey(const Key('ipaPracticeResultPanel')),
          );
          expect(
            find.byKey(const Key('ipaPracticeAgainButton')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('ipaPracticeDoneButton')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('ipaAssessmentIndicator-GREEN')),
            findsOneWidget,
          );
        }
      });

      expect(errors, isEmpty);
    },
  );

  testWidgets('done returns from practice result to IPA detail route', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      submitResult: const IpaPracticeResult(
        overallScore: 92,
        phonemeScores: <IpaPhonemeScore>[],
      ),
    );
    await pumpIpaPracticeFromDetailRoute(tester, repository: repository);

    await tester.tap(find.text('open practice'));
    await tester.pumpAndSettle();
    await recordAndStopPractice(tester);
    await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
    await pumpUntilFound(
      tester,
      find.byKey(const Key('ipaPracticeResultPanel')),
    );

    await tester.ensureVisible(find.byKey(const Key('ipaPracticeDoneButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ipaPracticeDoneButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaDetailRoute')), findsOneWidget);
    expect(repository.invalidatedPracticePhonemeIds, <int>[1]);
  });

  testWidgets('back while recording asks before discarding', (tester) async {
    final recordingRepository = FakeAudioRecordingRepository();

    await pumpIpaPracticeRoute(
      tester,
      recordingRepository: recordingRepository,
    );
    await tester.pumpAndSettle();
    await startActiveRecording(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaPracticeDiscardDialog')), findsOneWidget);
    expect(recordingRepository.cancelCalls, 0);
  });

  testWidgets('route dispose deletes retained recording after safe leave', (
    tester,
  ) async {
    final recordingRepository = FakeAudioRecordingRepository(
      stoppedAudio: RecordedAudio(
        filePath: 'retained.wav',
        duration: const Duration(seconds: 2),
        format: AudioFormat.standard(),
      ),
    );
    final router = await pumpIpaPracticeRoute(
      tester,
      recordingRepository: recordingRepository,
    );
    await tester.pumpAndSettle();

    await startActiveRecording(tester);
    expect(find.byKey(const Key('ipaPracticeRecording')), findsOneWidget);
    final bloc = BlocProvider.of<IpaPracticeBloc>(
      tester.element(find.byKey(const Key('ipaPracticeRecording'))),
    );
    expect(bloc.state.status, IpaPracticeStatus.recording);
    await stopActiveRecording(tester);
    await pumpUntilFound(tester, find.byKey(const Key('ipaPracticeRecorded')));

    expect(recordingRepository.stopCalls, 1);
    router.go('/done');
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(Duration.zero);
    });

    expect(find.byKey(const Key('doneRoute')), findsOneWidget);
    await pumpUntil(
      tester,
      () => recordingRepository.deletedPaths.contains('retained.wav'),
    );
    expect(recordingRepository.deletedPaths, <String>['retained.wav']);
  });

  testWidgets(
    'post-recording result shows both student recording playback and reference audio playback',
    (tester) async {
      final playback = FakeAudioPlaybackRepository();
      final recording = FakeAudioRecordingRepository(
        stoppedAudio: RecordedAudio(
          filePath: 'student-sheep.wav',
          duration: const Duration(seconds: 2),
          format: AudioFormat.standard(),
        ),
      );
      final repository = FakePronunciationLearningRepository(
        submitResult: const IpaPracticeResult(
          practiceId: 77,
          exampleWordId: 10,
          phonemeId: 1,
          overallScore: 89,
          scoreLevel: 'GOOD',
          phonemeScores: <IpaPhonemeScore>[],
        ),
      );

      await pumpIpaPractice(
        tester,
        repository: repository,
        recordingRepository: recording,
        playbackRepository: playback,
        locale: const Locale('vi'),
      );
      await tester.pumpAndSettle();
      await recordAndStopPractice(tester);

      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeSubmitButton')),
      );
      await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
      await pumpUntilFound(
        tester,
        find.byKey(const Key('ipaPracticeResultPanel')),
      );

      expect(
        find.byKey(const Key('ipaResultPlayUserRecordingButton')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('ipaResultPlayReferenceAudioButton')),
        findsOneWidget,
      );
      expect(find.text('Nghe lại giọng bạn'), findsOneWidget);
      expect(find.text('Nghe mẫu chuẩn'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('ipaResultPlayUserRecordingButton')),
      );
      await tester.tap(
        find.byKey(const Key('ipaResultPlayUserRecordingButton')),
      );
      await tester.pump();
      expect(playback.playedFiles, contains('student-sheep.wav'));
      playback._playbackController.add(PlaybackState.playing);
      await tester.pumpAndSettle();
      expect(find.text('Dừng'), findsOneWidget);
      playback._playbackController.add(PlaybackState.completed);
      await tester.pumpAndSettle();
      expect(find.text('Nghe lại giọng bạn'), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('ipaResultPlayUserRecordingButton')),
      );
      await tester.pump();
      expect(playback.playedFiles, hasLength(2));
      playback._playbackController.add(PlaybackState.playing);
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('ipaResultPlayReferenceAudioButton')),
      );
      await tester.tap(
        find.byKey(const Key('ipaResultPlayReferenceAudioButton')),
      );
      await tester.pump();
      expect(
        playback.playedUrls,
        contains('https://audio.example.test/sheep.mp3'),
      );
      playback._playbackController.add(PlaybackState.playing);
      await tester.pumpAndSettle();
      expect(find.text('Dừng'), findsOneWidget);
      playback._playbackController.add(PlaybackState.completed);
      await tester.pumpAndSettle();
      expect(find.text('Nghe mẫu chuẩn'), findsOneWidget);
      expect(find.text('Dừng'), findsNothing);
    },
  );

  testWidgets(
    'error 8112 shows Vietnamese no-speech message, keeps practice context, and allows immediate retry',
    (tester) async {
      final recording = FakeAudioRecordingRepository();
      final repository = FakePronunciationLearningRepository(
        submitFailure: const AppFailure(
          code: AppErrorCode.validation,
          message: 'No speech detected',
          cause: IpaApiError(code: 8112, message: 'SPEAKING_AUDIO_NO_SPEECH'),
        ),
      );

      await pumpIpaPractice(
        tester,
        repository: repository,
        recordingRepository: recording,
        locale: const Locale('vi'),
      );
      await tester.pumpAndSettle();
      await recordAndStopPractice(tester);

      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeSubmitButton')),
      );
      await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
      await tester.pumpAndSettle();

      // Context stays intact; user sees exact Vietnamese guidance and can immediately re-record.
      expect(find.text('sheep'), findsOneWidget);
      expect(find.text('/i:/'), findsOneWidget);
      expect(
        find.text('Không phát hiện tiếng nói, bạn hãy nói to và rõ hơn nhé.'),
        findsWidgets,
      );

      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeRecordAgainButton')),
      );
      await tester.tap(find.byKey(const Key('ipaPracticeRecordAgainButton')));
      await pumpUntilFound(
        tester,
        find.byKey(const Key('ipaPracticeRecording')),
      );
      expect(recording.startCalls, 2);
    },
  );

  testWidgets(
    'error 6001 quota exceeded opens upgrade prompt and navigates to premium route',
    (tester) async {
      final repository = FakePronunciationLearningRepository(
        submitFailure: const AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Quota exceeded',
          cause: IpaApiError(code: 6001, message: 'AI_QUOTA_EXCEEDED'),
        ),
      );

      final router = await pumpIpaPracticeRoute(
        tester,
        repository: repository,
        locale: const Locale('vi'),
      );
      await tester.pumpAndSettle();
      await recordAndStopPractice(tester);

      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeSubmitButton')),
      );
      await tester.tap(find.byKey(const Key('ipaPracticeSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaQuotaDialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('ipaQuotaUpgradeButton')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.premium);
      expect(find.byKey(const Key('premiumRoute')), findsOneWidget);
    },
  );
}

Future<void> pumpIpaPractice(
  WidgetTester tester, {
  FakePronunciationLearningRepository? repository,
  FakeAudioRecordingRepository? recordingRepository,
  FakeAudioPlaybackRepository? playbackRepository,
  FakePermissionRepository? permissionRepository,
  int? phonemeId = 1,
  int? exampleWordId = 10,
  Future<Result<void>> Function(int resultRefId)? onAssignmentResult,
  Locale? locale,
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final screenKey = UniqueKey();
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      builder: (_, child) => AppNotificationHost(child: child!),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: textScaler),
        child: IpaPracticeScreen(
          key: screenKey,
          phonemeId: phonemeId,
          exampleWordId: exampleWordId,
          repository: repository ?? FakePronunciationLearningRepository(),
          recordingRepository:
              recordingRepository ?? FakeAudioRecordingRepository(),
          playbackRepository:
              playbackRepository ?? FakeAudioPlaybackRepository(),
          permissionRepository:
              permissionRepository ?? FakePermissionRepository.granted(),
          onAssignmentResult: onAssignmentResult,
        ),
      ),
    ),
  );
}

Future<GoRouter> pumpIpaPracticeRoute(
  WidgetTester tester, {
  FakePronunciationLearningRepository? repository,
  FakeAudioRecordingRepository? recordingRepository,
  FakeAudioPlaybackRepository? playbackRepository,
  FakePermissionRepository? permissionRepository,
  Future<Result<void>> Function(int resultRefId)? onAssignmentResult,
  Locale? locale,
}) async {
  final router = GoRouter(
    initialLocation: '/practice',
    routes: <RouteBase>[
      GoRoute(
        path: '/practice',
        builder: (context, state) => IpaPracticeScreen(
          phonemeId: 1,
          exampleWordId: 10,
          repository: repository ?? FakePronunciationLearningRepository(),
          recordingRepository:
              recordingRepository ?? FakeAudioRecordingRepository(),
          playbackRepository:
              playbackRepository ?? FakeAudioPlaybackRepository(),
          permissionRepository:
              permissionRepository ?? FakePermissionRepository.granted(),
          onAssignmentResult: onAssignmentResult,
        ),
      ),
      GoRoute(
        path: '/done',
        builder: (context, state) =>
            const Scaffold(body: SizedBox(key: Key('doneRoute'))),
      ),
      GoRoute(
        path: AppRoutes.premium,
        builder: (context, state) =>
            const Scaffold(body: SizedBox(key: Key('premiumRoute'))),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      locale: locale,
      theme: AppTheme.light(),
      builder: (_, child) => AppNotificationHost(child: child!),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  return router;
}

Future<GoRouter> pumpIpaPracticeFromDetailRoute(
  WidgetTester tester, {
  FakePronunciationLearningRepository? repository,
  FakeAudioRecordingRepository? recordingRepository,
  FakeAudioPlaybackRepository? playbackRepository,
  FakePermissionRepository? permissionRepository,
}) async {
  final router = GoRouter(
    initialLocation: '/detail',
    routes: <RouteBase>[
      GoRoute(
        path: '/detail',
        builder: (context, state) => Scaffold(
          body: Column(
            children: <Widget>[
              const SizedBox(key: Key('ipaDetailRoute')),
              TextButton(
                onPressed: () => context.push('/practice'),
                child: const Text('open practice'),
              ),
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/practice',
        builder: (context, state) => IpaPracticeScreen(
          phonemeId: 1,
          exampleWordId: 10,
          repository: repository ?? FakePronunciationLearningRepository(),
          recordingRepository:
              recordingRepository ?? FakeAudioRecordingRepository(),
          playbackRepository:
              playbackRepository ?? FakeAudioPlaybackRepository(),
          permissionRepository:
              permissionRepository ?? FakePermissionRepository.granted(),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  return router;
}

Future<void> recordAndStopPractice(WidgetTester tester) async {
  await startActiveRecording(tester);
  await stopActiveRecording(tester);
}

Future<void> startActiveRecording(WidgetTester tester) async {
  final startButton = find.byKey(const Key('ipaPracticeStartRecordingButton'));
  await tester.ensureVisible(startButton);
  await tester.pump();
  await tester.tap(startButton.hitTestable());
  await pumpUntilFound(tester, find.byKey(const Key('ipaPracticeRecording')));
}

Future<void> stopActiveRecording(WidgetTester tester) async {
  final stopButton = find.byKey(const Key('ipaPracticeStopRecordingButton'));
  await tester.ensureVisible(stopButton);
  await tester.pump();
  final hitTestableStopButton = stopButton.hitTestable();
  expect(hitTestableStopButton, findsOneWidget);
  final stopWidget = tester.widget<FilledButton>(hitTestableStopButton);
  expect(stopWidget.onPressed, isNotNull);
  await tester.runAsync(() async {
    stopWidget.onPressed!();
    await Future<void>.delayed(Duration.zero);
  });
  await pumpUntilFound(tester, find.byKey(const Key('ipaPracticeRecorded')));
}

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 20,
}) async {
  await pumpUntil(
    tester,
    () => finder.evaluate().isNotEmpty,
    maxPumps: maxPumps,
  );
  expect(finder, findsOneWidget);
}

Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  int maxPumps = 20,
}) async {
  for (var i = 0; i < maxPumps; i += 1) {
    await tester.runAsync(() async {
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump(const Duration(milliseconds: 50));
    if (condition()) {
      return;
    }
  }
  expect(condition(), isTrue);
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    Future<Result<IpaPhonemeDetail>>? detailResult,
    this.submitResultFuture,
    this.submitFailure,
    this.submitResult = const IpaPracticeResult(
      overallScore: 90,
      phonemeScores: <IpaPhonemeScore>[],
    ),
  }) : _detailResult =
           detailResult ??
           Future<Result<IpaPhonemeDetail>>.value(
             Result<IpaPhonemeDetail>.success(sampleIpaDetail()),
           );

  final Future<Result<IpaPhonemeDetail>> _detailResult;
  final Future<Result<IpaPracticeResult>>? submitResultFuture;
  final AppFailure? submitFailure;
  final IpaPracticeResult submitResult;
  final List<({int exampleWordId, RecordedAudio audio})> practiceSubmissions =
      <({int exampleWordId, RecordedAudio audio})>[];
  final List<int> invalidatedPracticePhonemeIds = <int>[];

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) => _detailResult;

  @override
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  }) async {
    practiceSubmissions.add((exampleWordId: exampleWordId, audio: audio));
    final resultFuture = submitResultFuture;
    if (resultFuture != null) {
      return resultFuture;
    }
    final failure = submitFailure;
    if (failure != null) {
      return Result<IpaPracticeResult>.failure(failure);
    }
    return Result<IpaPracticeResult>.success(submitResult);
  }

  @override
  void invalidateAfterPracticeSuccess({required int phonemeId}) {
    invalidatedPracticePhonemeIds.add(phonemeId);
  }

  @override
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  ) async {
    final location = request.directUrl ?? request.ttsUrl;
    if (location != null) {
      return Result.success(PlayableAudioSource.url(location));
    }
    return const Result.success(PlayableAudioSource.unavailable());
  }

  @override
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source) async {
    return const Result<void>.success(null);
  }
}

final class FakeAudioRecordingRepository implements AudioRecordingRepository {
  FakeAudioRecordingRepository({RecordedAudio? stoppedAudio})
    : _stoppedAudio =
          stoppedAudio ??
          RecordedAudio(
            filePath: 'recording.wav',
            duration: const Duration(seconds: 2),
            format: AudioFormat.standard(),
          );

  final RecordedAudio _stoppedAudio;
  final StreamController<Duration> _durationController =
      StreamController<Duration>.broadcast();
  final StreamController<double> _amplitudeController =
      StreamController<double>.broadcast();
  final List<String> deletedPaths = <String>[];
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;

  @override
  Stream<double> get amplitude => _amplitudeController.stream;

  @override
  Future<Result<void>> cancelRecording() async {
    cancelCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get recordingDuration => _durationController.stream;

  @override
  Future<Result<void>> startRecording() async {
    startCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    stopCalls += 1;
    return Result<RecordedAudio>.success(_stoppedAudio);
  }

  void emitDuration(Duration duration) => _durationController.add(duration);

  void emitAmplitude(double amplitude) => _amplitudeController.add(amplitude);
}

final class FakeAudioPlaybackRepository implements AudioPlaybackRepository {
  final StreamController<PlaybackState> _playbackController =
      StreamController<PlaybackState>.broadcast();
  final List<String> playedFiles = <String>[];
  final List<String> playedUrls = <String>[];
  int stopCalls = 0;

  @override
  Stream<PlaybackState> get playbackState => _playbackController.stream;

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    playedFiles.add(filePath);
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
  Future<Result<void>> stop() async {
    stopCalls += 1;
    return const Result<void>.success(null);
  }
}

final class FakePermissionRepository implements PermissionRepository {
  FakePermissionRepository({
    required this.checkedStatus,
    required this.requestedStatus,
  });

  factory FakePermissionRepository.granted() {
    return FakePermissionRepository(
      checkedStatus: MicrophonePermissionStatus.granted,
      requestedStatus: MicrophonePermissionStatus.granted,
    );
  }

  factory FakePermissionRepository.permanentlyDenied() {
    return FakePermissionRepository(
      checkedStatus: MicrophonePermissionStatus.permanentlyDenied,
      requestedStatus: MicrophonePermissionStatus.permanentlyDenied,
    );
  }

  final MicrophonePermissionStatus checkedStatus;
  final MicrophonePermissionStatus requestedStatus;
  int checkCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() async {
    checkCalls += 1;
    return Result<MicrophonePermissionStatus>.success(checkedStatus);
  }

  @override
  Future<Result<void>> openAppSettings() async {
    openSettingsCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<MicrophonePermissionStatus>>
  requestMicrophonePermission() async {
    requestCalls += 1;
    return Result<MicrophonePermissionStatus>.success(requestedStatus);
  }
}

IpaPhonemeDetail sampleIpaDetail() {
  return IpaPhonemeDetail(
    phoneme: IpaPhoneme(
      id: 1,
      symbol: '/i:/',
      type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
      name: const BackendLocalizedText(en: 'Long ee'),
    ),
    examples: const <IpaExampleWord>[
      IpaExampleWord(
        id: 10,
        word: 'sheep',
        ipaTranscription: '/shi:p/',
        audioUrl: 'https://audio.example.test/sheep.mp3',
      ),
    ],
  );
}
