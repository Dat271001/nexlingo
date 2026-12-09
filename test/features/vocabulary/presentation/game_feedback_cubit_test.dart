import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/game_feedback_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/game_feedback_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/game_feedback_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final cue in ['correct', 'incorrect']) {
    test('$cue cue is a bundled short non-silent PCM clip', () async {
      final data = await rootBundle.load('assets/audio/game_$cue.wav');
      expect(String.fromCharCodes(data.buffer.asUint8List(0, 4)), 'RIFF');
      expect(data.getUint16(20, Endian.little), 1);
      expect(data.getUint16(22, Endian.little), 1);
      final rate = data.getUint32(24, Endian.little);
      final samples = data.getUint32(40, Endian.little) ~/ 2;
      expect(samples / rate, inExclusiveRange(.1, .3));
      var peak = 0;
      for (var i = 0; i < samples; i++) {
        final value = data.getInt16(44 + i * 2, Endian.little).abs();
        if (value > peak) peak = value;
      }
      expect(peak, inExclusiveRange(1000, 16000));
    });
  }

  test('preference defaults on and survives a new adapter', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = GameFeedbackRepositoryImpl.withPreferences(preferences);
    expect(await repository.soundEnabled(), isTrue);
    await repository.setSoundEnabled(false);
    final next = GameFeedbackRepositoryImpl.withPreferences(preferences);
    expect(await next.soundEnabled(), isFalse);
    await repository.dispose();
    await next.dispose();
  });

  test('only confirmed unique answers sound; streak is nonblocking', () async {
    final repo = GameFeedbackFake();
    final cubit = GameFeedbackCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();
    cubit.setActive(true);
    await answer(cubit, 1, true, streak: 3);
    expect(cubit.state.streak, 3);
    await answer(cubit, 1, true, streak: 3);
    await answer(cubit, 2, null);
    expect(repo.played, [true]);
    await answer(cubit, 3, false, wrong: 2);
    expect(repo.played, [true, false]);
    expect(cubit.state.encouragement, isTrue);
    await answer(cubit, 1, true, round: 2);
    expect(repo.played, [true, false, true]);
  });

  test('pause consumes late feedback without replay on resume', () async {
    final repo = GameFeedbackFake();
    final cubit = GameFeedbackCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();
    await answer(cubit, 1, true);
    cubit.setActive(true);
    await answer(cubit, 1, true);
    expect(repo.played, isEmpty);
    await answer(cubit, 2, true);
    cubit.setActive(false);
    expect(cubit.state.streak, 0);
    expect(repo.stops, greaterThan(0));
  });

  for (final cancel in ['pause', 'next', 'mute', 'close']) {
    test('$cancel cancels a cue waiting for instructional audio', () async {
      final repo = GameFeedbackFake();
      final cubit = GameFeedbackCubit(repo);
      await cubit.load();
      cubit.setActive(true);
      final stopped = Completer<void>();
      final pending = cubit.answer(
        roundId: 1,
        questionId: 1,
        correct: true,
        correctStreak: 3,
        wrongStreak: 0,
        stopLessonAudio: () => stopped.future,
      );
      switch (cancel) {
        case 'pause':
          cubit.setActive(false);
        case 'next':
          cubit.clear();
        case 'mute':
          await cubit.toggle();
        case 'close':
          await cubit.close();
      }
      stopped.complete();
      await pending;
      expect(repo.played, isEmpty);
      if (!cubit.isClosed) await cubit.close();
    });
  }

  test('muting retains visual feedback and is restored', () async {
    final repo = GameFeedbackFake();
    final cubit = GameFeedbackCubit(repo);
    await cubit.load();
    cubit.setActive(true);
    await cubit.toggle();
    await answer(cubit, 1, true, streak: 3);
    expect(cubit.state.streak, 3);
    expect(repo.played, isEmpty);
    await cubit.close();
    final next = GameFeedbackCubit(repo);
    await next.load();
    expect(next.state.enabled, isFalse);
    await next.close();
  });

  test('optional audio and preference failures remain contained', () async {
    final repo = GameFeedbackFake()..failRead = true;
    final cubit = GameFeedbackCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.enabled, isFalse);
    repo.failWrite = true;
    await cubit.toggle();
    expect(cubit.state.enabled, isFalse);
    expect(cubit.state.saveError, 1);
    repo.failWrite = false;
    await cubit.toggle();
    repo.failPlay = true;
    cubit.setActive(true);
    await answer(cubit, 1, true, streak: 3);
    expect(cubit.state.streak, 3);
  });

  testWidgets('notice expires without holding the game controller', (
    tester,
  ) async {
    final cubit = GameFeedbackCubit(GameFeedbackFake());
    cubit.setActive(true);
    await answer(cubit, 1, true, streak: 3);
    await tester.pump(const Duration(milliseconds: 1101));
    expect(cubit.state.streak, 0);
    await cubit.close();
  });
}

Future<void> answer(
  GameFeedbackCubit cubit,
  int id,
  bool? correct, {
  int round = 1,
  int streak = 0,
  int wrong = 0,
}) => cubit.answer(
  roundId: round,
  questionId: id,
  correct: correct,
  correctStreak: streak,
  wrongStreak: wrong,
  stopLessonAudio: () async {},
);
