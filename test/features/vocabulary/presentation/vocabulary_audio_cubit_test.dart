import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import '../helpers/vocabulary_fakes.dart';

void main() {
  test(
    'another owner can replace a stalled source without waiting for it',
    () async {
      final repo = VocabularyFakeAudio()..pending = Completer();
      final stalled = repo.pending!;
      final first = VocabularyAudioCubit(playbackRepository: repo);
      final second = VocabularyAudioCubit(playbackRepository: repo);
      unawaited(first.play('cat', 'https://example.test/cat.mp3'));
      await Future<void>.delayed(Duration.zero);
      repo.pending = null;
      await second.play('sun', 'https://example.test/sun.mp3');
      expect(first.state.status, VocabularyAudioStatus.idle);
      expect(second.state.status, VocabularyAudioStatus.playing);
      stalled.complete(const Result.success(null));
      await first.close();
      expect(second.state.status, VocabularyAudioStatus.playing);
      await second.close();
      await repo.states.close();
    },
  );
  for (final closing in [false, true]) {
    test(
      '${closing ? 'close' : 'stop'} cancels a source that never becomes ready',
      () async {
        final repo = VocabularyFakeAudio()..pending = Completer();
        final cubit = VocabularyAudioCubit(playbackRepository: repo);
        unawaited(cubit.play('cat', 'https://example.test/cat.mp3'));
        await Future<void>.delayed(Duration.zero);
        var stopped = false;
        final stopping = (closing ? cubit.close() : cubit.stop()).then(
          (_) => stopped = true,
        );
        await Future<void>.delayed(Duration.zero);
        final stoppedWithoutReady = stopped;
        repo.pending!.complete(const Result.success(null));
        await stopping;
        if (!closing) await cubit.close();
        await repo.states.close();
        expect(stoppedWithoutReady, isTrue);
      },
    );
  }
  test(
    'close during source setup stops after playing signal, not clip end',
    () async {
      final repo = VocabularyFakeAudio()..pending = Completer();
      final cubit = VocabularyAudioCubit(playbackRepository: repo);
      unawaited(cubit.play('cat', 'https://example.test/cat.mp3'));
      await Future<void>.delayed(Duration.zero);
      var closed = false;
      final closing = cubit.close().then((_) => closed = true);
      repo.states.add(PlaybackState.playing);
      await Future<void>.delayed(Duration.zero);
      final didCloseBeforeEnd = closed;
      repo.pending!.complete(const Result.success(null));
      await closing;
      await repo.states.close();
      expect(didCloseBeforeEnd, isTrue);
    },
  );
  test(
    'shared player transfers ownership and current control toggles stop',
    () async {
      final repo = VocabularyFakeAudio();
      final first = VocabularyAudioCubit(playbackRepository: repo);
      final second = VocabularyAudioCubit(playbackRepository: repo);
      await first.play('one', 'https://example.test/1.mp3');
      await second.play('two', 'https://example.test/2.mp3');
      expect(first.state.status, VocabularyAudioStatus.idle);
      expect(second.state.status, VocabularyAudioStatus.playing);
      await second.play('two', 'https://example.test/2.mp3');
      expect(second.state.status, VocabularyAudioStatus.idle);
      expect(repo.played, hasLength(2));
      await first.close();
      await second.close();
      await repo.states.close();
    },
  );
}
