import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_submit_queue.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/mini_game_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_controls.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_question_view.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_reaction.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/mascot/src/mascot_controller.dart';
import 'package:rive/rive.dart' as rive;

import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';

class _SyncRepository extends VocabularyFakeRepository {
  bool slow = false, throws = false;
  AppErrorCode? failure;
  int active = 0, maxActive = 0;
  final pending = <Completer<Result<MiniGameReceipt>>>[];
  @override
  Future<Result<MiniGameReceipt>> submitGame({
    required int vocabularyId,
    required MiniGameType gameType,
    required bool isCorrect,
    required String attemptId,
    required int durationSeconds,
  }) async {
    games.add((vocabularyId, gameType, isCorrect, attemptId, durationSeconds));
    active++;
    if (active > maxActive) maxActive = active;
    try {
      if (throws) throw StateError('unexpected');
      if (slow) {
        final result = Completer<Result<MiniGameReceipt>>();
        pending.add(result);
        return await result.future;
      }
      return failure == null
          ? const Result.success(MiniGameReceipt(xpEarned: 999, levelUp: true))
          : Result.failure(
              AppFailure(code: failure!, message: 'private sync error'),
            );
    } finally {
      active--;
    }
  }
}

class _LoadingRepository extends _SyncRepository {
  final loaded = Completer<void>();
  bool failRead = false;
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) async {
    await loaded.future;
    if (failRead) {
      return const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
      );
    }
    return super.getWords(
      page: page,
      size: size,
      topicId: topicId,
      cefrLevel: cefrLevel,
      wordSearch: wordSearch,
      partOfSpeech: partOfSpeech,
    );
  }
}

