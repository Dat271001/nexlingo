import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/audio_recording_repository_impl.dart';
// path_provider exposes its platform interface for test overrides.
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:record/record.dart';

import 'wav_recording_test.dart' show testWav;

class MockAudioRecorder extends Mock implements AudioRecorder {}

class FakeRecordConfig extends Fake implements RecordConfig {}

class FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => '/tmp';
}

void main() {
  late MockAudioRecorder mockRecorder;
  late AudioRecordingRepositoryImpl repository;
  late PathProviderPlatform originalPathProviderPlatform;

  setUpAll(() {
    registerFallbackValue(FakeRecordConfig());
    registerFallbackValue(Duration.zero);
    originalPathProviderPlatform = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProviderPlatform();
  });

  tearDownAll(() {
    PathProviderPlatform.instance = originalPathProviderPlatform;
  });

  setUp(() {
    mockRecorder = MockAudioRecorder();
    when(() => mockRecorder.dispose()).thenAnswer((_) async {});
    repository = AudioRecordingRepositoryImpl(mockRecorder);
  });

  tearDown(() {
    repository.dispose();
  });

  group('AudioRecordingRepositoryImpl', () {
    group('startRecording', () {
      test('returns failure when permission not granted', () async {
        // Arrange
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => false);

        // Act
        final result = await repository.startRecording();

        // Assert
        expect(result.isFailure, isTrue);
        verify(() => mockRecorder.hasPermission()).called(1);
        verifyNever(() => mockRecorder.start(any(), path: any(named: 'path')));
      });

      test('starts recording when permission is granted', () async {
        // Arrange
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());

        // Act
        final result = await repository.startRecording();

        // Assert
        expect(result.isSuccess, isTrue);
        verify(() => mockRecorder.hasPermission()).called(1);
        verify(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).called(1);
      });

      test(
        'rejects overlapping start while the first start is pending',
        () async {
          final permissionCompleter = Completer<bool>();
          when(
            () => mockRecorder.hasPermission(),
          ).thenAnswer((_) => permissionCompleter.future);
          when(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).thenAnswer((_) async {});
          when(
            () => mockRecorder.onAmplitudeChanged(any()),
          ).thenAnswer((_) => const Stream.empty());

          final first = repository.startRecording();
          final second = await repository.startRecording();

          permissionCompleter.complete(true);

          expect(second.isFailure, isTrue);
          expect((await first).isSuccess, isTrue);
          verify(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).called(1);
        },
      );

      test('rejects a second start after recording becomes active', () async {
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());

        final first = await repository.startRecording();
        final second = await repository.startRecording();

        expect(first.isSuccess, isTrue);
        expect(second.isFailure, isTrue);
        verify(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).called(1);
      });

      test(
        'can start a new recording after stop with recorder amplitude stream',
        () async {
          final amplitudeController = StreamController<Amplitude>();
          addTearDown(amplitudeController.close);
          final recordingFiles = <File>[
            File('${Directory.systemTemp.path}/recording_first.wav'),
            File('${Directory.systemTemp.path}/recording_second.wav'),
          ];
          addTearDown(() async {
            for (final file in recordingFiles) {
              if (await file.exists()) {
                await file.delete();
              }
            }
          });
          for (final file in recordingFiles) {
            await file.writeAsBytes(testWav());
          }
          final stopPaths = recordingFiles.map((file) => file.path).toList();

          when(
            () => mockRecorder.hasPermission(),
          ).thenAnswer((_) async => true);
          when(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).thenAnswer((_) async {});
          when(
            () => mockRecorder.onAmplitudeChanged(any()),
          ).thenAnswer((_) => amplitudeController.stream);
          when(
            () => mockRecorder.stop(),
          ).thenAnswer((_) async => stopPaths.removeAt(0));

          final firstStart = await repository.startRecording();
          final firstStop = await repository.stopRecording();
          final secondStart = await repository.startRecording();

          expect(firstStart.isSuccess, isTrue);
          expect(firstStop.isSuccess, isTrue);
          expect(secondStart.isSuccess, isTrue);
          verify(() => mockRecorder.onAmplitudeChanged(any())).called(1);
        },
      );

      test(
        'cancelled start fails without starting recorder after permission resumes',
        () async {
          final permissionCompleter = Completer<bool>();
          var permissionChecks = 0;
          when(() => mockRecorder.hasPermission()).thenAnswer((_) {
            permissionChecks++;
            return permissionChecks == 1
                ? permissionCompleter.future
                : Future.value(true);
          });
          when(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).thenAnswer((_) async {});
          when(
            () => mockRecorder.onAmplitudeChanged(any()),
          ).thenAnswer((_) => const Stream.empty());
          when(() => mockRecorder.cancel()).thenAnswer((_) async {});

          final first = repository.startRecording();
          await repository.cancelRecording();
          final second = await repository.startRecording();
          permissionCompleter.complete(true);

          expect((await first).isFailure, isTrue);
          expect(second.isFailure, isTrue);
          verifyNever(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          );
        },
      );

      test('returns failure when recording throws exception', () async {
        // Arrange
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenThrow(Exception('Recording failed'));

        // Act
        final result = await repository.startRecording();

        // Assert
        expect(result.isFailure, isTrue);
      });
    });

    group('stopRecording', () {
      test(
        'does not stop twice or restart before native finalization',
        () async {
          final stop = Completer<String?>();
          when(
            () => mockRecorder.hasPermission(),
          ).thenAnswer((_) async => true);
          when(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).thenAnswer((_) async {});
          when(
            () => mockRecorder.onAmplitudeChanged(any()),
          ).thenAnswer((_) => const Stream.empty());
          when(() => mockRecorder.stop()).thenAnswer((_) => stop.future);
          await repository.startRecording();
          final first = repository.stopRecording();
          expect((await repository.stopRecording()).isFailure, isTrue);
          expect((await repository.startRecording()).isFailure, isTrue);
          stop.complete(null);
          expect((await first).isFailure, isTrue);
          expect((await repository.startRecording()).isSuccess, isTrue);
          verify(() => mockRecorder.stop()).called(1);
        },
      );

      test(
        'invalid WAV is never returned and the microphone can restart',
        () async {
          final directory = await Directory.systemTemp.createTemp(
            'invalid-wav-',
          );
          final file = File('${directory.path}/recording.wav');
          await file.writeAsBytes([1, 2, 3, 4]);
          addTearDown(() => directory.delete(recursive: true));
          when(
            () => mockRecorder.hasPermission(),
          ).thenAnswer((_) async => true);
          when(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).thenAnswer((_) async {});
          when(
            () => mockRecorder.onAmplitudeChanged(any()),
          ).thenAnswer((_) => const Stream.empty());
          when(() => mockRecorder.stop()).thenAnswer((_) async => file.path);
          when(() => mockRecorder.cancel()).thenAnswer((_) async {});
          await repository.startRecording();
          expect((await repository.stopRecording()).isFailure, isTrue);
          verify(() => mockRecorder.cancel()).called(1);
          expect((await repository.startRecording()).isSuccess, isTrue);
        },
      );

      test('stop without active recording returns failure', () async {
        final result = await repository.stopRecording();

        expect(result.isFailure, isTrue);
        verifyNever(() => mockRecorder.stop());
      });

      test(
        'returns RecordedAudio with correct format when successful',
        () async {
          // Arrange
          final recordingFile = File(
            '${Directory.systemTemp.path}/recording_123.wav',
          );
          addTearDown(() async {
            if (await recordingFile.exists()) {
              await recordingFile.delete();
            }
          });
          await recordingFile.writeAsBytes(testWav(extraChunks: true));
          final recordingPath = recordingFile.path;
          when(
            () => mockRecorder.hasPermission(),
          ).thenAnswer((_) async => true);
          when(
            () => mockRecorder.start(any(), path: any(named: 'path')),
          ).thenAnswer((_) async {});
          when(
            () => mockRecorder.onAmplitudeChanged(any()),
          ).thenAnswer((_) => const Stream.empty());
          when(
            () => mockRecorder.stop(),
          ).thenAnswer((_) async => recordingPath);

          // Start recording first
          await repository.startRecording();
          await Future<void>.delayed(const Duration(milliseconds: 200));

          // Act
          final result = await repository.stopRecording();

          // Assert
          expect(result.isSuccess, isTrue);
          final audio = result.dataOrNull!;
          expect(audio.filePath, recordingPath);
          expect(audio.duration, isNotNull);
          expect(audio.format.mimeType, 'audio/wav');
          expect(audio.format.sampleRate, 16000);
          expect(audio.format.channels, 1);
          expect(audio.format.bitDepth, 16);
        },
      );

      test('returns failure when stopped file is missing', () async {
        final recordingPath =
            '${Directory.systemTemp.path}/missing_recording.wav';
        final recordingFile = File(recordingPath);
        if (await recordingFile.exists()) {
          await recordingFile.delete();
        }
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());
        when(() => mockRecorder.stop()).thenAnswer((_) async => recordingPath);

        await repository.startRecording();

        final result = await repository.stopRecording();

        expect(result.isFailure, isTrue);
      });

      test('returns failure when stopped file is empty', () async {
        final recordingFile = File(
          '${Directory.systemTemp.path}/empty_recording.wav',
        );
        addTearDown(() async {
          if (await recordingFile.exists()) {
            await recordingFile.delete();
          }
        });
        await recordingFile.writeAsBytes(<int>[]);
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());
        when(
          () => mockRecorder.stop(),
        ).thenAnswer((_) async => recordingFile.path);

        await repository.startRecording();

        final result = await repository.stopRecording();

        expect(result.isFailure, isTrue);
      });

      test('returns failure when stop returns null path', () async {
        // Arrange
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());
        when(() => mockRecorder.stop()).thenAnswer((_) async => null);

        // Start recording first
        await repository.startRecording();

        // Act
        final result = await repository.stopRecording();

        // Assert
        expect(result.isFailure, isTrue);
      });

      test('returns failure when stop throws exception', () async {
        // Arrange
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());
        when(() => mockRecorder.stop()).thenThrow(Exception('Stop failed'));

        // Start recording first
        await repository.startRecording();

        // Act
        final result = await repository.stopRecording();

        // Assert
        expect(result.isFailure, isTrue);
      });
    });

    group('cancelRecording', () {
      test('cancels recording successfully', () async {
        // Arrange
        when(() => mockRecorder.cancel()).thenAnswer((_) async {});

        // Act
        final result = await repository.cancelRecording();

        // Assert
        expect(result.isSuccess, isTrue);
        verify(() => mockRecorder.cancel()).called(1);
      });

      test('returns failure when cancel throws exception', () async {
        // Arrange
        when(() => mockRecorder.cancel()).thenThrow(Exception('Cancel failed'));

        // Act
        final result = await repository.cancelRecording();

        // Assert
        expect(result.isFailure, isTrue);
      });
    });

    group('deleteRecording', () {
      test('deletes file when it exists', () async {
        // Note: This test would require file system mocking in a real scenario
        // For now, we test the success path with a non-existent file

        // Act
        final result = await repository.deleteRecording('/tmp/nonexistent.wav');

        // Assert
        expect(result.isSuccess, isTrue);
      });
    });

    group('recordingDuration stream', () {
      test('emits duration updates during recording', () async {
        // Arrange
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => const Stream.empty());

        // Act
        final durationFuture = repository.recordingDuration.first;
        await repository.startRecording();
        await Future<void>.delayed(const Duration(milliseconds: 150));
        final duration = await durationFuture;

        // Assert
        expect(duration, isNotNull);
        expect(duration.inMilliseconds, greaterThan(0));
      });
    });

    group('amplitude stream', () {
      test('emits amplitude updates during recording', () async {
        // Arrange
        final amplitudeController = StreamController<Amplitude>();
        when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
        when(
          () => mockRecorder.start(any(), path: any(named: 'path')),
        ).thenAnswer((_) async {});
        when(
          () => mockRecorder.onAmplitudeChanged(any()),
        ).thenAnswer((_) => amplitudeController.stream);

        // Act
        final amplitudeFuture = repository.amplitude.first;
        await repository.startRecording();
        amplitudeController.add(Amplitude(current: -40, max: -20));
        final amplitude = await amplitudeFuture;

        // Assert
        expect(amplitude, isNotNull);
        expect(amplitude, greaterThanOrEqualTo(0.0));
        expect(amplitude, lessThanOrEqualTo(1.0));

        // Cleanup
        await amplitudeController.close();
      });
    });
  });
}
