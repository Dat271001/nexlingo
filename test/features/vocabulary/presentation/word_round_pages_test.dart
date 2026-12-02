import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/data/word_assignment_mapper.dart';
import 'package:nexlingo/features/vocabulary/data/word_round_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/read_assignment_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/assignment_entry_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/word_round_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/word_submission_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/assignment_status_filter.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/word_round_report.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/word_round_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/notification_test_support.dart';
import '../helpers/game_feedback_fake.dart';
import '../helpers/vocabulary_fakes.dart';
import '../round_fixtures.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  setUpNotificationTests();

  for (final view in [
    (390.0, 1.0, 'vi'),
    (320.0, 1.6, 'vi'),
    (320.0, 1.6, 'en'),
  ]) {
    testWidgets('streak feedback stays compact and Next works $view', (
      tester,
    ) async {
      final audio = VocabularyFakeAudio();
      final effects = GameFeedbackFake();
      addTearDown(audio.states.close);
      final boundary = await pumpPage(
        tester,
        WordRoundPage(
          repository: RoundFake(),
          playbackRepository: audio,
          feedbackRepository: effects,
          vocabularyId: 3,
          showGreeting: false,
        ),
        width: view.$1,
        scale: view.$2,
        locale: view.$3,
      );
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('roundOption-B')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('roundPrimary')));
        await tester.pumpAndSettle();
      }
      for (final index in [3, 1, 0, 5, 4, 2, 6]) {
        final tile = find.byKey(Key('roundTile-$index'));
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pump();
      }
      final header = tester.getRect(find.byType(LinearProgressIndicator));
      await tester.tap(find.byKey(const Key('roundPrimary')));
      await tester.pumpAndSettle();
      expect(effects.played, [true, true, true]);
      expect(find.byKey(const Key('gameFeedbackNotice')), findsOneWidget);
      expect(find.byKey(const Key('wordRoundReactionBackdrop')), findsNothing);
      expect(tester.getRect(find.byType(LinearProgressIndicator)), header);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'game-streak-${view.$1}-${view.$3}',
      );
      await tester.tap(find.byKey(const Key('roundPrimary')));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.tap(find.byKey(const Key('gameSoundToggle')));
      await tester.pumpAndSettle();
      expect(effects.enabled, isFalse);
      await tester.enterText(find.byType(TextField), 'commute');
      await tester.pump();
      await tester.tap(find.byKey(const Key('roundPrimary')));
      await tester.pumpAndSettle();
      expect(effects.played, hasLength(3));
      await tester.pumpWidget(const SizedBox());
      expect(effects.disposed, isTrue);
    });
  }

  for (final fails in [false, true]) {
    testWidgets(
      'submitted round keeps result presentation while loading: $fails',
      (tester) async {
        final pending = Completer<Result<WordRound>>();
        final repo = RoundFake()..onRead = () => pending.future;
        final audio = VocabularyFakeAudio();
        addTearDown(audio.states.close);
        final boundary = await pumpPage(
          tester,
          WordRoundPage(
            feedbackRepository: GameFeedbackFake(),
            repository: repo,
            playbackRepository: audio,
            roundId: 41,
            resultEntry: true,
          ),
          locale: 'vi',
        );
        final l = AppLocalizations.of(
          tester.element(find.byType(WordRoundPage)),
        );
        expect(find.text(l.vocabResultTitle), findsOneWidget);
        expect(find.text(l.roundWords), findsNothing);
        expect(find.byType(WordRoundReportSkeleton), findsOneWidget);
        expect(find.byKey(const Key('roundPrimary')), findsNothing);
        expect(
          find.byKey(const Key('wordRoundReactionBackdrop')),
          findsNothing,
        );
        expect(repo.reads, 1);
        await captureNavigation(
          tester,
          boundary,
          'submitted-round-loading-$fails',
        );
        final completed = Result.success(
          WordRoundMapper.round(roundJson(completed: true)),
        );
        pending.complete(
          fails
              ? const Result.failure(
                  AppFailure(
                    code: AppErrorCode.networkUnavailable,
                    message: 'offline',
                  ),
                )
              : completed,
        );
        await tester.pumpAndSettle();
        expect(find.text(l.vocabResultTitle), findsOneWidget);
        expect(find.text(l.roundWords), findsNothing);
        if (fails) {
          repo.onRead = () async => completed;
          await tester.tap(find.byKey(const Key('roundPrimary')));
          await tester.pumpAndSettle();
          expect(repo.reads, 2);
        }
        expect(find.byType(WordRoundReport), findsOneWidget);
        expect(find.byType(WordRoundReportSkeleton), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final showGreeting in [false, true]) {
    testWidgets('round opening never blocks play: $showGreeting', (
      tester,
    ) async {
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await pumpPage(
        tester,
        WordRoundPage(
          feedbackRepository: GameFeedbackFake(),
          repository: RoundFake(),
          playbackRepository: audio,
          roundId: 41,
          showGreeting: showGreeting,
        ),
      );
      expect(find.byKey(const Key('wordRoundReactionBackdrop')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('grading results opens round without the greeting flag default', (
    tester,
  ) async {
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => WordSubmissionPage(
            repository: _AssignmentRepo(),
            courseId: 3,
            assignmentId: 6,
            playbackRepository: audio,
          ),
        ),
        GoRoute(
          path: '${RoundLocations.games}/round/:roundId',
          builder: (_, _) => const Scaffold(body: Text('Saved round')),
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
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Commute'));
    await tester.tap(find.text('Commute'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, RoundLocations.round(41));
    expect(router.state.uri.queryParameters['showGreeting'], 'false');
    expect(router.state.uri.queryParameters['view'], 'result');
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(WordSubmissionPage), findsOneWidget);
    expect(find.text('Excellent work'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'game catalog searches backend topics and clearing restores results',
    (tester) async {
      final repo = _TopicSearchRepository();
      final boundary = await pumpPage(tester, RoundCatalogPage(catalog: repo));
      expect(find.text('Everyday'), findsOneWidget);
      expect(repo.queries, [null]);
      await captureNavigation(tester, boundary, 'game-topics');
      await tester.enterText(find.byType(TextField), 'unmatched');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(repo.queries, [null, 'unmatched']);
      expect(find.text('Everyday'), findsNothing);
      expect(
        find.text(
          AppLocalizations.of(
            tester.element(find.byType(TextField)),
          ).vocabEmptyTopics,
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), '');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(repo.queries, [null, 'unmatched', null]);
      expect(find.text('Everyday'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('assignment detail presentation fits at $scale', (
      tester,
    ) async {
      final boundary = await pumpPage(
        tester,
        AssignmentEntryPage(
          repository: RoundFake(),
          courseId: 3,
          assignmentId: 6,
          initial: const WordAssignment(
            id: 6,
            courseId: 3,
            title: 'Luyện phát âm trong giao tiếp hằng ngày',
            description: 'Luyện các âm thường gặp để phát âm rõ ràng hơn.',
            courseName: 'Tiếng Anh giao tiếp',
            moduleType: 'PRONUNCIATION',
            refId: 2,
          ),
        ),
        width: 320,
        scale: scale,
        locale: 'vi',
      );
      expect(find.text('Bài tập'), findsNothing);
      final action = find.byKey(const Key('assignmentStartModule'));
      expect(tester.getBottomRight(action).dy, lessThanOrEqualTo(844));
      expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'assignment-detail-$scale');
    });
  }

  for (final view in [(320.0, 1.6, 'vi', false), (390.0, 1.0, 'en', true)]) {
    for (var position = 1; position <= 5; position++) {
      testWidgets('round layout $position $view', (tester) async {
        final repo = RoundFake()
          ..onStart = () async => Result.success(
            WordRoundMapper.round(
              roundJson(position: position, completed: position == 5),
            ),
          );
        final audio = VocabularyFakeAudio();
        addTearDown(audio.states.close);
        final boundary = await pumpPage(
          tester,
          WordRoundPage(
            feedbackRepository: GameFeedbackFake(),
            repository: repo,
            playbackRepository: audio,
            vocabularyId: 3,
          ),
          width: view.$1,
          scale: view.$2,
          locale: view.$3,
          dark: view.$4,
        );
        await dismiss(tester);
        expect(tester.takeException(), isNull);
        if (position == 2) {
          expect(audio.played, ['https://example.com/commute.mp3']);
          final options = find.byKey(const Key('roundOption-D'));
          final play = find.byKey(const Key('roundAudio-162'));
          await tester.ensureVisible(play);
          expect(
            tester.getTopLeft(play).dy,
            greaterThan(tester.getBottomLeft(options).dy),
          );
          await tester.pump();
          expect(audio.played, hasLength(1));
        }
        if (position == 3) {
          final slot = find.byKey(const Key('roundSlot-0'));
          final tile = find.byKey(const Key('roundTile-0'));
          final empty = tester.widget<OutlinedButton>(slot);
          expect(empty.onPressed, isNull);
          expect(
            empty.style!.side!.resolve({WidgetState.disabled})!.width,
            greaterThan(0),
          );
          expect(tester.getSize(slot), const Size(48, 48));
          final letter = tester
              .widget<Text>(
                find.descendant(of: tile, matching: find.byType(Text)),
              )
              .data!;
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pump();
          expect(
            find.descendant(of: slot, matching: find.text(letter)),
            findsOneWidget,
          );
          expect(tester.widget<OutlinedButton>(tile).onPressed, isNull);
          final backspace = find.byIcon(Icons.backspace_outlined);
          final second = find.byKey(const Key('roundTile-1'));
          await tester.ensureVisible(second);
          await tester.tap(second);
          await tester.pump();
          await tester.ensureVisible(backspace);
          await tester.tap(backspace);
          await tester.pump();
          expect(tester.widget<OutlinedButton>(second).onPressed, isNotNull);
          expect(tester.widget<OutlinedButton>(tile).onPressed, isNull);
          await tester.ensureVisible(slot);
          await tester.tap(slot);
          await tester.pump();
          expect(
            find.descendant(of: slot, matching: find.text('_')),
            findsOneWidget,
          );
          expect(tester.widget<OutlinedButton>(tile).onPressed, isNotNull);
          expect(repo.attempts, isEmpty);
          expect(tester.takeException(), isNull);
        }
        if (position == 4) {
          final input = find.byKey(const Key('roundTextAnswer'));
          await tester.ensureVisible(input);
          await tester.enterText(input, 'ae\u0301b');
          final controller = tester.widget<TextField>(input).controller!;
          controller.selection = const TextSelection.collapsed(offset: 3);
          await tester.pump();
          await tester.tap(find.byIcon(Icons.backspace_outlined));
          await tester.pump();
          expect(controller.text, 'ab');
          expect(controller.selection.extentOffset, 1);
          await tester.enterText(input, 'commutes');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pump();
          expect(repo.attempts, isEmpty);
          expect(
            tester
                .widget<FilledButton>(find.byKey(const Key('roundPrimary')))
                .onPressed,
            isNotNull,
          );
        }
        if (position == 5) {
          expect(find.text('100/100'), findsOneWidget);
          expect(find.byKey(const Key('roundReplay')), findsOneWidget);
          final report = find.byKey(const Key('roundGameReport'));
          expect(
            find.descendant(of: report, matching: find.byType(ListTile)),
            findsNWidgets(4),
          );
          expect(
            find.descendant(of: report, matching: find.byType(Card)),
            findsNothing,
          );
          expect(find.text('+15 XP'), findsNothing);
          expect(find.textContaining('Correct answer:'), findsNothing);
          final replay = find.byKey(const Key('roundReplay'));
          final done = find.byKey(const Key('roundPrimary'));
          expect(
            find.ancestor(of: replay, matching: find.byType(RoundFooter)),
            findsOneWidget,
          );
          final replayRect = tester.getRect(replay);
          final doneRect = tester.getRect(done);
          expect(replayRect.bottom, lessThan(doneRect.top));
          expect(done.hitTestable(), findsOneWidget);
          expect(replay.hitTestable(), findsOneWidget);
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -220),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(replay), replayRect);
          expect(tester.getRect(done), doneRect);
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, 1000),
          );
          await tester.pumpAndSettle();
        }
        await captureNavigation(
          tester,
          boundary,
          'round-$position-${view.$1}-${view.$3}',
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('choice spinner stays in selected action, retry freezes answer', (
    tester,
  ) async {
    final gate = Completer<Result<RoundAnswer>>();
    final repo = RoundFake()..onAnswer = (_) => gate.future;
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    await pumpPage(
      tester,
      WordRoundPage(
        feedbackRepository: GameFeedbackFake(),
        repository: repo,
        playbackRepository: audio,
        vocabularyId: 3,
      ),
    );
    await dismiss(tester);
    await tester.tap(find.byKey(const Key('roundOption-B')));
    await tester.pump();
    expect(find.byType(RoundSpinner), findsOneWidget);
    final indicator = find.descendant(
      of: find.byType(RoundSpinner),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(tester.getSize(indicator), const Size(16, 16));
    expect(
      find.descendant(
        of: find.byKey(const Key('roundOption-B')),
        matching: find.byType(RoundSpinner),
      ),
      findsOneWidget,
    );
    for (final key in ['A', 'B', 'C', 'D']) {
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(Key('roundOption-$key')))
            .onPressed,
        isNull,
      );
    }
    gate.complete(
      const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(find.byKey(const Key('roundOption-B')), findsOneWidget);
    final first = repo.attempts.single;
    repo.onAnswer = null;
    await tester.tap(find.byKey(const Key('roundPrimary')));
    await tester.pumpAndSettle();
    expect(repo.attempts.last.attemptId, first.attemptId);
    expect(repo.attempts.last.answer, 'B');
    expect(repo.attempts, hasLength(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final correct in [true, false]) {
    testWidgets(
      'scramble feedback uses tiles and live semantics only $correct',
      (tester) async {
        final repo = RoundFake()
          ..onStart = (() async =>
              Result.success(WordRoundMapper.round(roundJson(position: 3))))
          ..onAnswer = (attempt) async => Result.success(
            WordRoundMapper.answer({
              'answered': {
                ...questionJson(3, answered: true),
                'answer': attempt.answer,
                'correct': correct,
              },
              'speedBonus': false,
              'totalXp': 30,
              'currentStreak': 1,
              'nextQuestion': questionJson(4),
            }),
          );
        final audio = VocabularyFakeAudio();
        addTearDown(audio.states.close);
        final boundary = await pumpPage(
          tester,
          WordRoundPage(
            feedbackRepository: GameFeedbackFake(),
            repository: repo,
            playbackRepository: audio,
            vocabularyId: 3,
          ),
          width: 320,
          locale: 'vi',
        );
        await dismiss(tester);
        for (final index in [3, 1, 0, 5, 4, 2, 6]) {
          final tile = find.byKey(ValueKey('roundTile-$index'));
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('roundPrimary')));
        await tester.pumpAndSettle();
        await dismiss(tester);
        final slot = find.byKey(const ValueKey('roundSlot-0'));
        await tester.ensureVisible(slot);
        final button = tester.widget<OutlinedButton>(slot);
        final context = tester.element(slot);
        expect(
          button.style!.side!.resolve({WidgetState.disabled})!.color,
          roundFeedbackColor(context, correct),
        );
        expect(
          button.style!.backgroundColor!.resolve({WidgetState.disabled}),
          roundFeedbackBackground(context, correct),
        );
        expect(find.byIcon(Icons.check_circle_outline), findsNothing);
        expect(find.byIcon(Icons.cancel_outlined), findsNothing);
        final l = AppLocalizations.of(context);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.properties.liveRegion == true &&
                widget.properties.label ==
                    (correct ? l.vocabCorrect : l.vocabIncorrect),
          ),
          findsOneWidget,
        );
        expect(repo.attempts.single.answer, 'commute');
        await captureNavigation(tester, boundary, 'scramble-feedback-$correct');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
    testWidgets(
      'server feedback colors selected answer $correct without extra card',
      (tester) async {
        final repo = RoundFake()
          ..onAnswer = (attempt) async => Result.success(
            WordRoundMapper.answer({
              'answered': {
                ...questionJson(1, answered: true),
                'answer': attempt.answer,
                'correct': correct,
              },
              'speedBonus': false,
              'totalXp': 15,
              'currentStreak': 1,
              'nextQuestion': questionJson(2),
            }),
          );
        final audio = VocabularyFakeAudio();
        addTearDown(audio.states.close);
        final boundary = await pumpPage(
          tester,
          WordRoundPage(
            feedbackRepository: GameFeedbackFake(),
            repository: repo,
            playbackRepository: audio,
            vocabularyId: 3,
          ),
          width: 320,
          scale: 1.6,
          locale: 'vi',
        );
        await dismiss(tester);
        final selected = find.byKey(Key('roundOption-${correct ? 'B' : 'A'}'));
        await tester.ensureVisible(selected);
        await tester.tap(selected);
        await tester.pumpAndSettle();
        final button = tester.widget<OutlinedButton>(selected);
        final context = tester.element(selected);
        expect(
          button.style!.side!.resolve({WidgetState.disabled})!.color,
          roundFeedbackColor(context, correct),
        );
        expect(
          button.style!.backgroundColor!.resolve({WidgetState.disabled}),
          roundFeedbackBackground(context, correct),
        );
        expect(button.onPressed, isNull);
        expect(find.byType(Card), findsNothing);
        expect(find.textContaining('XP'), findsNothing);
        expect(
          find.byIcon(
            correct ? Icons.check_circle_outline : Icons.cancel_outlined,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await captureNavigation(tester, boundary, 'feedback-$correct');
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('assignment filters keep non-vocabulary assignments actionable', (
    tester,
  ) async {
    final repo = _AssignmentListRepo();
    final boundary = await pumpPage(
      tester,
      WordAssignmentsPage(repository: repo),
      width: 320,
      scale: 1.6,
      locale: 'vi',
    );
    final filters = find.byKey(const Key('assignmentStatusFilter'));
    final bar = tester.widget<AssignmentStatusDropdown>(filters);
    expect(bar.selected, AssignmentStatusFilter.all);
    expect(repo.filters, ['ALL']);
    final pronunciation = find.ancestor(
      of: find.text('Pronunciation assignment'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(pronunciation).onTap, isNotNull);
    final l = AppLocalizations.of(tester.element(filters));
    expect(find.text(l.roundPronunciationModule), findsOneWidget);
    await tester.tap(find.byKey(const Key('assignmentStatusMenu')));
    await tester.pumpAndSettle();
    await captureNavigation(tester, boundary, 'assignments-filter-menu');
    await tester.tap(find.text(l.roundGraded));
    await tester.pumpAndSettle();
    expect(repo.filters, ['ALL', 'GRADED']);
    expect(
      tester.widget<AssignmentStatusDropdown>(filters).selected,
      AssignmentStatusFilter.graded,
    );
    expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    expect(tester.takeException(), isNull);
    await captureNavigation(tester, boundary, 'assignments-filter');
    repo
      ..moduleType = 'VOCABULARY'
      ..submissionStatus = 'GRADED'
      ..title = 'Bài tập Flashcard: Ôn tập 10 từ vựng Tuần 1';
    final normalBoundary = await pumpPage(
      tester,
      WordAssignmentsPage(repository: repo),
      width: 390,
      locale: 'vi',
    );
    expect(tester.takeException(), isNull);
    await captureNavigation(tester, normalBoundary, 'assignments-card-390');
    await tester.pumpWidget(const SizedBox());
  });

  for (final module in [
    'VOCABULARY',
    'SPEAKING',
    'PRONUNCIATION',
    'READING',
    'LISTENING',
    'GRAMMAR',
  ]) {
    testWidgets('graded $module card opens report and Back retains filter', (
      tester,
    ) async {
      final repo = _AssignmentListRepo()
        ..moduleType = module
        ..submissionStatus = 'GRADED';
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      final router = GoRouter(
        initialLocation: RoundLocations.assignments,
        routes: [
          GoRoute(
            path: RoundLocations.assignments,
            builder: (_, _) => WordAssignmentsPage(repository: repo),
            routes: [
              GoRoute(
                path: ':courseId/:assignmentId',
                builder: (_, _) =>
                    const Scaffold(body: Text('Assignment entry')),
                routes: [
                  GoRoute(
                    path: 'submission',
                    builder: (_, state) => WordSubmissionPage(
                      repository: _AssignmentRepo(),
                      courseId: int.parse(state.pathParameters['courseId']!),
                      assignmentId: int.parse(
                        state.pathParameters['assignmentId']!,
                      ),
                      playbackRepository: audio,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          locale: const Locale('vi'),
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      final filters = find.byKey(const Key('assignmentStatusFilter'));
      tester
          .widget<AssignmentStatusDropdown>(filters)
          .onSelected(AssignmentStatusFilter.graded);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pronunciation assignment'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, RoundLocations.submission(3, 6));
      expect(find.text('Kết quả chấm'), findsOneWidget);
      expect(find.text('Excellent work'), findsOneWidget);
      expect(find.text('Assignment entry'), findsNothing);
      expect(repo.wordReads, 0);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, RoundLocations.assignments);
      expect(
        tester.widget<AssignmentStatusDropdown>(filters).selected,
        AssignmentStatusFilter.graded,
      );
      expect(repo.filters, ['ALL', 'GRADED', 'GRADED']);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final status in [null, 'SUBMITTED', 'LATE']) {
    testWidgets('ungraded $status card still opens assignment entry', (
      tester,
    ) async {
      final repo = _AssignmentListRepo()..submissionStatus = status;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => WordAssignmentsPage(repository: repo),
          ),
          GoRoute(
            path: RoundLocations.assignment(3, 6),
            builder: (_, _) => const Scaffold(body: Text('Assignment entry')),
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
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pronunciation assignment'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, RoundLocations.assignment(3, 6));
      expect(find.text('Assignment entry'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final module in ['SPEAKING', 'PRONUNCIATION']) {
    testWidgets('assignment detail opens existing $module route', (
      tester,
    ) async {
      final refId = module == 'SPEAKING' ? 3 : 2;
      final target = module == 'SPEAKING'
          ? '/practice/speaking'
          : '/practice/pronunciation/assignment/:exampleWordId';
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => AssignmentEntryPage(
              repository: RoundFake(),
              courseId: 3,
              assignmentId: 6,
              initial: WordAssignment(
                id: 6,
                courseId: 3,
                title: 'Assigned practice',
                moduleType: module,
                refId: refId,
                submissionStatus: 'SUBMITTED',
              ),
            ),
          ),
          GoRoute(
            path: target,
            builder: (_, state) => Scaffold(
              body: Text(
                module == 'SPEAKING'
                    ? 'speaking:${state.uri.queryParameters['scenarioId']}:${state.uri.queryParameters['assignmentId']}'
                    : 'ipa:${state.pathParameters['exampleWordId']}:${state.uri.queryParameters['courseId']}:${state.uri.queryParameters['assignmentStatus']}',
              ),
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
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('assignmentStartModule')));
      await tester.pumpAndSettle();

      expect(
        find.text(module == 'SPEAKING' ? 'speaking:3:6' : 'ipa:2:3:SUBMITTED'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    testWidgets('history report fits compact large-text layout $dark', (
      tester,
    ) async {
      final boundary = await pumpPage(
        tester,
        RoundHistoryPage(repository: RoundFake()),
        width: 320,
        scale: 1.6,
        locale: 'vi',
        dark: dark,
      );
      expect(find.text('Commute'), findsOneWidget);
      expect(find.text('100/100'), findsOneWidget);
      expect(find.text('4/4'), findsOneWidget);
      expect(find.text('38s'), findsOneWidget);
      expect(find.text('+60'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'history-$dark');
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final status in [null, 'SUBMITTED', 'GRADED']) {
    testWidgets('assignment permission and layout $status', (tester) async {
      final repo = _AssignmentRepo()..status = status;
      final boundary = await pumpPage(
        tester,
        RoundWordsPage(repository: repo, courseId: 3, assignmentId: 6),
        width: 320,
        scale: 1.6,
        locale: 'vi',
      );
      final submit = tester.widget<FilledButton>(
        find.byKey(const Key('roundSubmitAssignment')),
      );
      expect(submit.onPressed != null, status != 'GRADED');
      expect(find.byKey(const Key('roundWord-3')), findsOneWidget);
      expect(find.text('Cần chơi lại'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'assignment-${status ?? 'todo'}',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'missing words refresh and highlight; unavailable locks actions',
    (tester) async {
      final repo = _AssignmentRepo()
        ..failure = const RoundFailureDetails(9014, missingVocabularyIds: [3]);
      await pumpPage(
        tester,
        RoundWordsPage(repository: repo, courseId: 3, assignmentId: 6),
      );
      await tester.tap(find.byKey(const Key('roundSubmitAssignment')));
      await tester.pumpAndSettle();
      expect(repo.wordReads, 2);
      final tile = find.byKey(const Key('roundWord-3'));
      final card = tester.widget<Card>(
        find.ancestor(of: tile, matching: find.byType(Card)),
      );
      expect(
        card.color,
        Theme.of(tester.element(tile)).colorScheme.errorContainer,
      );
      expect(tile.hitTestable(), findsOneWidget);
      repo.failure = const RoundFailureDetails(9015);
      await tester.tap(find.byKey(const Key('roundSubmitAssignment')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('roundSubmitAssignment')),
            )
            .onPressed,
        isNull,
      );
      expect(tester.widget<ListTile>(tile).onTap, isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final legacy in [false, true]) {
    testWidgets('submitted immutable snapshot and legacy result $legacy', (
      tester,
    ) async {
      final repo = _AssignmentRepo()..legacy = legacy;
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      final boundary = await pumpPage(
        tester,
        WordSubmissionPage(
          repository: repo,
          courseId: 3,
          assignmentId: 6,
          playbackRepository: audio,
        ),
        width: 320,
        scale: 1.6,
        locale: 'vi',
      );
      expect(find.text('Excellent work'), findsOneWidget);
      expect(find.text('Kết quả chấm'), findsOneWidget);
      expect(find.text('90 / 100', findRichText: true), findsOneWidget);
      expect(find.text('Commute'), legacy ? findsNothing : findsOneWidget);
      expect(find.textContaining('FILL_CONTEXT'), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'submission-$legacy');
      await tester.pumpWidget(const SizedBox());
    });
  }
}

Future<void> dismiss(WidgetTester tester) async {
  final close = find.byKey(const Key('wordRoundDismissReaction'));
  if (close.evaluate().isNotEmpty) {
    await tester.tap(close);
    await tester.pumpAndSettle();
  }
}

Future<GlobalKey> pumpPage(
  WidgetTester tester,
  Widget page, {
  double width = 390,
  double scale = 1,
  String locale = 'en',
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => page)],
  );
  addTearDown(router.dispose);
  final boundary = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: MaterialApp.router(
        routerConfig: router,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: buildTestNotificationHost(context, child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return boundary;
}

class _TopicSearchRepository extends VocabularyFakeRepository {
  final queries = <String?>[];
  @override
  Future<Result<VocabPage<VocabularyTopic>>> getTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
  }) async {
    queries.add(nameSearch);
    return Result.success(
      VocabPage(
        items: nameSearch == null ? [vocabularyTestTopic] : [],
        page: page,
        totalPages: 1,
        totalElements: nameSearch == null ? 1 : 0,
      ),
    );
  }
}

class _AssignmentRepo extends RoundFake {
  String? status;
  bool legacy = false;
  RoundFailureDetails? failure;
  @override
  Future<Result<RoundWordList>> assignmentWords(
    int courseId,
    int assignmentId,
  ) async {
    wordReads++;
    return Result.success(
      WordRoundMapper.words({
        ...wordsJson(),
        'assignment': {
          'assignmentId': 6,
          'title': 'Daily life practice',
          'assignedAt': '2026-10-15T09:40:58',
          'deadlineAt': '2027-01-15T23:59:00',
          'available': true,
          'canSubmit': true,
          'submissionStatus': status,
        },
        'words': [
          {
            'vocabularyId': 3,
            'word': 'Commute',
            'status': 'REPLAY_NEEDED',
            'lastScore': 0,
          },
        ],
      }),
    );
  }

  @override
  Future<Result<WordSubmission>> submitAssignment(
    int courseId,
    int assignmentId, [
    int? resultRefId,
  ]) async => Result.failure(
    AppFailure(code: AppErrorCode.server, message: 'rejected', cause: failure),
  );
  @override
  Future<Result<WordSubmission>> submission(
    int courseId,
    int assignmentId,
  ) async => Result.success(
    WordAssignmentMapper.submission({
      'submission': {
        'id': 7,
        'assignmentId': 6,
        'status': 'GRADED',
        'score': 90,
        'teacherCommentText': 'Excellent work',
        'submittedAt': '2026-10-15T10:05:00',
      },
      'result': {
        'overallScore': 75,
        'durationSeconds': 410,
        if (!legacy)
          'vocabularySnapshot': {
            'wordCount': 1,
            'averageScore': 75.0,
            'totalDurationSeconds': 410,
            'words': [
              {
                'vocabularyId': 3,
                'word': 'Commute',
                'roundId': 41,
                'score': 75,
                'attempts': 2,
                'wrongGameTypes': ['FILL_CONTEXT'],
                'completedAt': '2026-10-15T10:02:49',
              },
            ],
          },
      },
    }, detail: true),
  );
}

class _AssignmentListRepo extends RoundFake {
  final filters = <String>[];
  String moduleType = 'PRONUNCIATION';
  String title = 'Pronunciation assignment';
  String? submissionStatus;
  @override
  Future<Result<VocabPage<WordAssignment>>> assignments({
    String status = 'ALL',
    int page = 0,
    int size = 20,
  }) async {
    filters.add(status);
    return Result.success(
      VocabPage(
        items: [
          WordAssignment(
            id: 6,
            courseId: 3,
            title: title,
            moduleType: moduleType,
            submissionStatus: submissionStatus,
            courseName: 'Tiếng Anh Giao Tiếp Toàn Diện',
            deadlineAt: DateTime(2026, 9, 30, 3, 9),
            wordCount: moduleType == 'VOCABULARY' ? 3 : null,
          ),
        ],
        page: 0,
        totalPages: 1,
        totalElements: 1,
      ),
    );
  }
}
