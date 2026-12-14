import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' as just_audio;
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/audio_playback_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';

class MockAudioPlayer extends Mock implements just_audio.AudioPlayer {}

void main() {
  late MockAudioPlayer mockPlayer;
  late AudioPlaybackRepositoryImpl repository;
  late StreamController<just_audio.PlayerState> playerStateController;
  late StreamController<Duration> positionController;

  setUp(() {
    mockPlayer = MockAudioPlayer();
    playerStateController =
        StreamController<just_audio.PlayerState>.broadcast();
    positionController = StreamController<Duration>.broadcast();

    when(
      () => mockPlayer.playerStateStream,
    ).thenAnswer((_) => playerStateController.stream);
    when(
      () => mockPlayer.positionStream,
    ).thenAnswer((_) => positionController.stream);
    when(() => mockPlayer.dispose()).thenAnswer((_) async {});

    repository = AudioPlaybackRepositoryImpl(mockPlayer);
  });

  tearDown(() {
    repository.dispose();
    playerStateController.close();
    positionController.close();
  });

  group('AudioPlaybackRepositoryImpl', () {
    test(
      'prepares native decoder once without playing, then reuses loaded file',
      () async {
        when(
          () => mockPlayer.setFilePath(any()),
        ).thenAnswer((_) async => const Duration(milliseconds: 10));
        when(() => mockPlayer.play()).thenAnswer((_) async {});
        when(() => mockPlayer.seek(Duration.zero)).thenAnswer((_) async {});
        await repository.prepare();
        await repository.prepare();
        final warmPath =
            verify(() => mockPlayer.setFilePath(captureAny())).captured.single
                as String;
        expect(warmPath, endsWith('silence.wav'));
        verifyNever(() => mockPlayer.play());
        await repository.playFromFile('/speech.mp3');
        await repository.playFromFile('/speech.mp3');
        verify(() => mockPlayer.setFilePath('/speech.mp3')).called(1);
        verify(() => mockPlayer.seek(Duration.zero)).called(1);
        verify(() => mockPlayer.play()).called(2);
      },
    );
    for (final fromFile in [false, true]) {
      test(
        'stop during ${fromFile ? 'file' : 'URL'} load prevents late playback',
        () async {
          final ready = Completer<Duration?>();
          when(
            () => mockPlayer.setUrl('https://example.test/a.mp3'),
          ).thenAnswer((_) => ready.future);
          when(
            () => mockPlayer.setFilePath('/a.mp3'),
          ).thenAnswer((_) => ready.future);
          when(() => mockPlayer.play()).thenAnswer((_) async {});
          when(() => mockPlayer.stop()).thenAnswer((_) async {});
          final pending = fromFile
              ? repository.playFromFile('/a.mp3')
              : repository.playFromUrl('https://example.test/a.mp3');
          await repository.stop();
          ready.complete(null);
          await pending;
          verifyNever(() => mockPlayer.play());
        },
      );
    }
    test(
      'completed native URL rewinds and replays without a second load',
      () async {
        const url = 'https://example.test/a.wav';
        when(
          () => mockPlayer.setUrl(url),
        ).thenAnswer((_) async => const Duration(seconds: 1));
        when(() => mockPlayer.play()).thenAnswer((_) async {});
        when(() => mockPlayer.pause()).thenAnswer((_) async {});
        when(() => mockPlayer.seek(Duration.zero)).thenAnswer((_) async {});
        await repository.playFromUrl(url);
        final completed = repository.playbackState.firstWhere(
          (e) => e == PlaybackState.completed,
        );
        playerStateController.add(
          just_audio.PlayerState(true, just_audio.ProcessingState.completed),
        );
        await completed;
        await repository.pause();
        verify(() => mockPlayer.seek(Duration.zero)).called(1);
        await repository.playFromUrl(url);
        verify(() => mockPlayer.setUrl(url)).called(1);
        verify(() => mockPlayer.play()).called(2);
      },
    );

    group('playFromUrl', () {
      test('loads and plays audio from URL successfully', () async {
        // Arrange
        const url = 'https://example.com/audio.wav';
        when(() => mockPlayer.setUrl(url)).thenAnswer((_) async => null);
        when(() => mockPlayer.play()).thenAnswer((_) async {});

        // Act
        final result = await repository.playFromUrl(url);

        // Assert
        expect(result.isSuccess, isTrue);
        verify(() => mockPlayer.setUrl(url)).called(1);
        verify(() => mockPlayer.play()).called(1);
      });

      test('returns failure when setUrl throws exception', () async {
        // Arrange
        const url = 'https://example.com/audio.wav';
        when(() => mockPlayer.setUrl(url)).thenThrow(Exception('Invalid URL'));

        // Act
        final result = await repository.playFromUrl(url);

        // Assert
        expect(result.isFailure, isTrue);
      });

      test('emits loading state before playing', () async {
        // Arrange
        const url = 'https://example.com/audio.wav';
        when(() => mockPlayer.setUrl(url)).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return null;
        });
        when(() => mockPlayer.play()).thenAnswer((_) async {});

        // Act
        final stateFuture = repository.playbackState.first;
        repository.playFromUrl(url);
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.loading);
      });
    });

    group('playFromFile', () {
      test('loads and plays audio from file successfully', () async {
        // Arrange
        const filePath = '/path/to/audio.wav';
        when(
          () => mockPlayer.setFilePath(filePath),
        ).thenAnswer((_) async => null);
        when(() => mockPlayer.play()).thenAnswer((_) async {});

        // Act
        final result = await repository.playFromFile(filePath);

        // Assert
        expect(result.isSuccess, isTrue);
        verify(() => mockPlayer.setFilePath(filePath)).called(1);
        verify(() => mockPlayer.play()).called(1);
      });

      test('returns failure when setFilePath throws exception', () async {
        // Arrange
        const filePath = '/path/to/audio.wav';
        when(
          () => mockPlayer.setFilePath(filePath),
        ).thenThrow(Exception('File not found'));

        // Act
        final result = await repository.playFromFile(filePath);

        // Assert
        expect(result.isFailure, isTrue);
      });
    });

    group('stop', () {
      test('stops playback successfully', () async {
        // Arrange
        when(() => mockPlayer.stop()).thenAnswer((_) async {});

        // Act
        final result = await repository.stop();

        // Assert
        expect(result.isSuccess, isTrue);
        verify(() => mockPlayer.stop()).called(1);
      });

      test('returns failure when stop throws exception', () async {
        // Arrange
        when(() => mockPlayer.stop()).thenThrow(Exception('Stop failed'));

        // Act
        final result = await repository.stop();

        // Assert
        expect(result.isFailure, isTrue);
      });
    });

    group('pause', () {
      test('pause emits paused state after player pause succeeds', () async {
        when(() => mockPlayer.pause()).thenAnswer((_) async {});
        final pausedState = repository.playbackState.first;

        final result = await repository.pause();
        playerStateController.add(
          just_audio.PlayerState(false, just_audio.ProcessingState.ready),
        );

        expect(result.isSuccess, isTrue);
        expect(await pausedState, PlaybackState.paused);
        verify(() => mockPlayer.pause()).called(1);
      });

      test('pauses playback successfully', () async {
        // Arrange
        when(() => mockPlayer.pause()).thenAnswer((_) async {});

        // Act
        final result = await repository.pause();

        // Assert
        expect(result.isSuccess, isTrue);
        verify(() => mockPlayer.pause()).called(1);
      });

      test('returns failure when pause throws exception', () async {
        // Arrange
        when(() => mockPlayer.pause()).thenThrow(Exception('Pause failed'));

        // Act
        final result = await repository.pause();

        // Assert
        expect(result.isFailure, isTrue);
      });
    });

    group('playbackState stream', () {
      test('maps idle processing state to idle', () async {
        // Arrange
        final stateFuture = repository.playbackState.first;

        // Act
        playerStateController.add(
          just_audio.PlayerState(false, just_audio.ProcessingState.idle),
        );
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.idle);
      });

      test('maps loading processing state to loading', () async {
        // Arrange
        final stateFuture = repository.playbackState.first;

        // Act
        playerStateController.add(
          just_audio.PlayerState(false, just_audio.ProcessingState.loading),
        );
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.loading);
      });

      test('maps ready + playing to playing', () async {
        // Arrange
        final stateFuture = repository.playbackState.first;

        // Act
        playerStateController.add(
          just_audio.PlayerState(true, just_audio.ProcessingState.ready),
        );
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.playing);
      });

      test('maps ready + not playing to paused', () async {
        // Arrange
        final stateFuture = repository.playbackState.first;

        // Act
        playerStateController.add(
          just_audio.PlayerState(false, just_audio.ProcessingState.ready),
        );
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.paused);
      });

      test('maps completed processing state to completed', () async {
        // Arrange
        final stateFuture = repository.playbackState.first;

        // Act
        playerStateController.add(
          just_audio.PlayerState(false, just_audio.ProcessingState.completed),
        );
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.completed);
      });

      test('maps buffering processing state to loading', () async {
        // Arrange
        final stateFuture = repository.playbackState.first;

        // Act
        playerStateController.add(
          just_audio.PlayerState(false, just_audio.ProcessingState.buffering),
        );
        final state = await stateFuture;

        // Assert
        expect(state, PlaybackState.loading);
      });
    });

    group('position stream', () {
      test('forwards position from player', () async {
        // Arrange
        const expectedPosition = Duration(seconds: 5);
        final positionFuture = repository.position.first;

        // Act
        positionController.add(expectedPosition);
        final position = await positionFuture;

        // Assert
        expect(position, expectedPosition);
      });
    });
  });
}