MinigameSubmitRequest _request(int id) => MinigameSubmitRequest(
  vocabularyId: id,
  gameType: MiniGameType.listenChoose,
  isCorrect: true,
  durationSeconds: 7,
  attemptId: 'fixture-$id',
);

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final code in [
    AppErrorCode.timeout,
    AppErrorCode.networkUnavailable,
    AppErrorCode.server,
  ]) {
    testWidgets(
      'queue retries $code twice at 1s/3s with frozen identity then continues',
      (tester) async {
        final repo = _SyncRepository()..failure = code;
        final revision = VocabularyRevision();
        final queue = MiniGameSubmitQueue(repository: repo, revision: revision);
        addTearDown(queue.dispose);
        addTearDown(revision.close);
        queue.enqueue(_request(1));
        queue.enqueue(_request(2));
        await tester.pump();
        expect(repo.games, hasLength(1));
        await tester.pump(const Duration(milliseconds: 999));
        expect(repo.games, hasLength(1));
        await tester.pump(const Duration(milliseconds: 1));
        expect(repo.games, hasLength(2));
        expect(repo.games[1], repo.games[0]);
        await tester.pump(const Duration(milliseconds: 2999));
        expect(repo.games, hasLength(2));
        await tester.pump(const Duration(milliseconds: 1));
        expect(repo.games, hasLength(4));
        expect(repo.games[2], repo.games[0]);
        expect(repo.games[3].$1, 2);
        expect(repo.maxActive, 1);
        queue.dispose();
        await tester.pump(const Duration(seconds: 10));
        expect(repo.games, hasLength(4));
      },
    );
  }

  testWidgets(
    'permanent failures and unexpected exceptions drop silently without retry',
    (tester) async {
      for (final code in [
        AppErrorCode.unauthorized,
        AppErrorCode.sessionExpired,
        AppErrorCode.validation,
        AppErrorCode.parsing,
        AppErrorCode.unknown,
      ]) {
        final repo = _SyncRepository()..failure = code;
        final revision = VocabularyRevision();
        final queue = MiniGameSubmitQueue(repository: repo, revision: revision);
        queue.enqueue(_request(1));
        queue.enqueue(_request(2));
        await tester.pump(const Duration(seconds: 5));
        expect(repo.games, hasLength(2));
        repo.throws = true;
        queue.enqueue(_request(3));
        await tester.pump();
        expect(repo.games, hasLength(3));
        queue.dispose();
        await revision.close();
      }
    },
  );

  testWidgets(
    'FIFO serializes writes and success invalidates revision without UI state',
    (tester) async {
      final repo = _SyncRepository()..slow = true;
      final revision = VocabularyRevision();
      final queue = MiniGameSubmitQueue(repository: repo, revision: revision);
      addTearDown(queue.dispose);
      addTearDown(revision.close);
      for (var i = 1; i <= 3; i++) {
        queue.enqueue(_request(i));
      }
      await tester.pump();
      expect(repo.games, hasLength(1));
      for (var i = 0; i < 3; i++) {
        expect(repo.games.last.$1, i + 1);
        repo.pending[i].complete(const Result.success(MiniGameReceipt()));
        await tester.pump();
      }
      expect(repo.maxActive, 1);
      expect(revision.state, 3);
    },
  );

  testWidgets(
    'dispose drops waiting work; a new route cannot overlap old active POST',
    (tester) async {
      final repo = _SyncRepository()..slow = true;
      final revision = VocabularyRevision();
      final first = MiniGameSubmitQueue(repository: repo, revision: revision);
      first.enqueue(_request(1));
      first.enqueue(_request(2));
      await tester.pump();
      first.dispose();
      final second = MiniGameSubmitQueue(repository: repo, revision: revision);
      second.enqueue(_request(3));
      await tester.pump();
      expect(repo.games, hasLength(1));
      repo.pending.first.complete(const Result.success(MiniGameReceipt()));
      await tester.pump();
      expect(repo.games.map((e) => e.$1), [1, 3]);
      expect(revision.state, 0);
      second.dispose();
      repo.pending.last.complete(const Result.success(MiniGameReceipt()));
      await tester.pump();
      expect(repo.maxActive, 1);
      await revision.close();
    },
  );

  testWidgets(
    'account reset during active POST or backoff cannot send old queued answers',
    (tester) async {
      for (final slow in [true, false]) {
        final repo = _SyncRepository()
          ..slow = slow
          ..failure = AppErrorCode.timeout;
        final revision = VocabularyRevision();
        final queue = MiniGameSubmitQueue(repository: repo, revision: revision);
        queue.enqueue(_request(1));
        queue.enqueue(_request(2));
        await tester.pump();
        revision.reset();
        if (slow) {
          repo.pending.first.complete(const Result.success(MiniGameReceipt()));
        }
        await tester.pump(const Duration(seconds: 10));
        expect(repo.games, hasLength(1));
        expect(revision.state, 0);
        queue.dispose();
        await revision.close();
      }
    },
  );

  for (final type in MiniGameType.values) {
    testWidgets(
      '$type accepts once, advances and completes locally while first submit is pending',
      (tester) async {
        final repo = _SyncRepository()..slow = true;
        final cubit = MiniGameCubit(repository: repo, gameType: type);
        await cubit.load();
        await _answer(cubit);
        await _answer(cubit);
        expect(cubit.state.answerCount, 1);
        expect(cubit.state.isCorrect, isTrue);
        expect(cubit.state.status, MiniGameStatus.feedback);
        expect(miniGameMascotState(cubit.state), NexLingoMascotState.success);
        expect(repo.games, hasLength(1));
        await tester.pump(const Duration(milliseconds: 299));
        expect(cubit.state.status, MiniGameStatus.feedback);
        await tester.pump(const Duration(milliseconds: 1));
        expect(cubit.state.canAnswer, isTrue);
        while (cubit.state.status != MiniGameStatus.complete) {
          await _answer(cubit);
          if (cubit.state.consecutiveCorrect >= 3) {
            expect(
              miniGameMascotState(cubit.state),
              NexLingoMascotState.celebrating,
            );
          }
          await tester.pump(MiniGameCubit.feedbackDuration);
        }
        expect(cubit.state.correctCount, cubit.state.answerCount);
        expect(repo.games, hasLength(1));
        repo.slow = false;
        repo.pending.first.complete(
          const Result.success(MiniGameReceipt(xpEarned: 900, levelUp: true)),
        );
        await tester.pump();
        expect(repo.games, hasLength(cubit.state.answerCount));
        final ids = repo.games.map((e) => e.$4).toSet();
        expect(ids, hasLength(cubit.state.answerCount));
        expect(
          ids.every(
            (id) => RegExp(
              r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
            ).hasMatch(id),
          ),
          isTrue,
        );
        expect(cubit.state.status, MiniGameStatus.complete);
        expect(repo.maxActive, 1);
        await cubit.close();
      },
    );
  }

  testWidgets(
    'wrong streak is local and supportive; failures do not roll back; pauses defer next',
    (tester) async {
      final repo = _SyncRepository()..failure = AppErrorCode.timeout;
      final cubit = MiniGameCubit(
        repository: repo,
        gameType: MiniGameType.listenChoose,
      );
      await cubit.load();
      for (var i = 1; i <= 2; i++) {
        final question = cubit.state.current! as ListenChooseQuestion;
        await cubit.choose(
          question.options.firstWhere((e) => e.id != question.target.id).id,
        );
        expect(cubit.state.consecutiveWrong, i);
        expect(cubit.state.consecutiveCorrect, 0);
        expect(
          miniGameMascotState(cubit.state),
          NexLingoMascotState.encouraging,
        );
        cubit.pause();
        await tester.pump(const Duration(seconds: 5));
        expect(cubit.state.status, MiniGameStatus.feedback);
        cubit.resume();
        await tester.pump(MiniGameCubit.feedbackDuration);
        expect(cubit.state.canAnswer, isTrue);
        expect(cubit.state.failure, isNull);
      }
      await _answer(cubit);
      expect(cubit.state.consecutiveWrong, 0);
      expect(cubit.state.consecutiveCorrect, 1);
      await cubit.close();
    },
  );

  for (final type in MiniGameType.values) {
    testWidgets(
      '$type compact large-text screen reacts without sync UI; wrong answer reveals answer',
      (tester) async {
        final repo = _SyncRepository()..slow = true;
        final boundary = GlobalKey();
        await _pump(tester, repo, type, boundary: boundary);
        await tester.pump(const Duration(milliseconds: 220));
        final mascot = tester.element(find.byType(NexLingoMascot));
        final view = tester.widget<MiniGameQuestionView>(
          find.byType(MiniGameQuestionView),
        );
        final cubit = tester
            .widget<MiniGameReaction>(find.byType(MiniGameReaction))
            .cubit;
        final feedbackReady = cubit.stream.firstWhere(
          (state) => state.status == MiniGameStatus.feedback,
        );
        switch (view.question) {
          case ListenChooseQuestion(:final options, :final target):
            view.onChoose(options.firstWhere((w) => w.id != target.id).id);
          case FillContextQuestion(:final options, :final target):
            view.onChoose(options.firstWhere((w) => w.id != target.id).id);
          case WordScrambleQuestion(:final tiles, :final target):
            final order = List<int>.generate(tiles.length, (i) => i);
            if ((view.question as WordScrambleQuestion)
                    .compose(order)
                    .toLowerCase() ==
                target.word.toLowerCase()) {
              final other = order.firstWhere((i) => tiles[i] != tiles[0]);
              order[0] = other;
              order[other] = 0;
            }
            for (final i in order) {
              view.onSelectTile(i);
            }
            view.onCheck();
          case MatchingFlashQuestion(:final pairs):
            view.onSelectWord(pairs.first.id);
            view.onSelectMeaning(pairs.last.id);
        }
        await feedbackReady;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        expect(repo.games, hasLength(1));
        expect(find.byKey(const Key('vocabNext')), findsNothing);
        expect(find.text('999'), findsNothing);
        expect(find.byType(AlertDialog), findsNothing);
        final feedback = tester.widget<MiniGameQuestionView>(
          find.byType(MiniGameQuestionView),
        );
        expect(feedback.isCorrect, false);
        if (type == MiniGameType.wordScramble) {
          expect(
            find.byKey(const Key('miniGameCorrectAnswer')),
            findsOneWidget,
          );
        } else {
          expect(find.byIcon(Icons.check), findsWidgets);
        }
        expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
        await captureNavigation(tester, boundary, 'game-${type.name}-feedback');
        final answerKey = switch (feedback.question) {
          WordScrambleQuestion() => const Key('miniGameCorrectAnswer'),
          MatchingFlashQuestion() => Key(
            'vocabMeaning-${feedback.selectedWordId}',
          ),
          _ => Key('vocabOption-${feedback.question.target.id}'),
        };
        await tester.ensureVisible(find.byKey(answerKey));
        await tester.pump();
        await captureNavigation(tester, boundary, 'game-${type.name}-answer');
        await tester.pump(MiniGameCubit.feedbackDuration);
        expect(
          tester
              .widget<MiniGameQuestionView>(find.byType(MiniGameQuestionView))
              .locked,
          isFalse,
        );
        expect(
          tester.element(find.byType(NexLingoMascot, skipOffstage: false)),
          same(mascot),
        );
        await tester.pumpWidget(const SizedBox());
        repo.pending.first.complete(
          const Result.failure(
            AppFailure(code: AppErrorCode.timeout, message: 'late'),
          ),
        );
        await tester.pump(const Duration(seconds: 4));
        expect(repo.games, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'completion is local, replay works while old queue is still pending',
    (tester) async {
      final repo = _SyncRepository()..slow = true;
      final boundary = GlobalKey();
      await _pump(tester, repo, MiniGameType.listenChoose, boundary: boundary);
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      while (cubit.state.canAnswer) {
        await _answer(cubit);
        await tester.pump();
        await tester.pump(MiniGameCubit.feedbackDuration);
        await tester.pump();
      }
      expect(cubit.state.status, MiniGameStatus.complete);
      expect(repo.games, hasLength(1));
      expect(
        find.text('${cubit.state.answerCount} / ${cubit.state.answerCount}'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('vocabSessionAgain')), findsOneWidget);
      expect(find.byKey(const Key('vocabSessionBack')), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await captureNavigation(tester, boundary, 'game-complete-pending');
      await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('vocabSessionAgain')));
      await tester.tap(find.byKey(const Key('vocabSessionAgain')));
      await tester.pump();
      await tester.pump();
      expect(cubit.state.answerCount, 0);
      expect(cubit.state.canAnswer, isTrue);
      expect(repo.games, hasLength(1));
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      repo.pending.first.complete(
        const Result.success(MiniGameReceipt(levelUp: true)),
      );
      await tester.pump();
      expect(repo.games, hasLength(1));
    },
  );

  testWidgets(
    'reduced motion advances immediately despite failed sync with no error UI',
    (tester) async {
      final repo = _SyncRepository()..failure = AppErrorCode.timeout;
      await _pump(tester, repo, MiniGameType.listenChoose, reducedMotion: true);
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      await _answer(cubit);
      expect(cubit.state.status, MiniGameStatus.feedback);
      await tester.pump(Duration.zero);
      await tester.pump();
      expect(cubit.state.index, 1);
      expect(cubit.state.canAnswer, isTrue);
      expect(find.text('private sync error'), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(MaterialBanner), findsNothing);
      expect(find.byType(rive.RiveArtboardWidget), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(repo.games, hasLength(2));
      expect(cubit.state.index, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
      expect(repo.games, hasLength(2));
    },
  );

  testWidgets(
    'optional information pauses transition and resumes after closing',
    (tester) async {
      final repo = _SyncRepository();
      await _pump(tester, repo, MiniGameType.fillContext);
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      await _answer(cubit);
      await tester.pump();
      await tester.tap(find.byKey(const Key('miniGameInfo')));
      await tester.pump();
      final route = ModalRoute.of(tester.element(find.byType(BottomSheet)))!;
      await tester.pump(route.transitionDuration);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(cubit.state.index, 0);
      expect(cubit.state.status, MiniGameStatus.feedback);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state.index, 0);
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(CloseButton),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(MiniGameCubit.feedbackDuration);
      expect(cubit.state.index, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'confirmed exit pops to caller without waiting for pending writes',
    (tester) async {
      final repo = _SyncRepository()..slow = true;
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('picker')),
          ),
          GoRoute(
            path: '/game',
            builder: (_, _) => MiniGamePage(
              repository: repo,
              playbackRepository: audio,
              gameType: MiniGameType.listenChoose,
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      );
      unawaited(router.push<void>('/game'));
      await tester.pumpAndSettle();
      final element = tester.element(find.byType(MiniGameReaction));
      final labels = AppLocalizations.of(element);
      final cubit = (element.widget as MiniGameReaction).cubit;
      await _answer(cubit);
      await tester.pumpAndSettle();
      expect(repo.games, hasLength(1));
      await tester.tap(find.byTooltip(labels.vocabClose));
      await tester.pumpAndSettle();
      expect(find.text(labels.vocabExitMessage), findsOneWidget);
      expect(find.text(labels.vocabPendingExitMessage), findsNothing);
      await tester.tap(find.text(labels.vocabLeave));
      await tester.pumpAndSettle();
      expect(find.text('picker'), findsOneWidget);
      expect(cubit.isClosed, isTrue);
      repo.pending.first.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'late'),
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      expect(repo.games, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'real Rive controller stays stable across answers and reaction settles without rebuilding question',
    (tester) async {
      final repo = _SyncRepository()..slow = true;
      await _pump(tester, repo, MiniGameType.listenChoose, native: true);
      for (
        var i = 0;
        i < 100 && find.byType(rive.RiveArtboardWidget).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.byType(rive.RiveArtboardWidget), findsOneWidget);
      final controller =
          tester
                  .widget<rive.RiveArtboardWidget>(
                    find.byType(rive.RiveArtboardWidget),
                  )
                  .painter
              as MascotController;
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      for (var i = 0; i < 3; i++) {
        await _answer(cubit);
        await tester.pump();
        if (i < 2) await tester.pump(MiniGameCubit.feedbackDuration);
      }
      expect(
        tester.widget<NexLingoMascot>(find.byType(NexLingoMascot)).state,
        NexLingoMascotState.celebrating,
      );
      await tester.pump(MiniGameCubit.feedbackDuration);
      await tester.pump();
      final nextView = tester.widget<MiniGameQuestionView>(
        find.byType(MiniGameQuestionView),
      );
      await tester.pump(const Duration(milliseconds: 1500));
      expect(
        tester.widget<MiniGameQuestionView>(find.byType(MiniGameQuestionView)),
        same(nextView),
      );
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      expect(
        tester
            .widget<rive.RiveArtboardWidget>(
              find.byType(rive.RiveArtboardWidget, skipOffstage: false),
            )
            .painter,
        same(controller),
      );
      expect(controller.active, isFalse);
      await tester.pumpWidget(const SizedBox());
      repo.pending.first.complete(const Result.success(MiniGameReceipt()));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'intro dismisses without rebuilding content and pauses offscreen',
    (tester) async {
      final repo = _SyncRepository();
      await _pump(tester, repo, MiniGameType.matchingFlash);
      final view = tester.widget<MiniGameQuestionView>(
        find.byType(MiniGameQuestionView),
      );
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1599));
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      expect(
        tester.widget<MiniGameQuestionView>(find.byType(MiniGameQuestionView)),
        same(view),
      );
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      for (var i = 0; i < 2; i++) {
        await _wrongAnswer(cubit);
        await tester.pump();
        if (i == 0) await tester.pump(MiniGameCubit.feedbackDuration);
      }
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(cubit.state.status, MiniGameStatus.feedback);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(MiniGameCubit.feedbackDuration);
      expect(cubit.state.canAnswer, isTrue);
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'greeting overlays loading immediately and data does not replay it',
    (tester) async {
      final repo = _LoadingRepository();
      final boundary = GlobalKey();
      await _pump(
        tester,
        repo,
        MiniGameType.listenChoose,
        loaded: false,
        boundary: boundary,
      );
      expect(find.byKey(const Key('miniGameLoading')), findsOneWidget);
      expect(find.byType(MiniGameQuestionView), findsNothing);
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('miniGameReactionBackdrop'))),
        const Rect.fromLTWH(0, 0, 320, 780),
      );
      expect(
        tester.getCenter(find.byKey(const Key('miniGameReactionVisible'))),
        const Offset(160, 390),
      );
      await captureNavigation(tester, boundary, 'game-loading-intro');
      await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
      await tester.pump();
      await captureNavigation(tester, boundary, 'game-loading');
      repo.loaded.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('miniGameLoading')), findsNothing);
      expect(find.byType(MiniGameQuestionView), findsOneWidget);
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('next question resets scroll while progress stays pinned', (
    tester,
  ) async {
    final repo = _SyncRepository();
    await _pump(
      tester,
      repo,
      MiniGameType.listenChoose,
      size: const Size(320, 560),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    final cubit = tester
        .widget<MiniGameReaction>(find.byType(MiniGameReaction))
        .cubit;
    final progress = tester.getRect(find.byKey(const Key('miniGameProgress')));
    final last = find.byKey(const Key('vocabReplay'));
    await tester.ensureVisible(last);
    await tester.pump();
    expect(
      Scrollable.of(
        tester.element(find.byType(MiniGameQuestionView)),
      ).position.pixels,
      greaterThan(0),
    );
    expect(tester.getRect(find.byKey(const Key('miniGameProgress'))), progress);
    await _answer(cubit);
    await tester.pump();
    expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
    await tester.pump(MiniGameCubit.feedbackDuration);
    await tester.pump();
    expect(cubit.state.index, 1);
    expect(
      Scrollable.of(
        tester.element(find.byType(MiniGameQuestionView)),
      ).position.pixels,
      0,
    );
    expect(tester.getRect(find.byKey(const Key('miniGameProgress'))), progress);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'repeated taps neither duplicate submissions nor extend reaction timer',
    (tester) async {
      final repo = _SyncRepository();
      await _pump(tester, repo, MiniGameType.listenChoose);
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      await tester.pump(const Duration(milliseconds: 1600));
      for (var i = 0; i < 2; i++) {
        await _answer(cubit);
        await tester.pump();
        await tester.pump(MiniGameCubit.feedbackDuration);
      }
      final answer = find.byKey(
        Key('vocabOption-${cubit.state.current!.target.id}'),
      );
      await tester.ensureVisible(answer);
      for (var i = 0; i < 4; i++) {
        await tester.tap(answer);
      }
      await tester.pump();
      expect(repo.games, hasLength(3));
      expect(cubit.state.answerCount, 3);
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1799));
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      expect(repo.games, hasLength(3));
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final type in MiniGameType.values) {
    testWidgets(
      '$type blocks underlying taps and encourages after two mistakes',
      (tester) async {
        final repo = _SyncRepository();
        final boundary = GlobalKey();
        await _pump(tester, repo, type, boundary: boundary);
        final cubit = tester
            .widget<MiniGameReaction>(find.byType(MiniGameReaction))
            .cubit;
        final l = AppLocalizations.of(
          tester.element(find.byType(MiniGameReaction)),
        );
        expect(find.text(l.miniGameReady), findsOneWidget);
        final control = switch (cubit.state.current!) {
          WordScrambleQuestion() => find.byKey(const Key('vocabTile-0')),
          MatchingFlashQuestion(:final pairs) => find.byKey(
            Key('vocabWord-${pairs.first.id}'),
          ),
          _ => find.byKey(Key('vocabOption-${cubit.state.current!.target.id}')),
        };
        await tester.ensureVisible(control);
        expect(control.hitTestable(), findsNothing);
        // A tap at an underlying answer dismisses only the overlay.
        await tester.tapAt(tester.getCenter(control));
        await tester.pump();
        expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
        expect(cubit.state.answerCount, 0);
        expect(cubit.state.tileIndices, isEmpty);
        expect(cubit.state.selectedWordId, isNull);
        expect(repo.games, isEmpty);
        for (var i = 0; i < 2; i++) {
          await _wrongAnswer(cubit);
          await tester.pump();
          expect(cubit.state.isCorrect, false);
          if (i == 0) {
            expect(
              find.byKey(const Key('miniGameReactionVisible')),
              findsNothing,
            );
            await tester.pump(MiniGameCubit.feedbackDuration);
          }
        }
        expect(find.text(l.miniGameKeepGoing), findsOneWidget);
        expect(find.text(l.miniGameTryAgain), findsOneWidget);
        expect(
          tester.widget<NexLingoMascot>(find.byType(NexLingoMascot)).state,
          NexLingoMascotState.encouraging,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        await captureNavigation(tester, boundary, '${type.name}-encouragement');
        expect(repo.games, hasLength(2));
        await tester.pump(MiniGameCubit.feedbackDuration);
        await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
        await tester.pump();
        await _answer(cubit);
        await tester.pump();
        expect(cubit.state.consecutiveWrong, 0);
        expect(cubit.state.consecutiveCorrect, 1);
        expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$type celebrates three correct answers with expression and text',
      (tester) async {
        final repo = _SyncRepository();
        final boundary = GlobalKey();
        await _pump(
          tester,
          repo,
          type,
          boundary: boundary,
          size: const Size(720, 480),
          dark: true,
        );
        final cubit = tester
            .widget<MiniGameReaction>(find.byType(MiniGameReaction))
            .cubit;
        final l = AppLocalizations.of(
          tester.element(find.byType(MiniGameReaction)),
        );
        await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
        await tester.pump();
        for (var i = 0; i < 3; i++) {
          await _answer(cubit);
          await tester.pump();
          if (i < 2) {
            expect(
              find.byKey(const Key('miniGameReactionVisible')),
              findsNothing,
            );
            await tester.pump(MiniGameCubit.feedbackDuration);
          }
        }
        expect(find.text(l.miniGameWinStreak(3)), findsOneWidget);
        expect(find.text(l.miniGameGreat), findsOneWidget);
        expect(
          tester.widget<NexLingoMascot>(find.byType(NexLingoMascot)).state,
          NexLingoMascotState.celebrating,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        await captureNavigation(tester, boundary, '${type.name}-streak');
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(milliseconds: 1800));
        expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
        expect(cubit.state.canAnswer, isTrue);
        expect(repo.games, hasLength(3));
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final failure in [false, true]) {
    testWidgets('greeting clears for ${failure ? 'failed' : 'empty'} reads', (
      tester,
    ) async {
      final repo = _LoadingRepository()
        ..failRead = failure
        ..words = [];
      await _pump(tester, repo, MiniGameType.listenChoose, loaded: false);
      expect(find.byKey(const Key('miniGameReactionVisible')), findsOneWidget);
      repo.loaded.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('miniGameReactionVisible')), findsNothing);
      expect(find.byType(MiniGameQuestionView), findsNothing);
      final cubit = tester
          .widget<MiniGameReaction>(find.byType(MiniGameReaction))
          .cubit;
      expect(
        cubit.state.status,
        failure ? MiniGameStatus.failure : MiniGameStatus.ready,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'overlay exposes its message and close action but hides game semantics',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _SyncRepository(),
        MiniGameType.listenChoose,
        reducedMotion: true,
      );
      final l = AppLocalizations.of(
        tester.element(find.byType(MiniGameReaction)),
      );
      final question =
          tester
                  .widget<MiniGameQuestionView>(
                    find.byType(MiniGameQuestionView),
                  )
                  .question
              as ListenChooseQuestion;
      expect(find.bySemanticsLabel(l.miniGameReady), findsOneWidget);
      expect(find.bySemanticsLabel(question.target.word), findsNothing);
      expect(
        find.byKey(const Key('miniGameDismissReaction')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byType(rive.RiveArtboardWidget), findsNothing);
      await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
      await tester.pump();
      expect(find.bySemanticsLabel(question.target.word), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    },
  );

  testWidgets('audio loading and playback only rebuild the audio control', (
    tester,
  ) async {
    final audio = VocabularyFakeAudio()..pending = Completer();
    final repo = _SyncRepository();
    await _pump(tester, repo, MiniGameType.listenChoose, player: audio);
    await tester.pump(const Duration(milliseconds: 1600));
    final view = tester.widget<MiniGameQuestionView>(
      find.byType(MiniGameQuestionView),
    );
    final frame = tester.widget<VocabularySessionFrame>(
      find.byType(VocabularySessionFrame),
    );
    await tester.ensureVisible(find.byKey(const Key('vocabReplay')));
    await tester.tap(find.byKey(const Key('vocabReplay')));
    await tester.pump();
    expect(
      tester
          .widget<MiniGameAudioControl>(find.byType(MiniGameAudioControl))
          .busy,
      isTrue,
    );
    expect(
      tester.widget<MiniGameQuestionView>(find.byType(MiniGameQuestionView)),
      same(view),
    );
    expect(
      tester.widget<VocabularySessionFrame>(
        find.byType(VocabularySessionFrame),
      ),
      same(frame),
    );
    audio.states.add(PlaybackState.playing);
    await tester.pump();
    expect(
      tester
          .widget<MiniGameAudioControl>(find.byType(MiniGameAudioControl))
          .playing,
      isTrue,
    );
    expect(
      tester.widget<MiniGameQuestionView>(find.byType(MiniGameQuestionView)),
      same(view),
    );
    await tester.tap(find.byKey(const Key('vocabReplay')));
    await tester.pump();
    expect(
      tester
          .widget<MiniGameAudioControl>(find.byType(MiniGameAudioControl))
          .playing,
      isFalse,
    );
    expect(audio.played, hasLength(1));
    audio.pending!.complete(const Result.success(null));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final type in MiniGameType.values) {
    for (final (size, scale, dark) in [
      (const Size(320, 780), 1.6, false),
      (const Size(390, 844), 1.0, false),
      (const Size(720, 480), 1.6, true),
    ]) {
      testWidgets(
        '$type ready feedback and result fit $size scale $scale dark $dark',
        (tester) async {
          final repo = _SyncRepository();
          final boundary = GlobalKey();
          await _pump(
            tester,
            repo,
            type,
            boundary: boundary,
            size: size,
            scale: scale,
            dark: dark,
          );
          final cubit = tester
              .widget<MiniGameReaction>(find.byType(MiniGameReaction))
              .cubit;
          final name = '${type.name}-${size.width.toInt()}-$scale';
          expect(
            find.byKey(const Key('miniGameReactionVisible')),
            findsOneWidget,
          );
          expect(
            tester.getCenter(find.byKey(const Key('miniGameReactionVisible'))),
            Offset(size.width / 2, size.height / 2),
          );
          await captureNavigation(tester, boundary, '$name-intro');
          await tester.pump(const Duration(milliseconds: 1600));
          expect(tester.takeException(), isNull);
          await captureNavigation(tester, boundary, '$name-ready');
          if (type == MiniGameType.wordScramble) {
            final action = find.byKey(const Key('vocabCheckAnswer'));
            expect(
              tester.getRect(action).bottom,
              lessThanOrEqualTo(size.height),
            );
            final view = tester.widget<MiniGameQuestionView>(
              find.byType(MiniGameQuestionView),
            );
            final dimensions = tester.getSize(
              find.byKey(const Key('vocabEmptyTile-0')),
            );
            final frame = tester.widget<VocabularySessionFrame>(
              find.byType(VocabularySessionFrame),
            );
            view.onSelectTile(0);
            await tester.pump();
            expect(cubit.state.tileIndices, [0]);
            await tester.pump();
            expect(
              tester.getSize(find.byKey(const Key('vocabAnswerTile-0'))),
              dimensions,
            );
            expect(
              tester.widget<VocabularySessionFrame>(
                find.byType(VocabularySessionFrame),
              ),
              same(frame),
            );
            view.onReset();
            await tester.pump();
          }
          await _answer(cubit);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 160));
          expect(cubit.state.isCorrect, isTrue);
          expect(tester.takeException(), isNull);
          await captureNavigation(tester, boundary, '$name-correct');
          await tester.pump(MiniGameCubit.feedbackDuration);
          while (cubit.state.canAnswer) {
            await _answer(cubit);
            await tester.pump();
            await tester.pump(MiniGameCubit.feedbackDuration);
          }
          await tester.pump(const Duration(milliseconds: 160));
          expect(cubit.state.status, MiniGameStatus.complete);
          expect(tester.takeException(), isNull);
          await captureNavigation(tester, boundary, '$name-celebration');
          await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
          await tester.pump();
          expect(
            find.byKey(const Key('vocabSessionAgain')).hitTestable(),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('vocabSessionBack')).hitTestable(),
            findsOneWidget,
          );
          await captureNavigation(tester, boundary, '$name-result');
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }
}

Future<void> _wrongAnswer(MiniGameCubit cubit) async {
  switch (cubit.state.current!) {
    case ListenChooseQuestion(:final target, :final options):
      await cubit.choose(options.firstWhere((w) => w.id != target.id).id);
    case FillContextQuestion(:final target, :final options):
      await cubit.choose(options.firstWhere((w) => w.id != target.id).id);
    case WordScrambleQuestion(:final target, :final tiles):
      final order = List<int>.generate(tiles.length, (i) => i);
      if ((cubit.state.current! as WordScrambleQuestion)
              .compose(order)
              .toLowerCase() ==
          target.word.toLowerCase()) {
        final other = order.firstWhere((i) => tiles[i] != tiles[0]);
        order[0] = other;
        order[other] = 0;
      }
      for (final i in order) {
        cubit.selectTile(i);
      }
      await cubit.check();
    case MatchingFlashQuestion(:final pairs):
      cubit.selectWord(pairs.first.id);
      await cubit.selectMeaning(pairs.last.id);
  }
}

Future<void> _answer(MiniGameCubit cubit) async {
  switch (cubit.state.current!) {
    case ListenChooseQuestion(:final target):
      await cubit.choose(target.id);
    case FillContextQuestion(:final target):
      await cubit.choose(target.id);
    case WordScrambleQuestion(:final target, :final tiles):
      final used = <int>{};
      for (final letter in target.word.split('')) {
        final i = Iterable<int>.generate(tiles.length).firstWhere(
          (i) =>
              !used.contains(i) &&
              tiles[i].toLowerCase() == letter.toLowerCase(),
        );
        used.add(i);
        cubit.selectTile(i);
      }
      await cubit.check();
    case MatchingFlashQuestion(:final pairs):
      final pair = pairs.firstWhere(
        (e) => !cubit.state.matched.contains(e.id),
        orElse: () => pairs.first,
      );
      cubit.selectWord(pair.id);
      await cubit.selectMeaning(pair.id);
  }
}

Future<void> _pump(
  WidgetTester tester,
  _SyncRepository repo,
  MiniGameType type, {
  GlobalKey? boundary,
  bool native = false,
  bool reducedMotion = false,
  Size size = const Size(320, 780),
  double? scale,
  bool dark = false,
  VocabularyFakeAudio? player,
  bool loaded = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final audio = player ?? VocabularyFakeAudio();
  addTearDown(audio.states.close);
  await tester.pumpWidget(
    MaterialApp(
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => RepaintBoundary(
        key: boundary,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reducedMotion,
            textScaler: TextScaler.linear(scale ?? (native ? 1 : 1.6)),
          ),
          child: child!,
        ),
      ),
      home: MiniGamePage(
        repository: repo,
        playbackRepository: audio,
        gameType: type,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  if (loaded) expect(find.byType(MiniGameQuestionView), findsOneWidget);
}
