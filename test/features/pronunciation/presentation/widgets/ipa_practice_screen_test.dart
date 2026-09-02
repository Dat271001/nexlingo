import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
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
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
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

  testWidgets('recording state renders duration and amplitude', (tester) async {
    final recordingRepository = FakeAudioRecordingRepository();

    await pumpIpaPractice(tester, recordingRepository: recordingRepository);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Start recording'));
    await tester.pump();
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

    await tester.tap(find.widgetWithText(FilledButton, 'Start recording'));
    await pumpUntilFound(tester, find.byKey(const Key('ipaPracticeRecording')));
    expect(find.byKey(const Key('ipaPracticeRecording')), findsOneWidget);
    final bloc = BlocProvider.of<IpaPracticeBloc>(
      tester.element(find.byKey(const Key('ipaPracticeRecording'))),
    );
    expect(bloc.state.status, IpaPracticeStatus.recording);
    final stopButton = find.widgetWithText(FilledButton, 'Stop recording');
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

    expect(recordingRepository.stopCalls, 1);
    expect(find.byKey(const Key('ipaPracticeRecorded')), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Play recording'),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Record again'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Submit for assessment'),
      findsOneWidget,
    );
  });

  testWidgets('back while recording asks before discarding', (tester) async {
    final recordingRepository = FakeAudioRecordingRepository();

    await pumpIpaPracticeRoute(
      tester,
      recordingRepository: recordingRepository,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Start recording'));
    await tester.pumpAndSettle();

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

    await tester.tap(find.widgetWithText(FilledButton, 'Start recording'));
    await pumpUntilFound(tester, find.byKey(const Key('ipaPracticeRecording')));
    expect(find.byKey(const Key('ipaPracticeRecording')), findsOneWidget);
    final bloc = BlocProvider.of<IpaPracticeBloc>(
      tester.element(find.byKey(const Key('ipaPracticeRecording'))),
    );
    expect(bloc.state.status, IpaPracticeStatus.recording);
    final stopButton = find.widgetWithText(FilledButton, 'Stop recording');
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
}

Future<void> pumpIpaPractice(
  WidgetTester tester, {
  FakePronunciationLearningRepository? repository,
  FakeAudioRecordingRepository? recordingRepository,
  FakeAudioPlaybackRepository? playbackRepository,
  FakePermissionRepository? permissionRepository,
  int? phonemeId = 1,
  int? exampleWordId = 10,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IpaPracticeScreen(
        phonemeId: phonemeId,
        exampleWordId: exampleWordId,
        repository: repository ?? FakePronunciationLearningRepository(),
        recordingRepository:
            recordingRepository ?? FakeAudioRecordingRepository(),
        playbackRepository: playbackRepository ?? FakeAudioPlaybackRepository(),
        permissionRepository:
            permissionRepository ?? FakePermissionRepository.granted(),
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
        ),
      ),
      GoRoute(
        path: '/done',
        builder: (context, state) =>
            const Scaffold(body: SizedBox(key: Key('doneRoute'))),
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
  }) : _detailResult =
           detailResult ??
           Future<Result<IpaPhonemeDetail>>.value(
             Result<IpaPhonemeDetail>.success(sampleIpaDetail()),
           );

  final Future<Result<IpaPhonemeDetail>> _detailResult;
  final List<({int exampleWordId, RecordedAudio audio})> practiceSubmissions =
      <({int exampleWordId, RecordedAudio audio})>[];

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) => _detailResult;

  @override
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  }) async {
    practiceSubmissions.add((exampleWordId: exampleWordId, audio: audio));
    return const Result<IpaPracticeResult>.failure(
      AppFailure(
        code: AppErrorCode.unknown,
        message: 'Task 10 owns practice submission.',
      ),
    );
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
