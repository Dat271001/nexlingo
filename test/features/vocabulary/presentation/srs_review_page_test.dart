import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_result_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/flashcard_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';

final _captureKey = GlobalKey();

void main() {
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);

  testWidgets('background and covered route pause accepted feedback', (
    tester,
  ) async {
    final repo = VocabularyFakeRepository();
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    await tester.pumpWidget(
      _app(
        FlashcardPage(
          repository: repo,
          playbackRepository: audio,
          review: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('vocabRecallInput')), 'answer');
    await tester.pump();
    await tester.tap(find.byKey(const Key('vocabCheckRecall')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('vocabRate-GOOD')));
    await tester.tap(find.byKey(const Key('vocabRate-GOOD')));
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('cat'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final context = tester.element(find.byType(FlashcardPage));
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => const AlertDialog(content: Text('Covered')),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(repo.reviews, hasLength(1));
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(find.text('cat'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('sun'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('zero due is centered without actions and Back exits', (
    tester,
  ) async {
    final repo = _PendingQueue();
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    final router = GoRouter(
      initialLocation: '/review',
      routes: [
        GoRoute(
          path: '/review',
          builder: (_, _) => FlashcardPage(
            repository: repo,
            playbackRepository: audio,
            review: true,
          ),
        ),
        GoRoute(
          path: AppRoutes.learning,
          builder: (_, _) => const Scaffold(body: Text('Learning destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump();
    expect(find.byType(NexLingoSkeleton), findsOneWidget);
    expect(find.byType(FlashcardView), findsNothing);
    repo.pending.complete(
      const Result.success(
        VocabularyDuePage(
          items: [],
          dueCount: 0,
          page: 0,
          totalPages: 0,
          totalElements: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up on due words"), findsOneWidget);
    expect(find.byType(FlashcardView), findsNothing);
    expect(find.byKey(const Key('vocabLearnNewWords')), findsNothing);
    expect(find.text('Check more due words'), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(
      tester.getCenter(find.byType(AppEmptyState)).dy,
      closeTo(tester.getCenter(find.byType(RefreshIndicator)).dy, 1),
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Learning destination'), findsOneWidget);
    expect(repo.reviews, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (width, scale) in [
    (320.0, 1.6),
    (360.0, 1.0),
    (390.0, 1.0),
    (430.0, 1.6),
  ]) {
    for (final language in ['en', 'vi']) {
      testWidgets(
        'all ratings fit $width/$scale/$language; receipt comes from backend',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final repo = VocabularyFakeRepository()
            ..words = vocabularyTestWords.take(2).toList()
            ..reviewPending = Completer();
          final audio = VocabularyFakeAudio();
          addTearDown(audio.states.close);
          await tester.pumpWidget(
            _app(
              FlashcardPage(
                repository: repo,
                playbackRepository: audio,
                review: true,
              ),
              language: language,
              scale: scale,
            ),
          );
          await tester.pumpAndSettle();
          await captureNavigation(
            tester,
            _captureKey,
            'recall-${width.toInt()}-$language-front',
          );
          expect(
            find.text(vocabularyTestWords.first.definitionVi!),
            findsNothing,
          );
          expect(find.byKey(const Key('vocabRate-GOOD')), findsOneWidget);
          final l = AppLocalizations.of(
            tester.element(find.byType(FlashcardPage)),
          );
          expect(find.text(l.vocabReveal), findsNothing);
          expect(find.text(l.vocabRecallPrompt), findsNothing);
          expect(
            tester.getSize(find.byType(FlashcardView)).height,
            lessThanOrEqualTo(320),
          );
          final input = find.byKey(const Key('vocabRecallInput'));
          await tester.enterText(input, 'my answer');
          await tester.tap(find.byKey(const Key('vocabCheckRecall')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('vocabCheckRecall')));
          await tester.pumpAndSettle();
          expect(repo.reviews, isEmpty);
          expect(
            find.text(vocabularyTestWords.first.definitionVi!),
            findsOneWidget,
          );
          await captureNavigation(
            tester,
            _captureKey,
            'recall-${width.toInt()}-$language-back',
          );
          expect(
            find.text(vocabularyTestWords.first.ipaTranscription!),
            findsOneWidget,
          );
          for (final rating in ReviewRating.values) {
            final finder = find.byKey(Key('vocabRate-${rating.backendValue}'));
            await tester.ensureVisible(finder);
            final bounds = tester.getRect(finder);
            expect(bounds.height, greaterThanOrEqualTo(48));
            expect(bounds.left, greaterThanOrEqualTo(0));
            expect(bounds.right, lessThanOrEqualTo(width));
            expect(tester.takeException(), isNull);
          }
          expect(find.byKey(const Key('vocabNext')), findsNothing);
          final good = find.byKey(const Key('vocabRate-GOOD'));
          await tester.ensureVisible(good);
          final buttonSize = tester.getSize(good);
          await tester.tap(good);
          await tester.tap(good);
          await tester.pump();
          expect(repo.reviews, hasLength(1));
          expect(tester.getSize(good), buttonSize);
          expect(find.byType(NexLingoLoader), findsOneWidget);
          expect(
            find.descendant(of: good, matching: find.byType(NexLingoLoader)),
            findsOneWidget,
          );
          expect(find.text(l.vocabSubmitting), findsNothing);
          expect(find.byType(LinearProgressIndicator), findsOneWidget);
          for (final rating in ReviewRating.values) {
            final button = find.byKey(Key('vocabRate-${rating.backendValue}'));
            expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
          }
          await captureNavigation(
            tester,
            _captureKey,
            'recall-${width.toInt()}-$language-submitting',
          );
          repo.reviewPending!.complete(
            Result.success(
              ReviewReceipt(
                vocabularyId: 1,
                newStatus: VocabularyStatus.mastered,
                intervalDays: 17,
                nextReviewAt: DateTime.utc(2030, 6, 1),
                xpEarned: 9,
              ),
            ),
          );
          await tester.pump();
          expect(find.text(l.vocabMastered), findsWidgets);
          expect(find.text(l.vocabReviewInterval(17)), findsNothing);
          expect(find.text(l.vocabEarnedXp(9)), findsNothing);
          expect(find.text(l.vocabSaved), findsNothing);
          expect(find.byType(NexLingoLoader), findsNothing);
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          expect(find.text('sun'), findsOneWidget);
          expect(find.byKey(const Key('vocabRate-GOOD')), findsOneWidget);
          expect(tester.widget<TextField>(input).controller!.text, isEmpty);
          repo.reviewPending = null;
          await tester.ensureVisible(good);
          await tester.tap(good);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump(const Duration(milliseconds: 250));
          expect(find.byType(FlashcardResultPage), findsOneWidget);
          expect(find.byType(FlashcardView), findsNothing);
          expect(find.byKey(const Key('vocabRecallInput')), findsNothing);
          expect(find.byKey(const Key('vocabRate-GOOD')), findsNothing);
          expect(find.byType(NexLingoMascot), findsOneWidget);
          expect(find.text(l.vocabEarnedXp(14)), findsOneWidget);
          await captureNavigation(
            tester,
            _captureKey,
            'recall-${width.toInt()}-$language-result',
          );
          expect(find.byKey(const Key('vocabSessionAgain')), findsNothing);
          expect(find.text(l.vocabCheckMoreReviews), findsNothing);
          expect(find.byType(BackButton), findsOneWidget);
          expect(find.byIcon(Icons.close), findsNothing);
          expect(repo.reviews, hasLength(2));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  testWidgets(
    'submit failure uses actionless banner and re-enables rating after expiry',
    (tester) async {
      final repo = VocabularyFakeRepository()..failWrites = true;
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(
          FlashcardPage(
            repository: repo,
            playbackRepository: audio,
            review: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('vocabRecallInput')),
        'answer',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('vocabCheckRecall')));
      await tester.pumpAndSettle();
      final good = find.byKey(const Key('vocabRate-GOOD'));
      await tester.ensureVisible(good);
      await tester.tap(good);
      await tester.pumpAndSettle();
      expect(find.byType(AppNotificationBanner), findsOneWidget);
      expect(AppNotification.listenable.value!.onAction, isNull);
      expect(find.text('Try again'), findsNothing);
      expect(tester.widget<OutlinedButton>(good).onPressed, isNotNull);
      expect(find.byType(NexLingoLoader), findsNothing);
      expect(
        find.text(vocabularyTestWords.first.definitionVi!),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(AppNotificationBanner), findsNothing);
      expect(find.text('Try again'), findsNothing);
      repo.failWrites = false;
      await tester.ensureVisible(good);
      await tester.tap(good);
      await tester.pump();
      expect(repo.reviews.last, repo.reviews.first);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('sun'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final (width, height, scale) in [
    (390.0, 844.0, 1.0),
    (320.0, 568.0, 1.6),
    (844.0, 390.0, 1.0),
  ]) {
    testWidgets('empty review centers at $width/$height/$scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = VocabularyFakeRepository()..emptyDue = true;
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(
          FlashcardPage(
            repository: repo,
            playbackRepository: audio,
            review: true,
          ),
          language: 'vi',
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(FlashcardPage)));
      expect(find.text(l.vocabEmptyReview), findsOneWidget);
      expect(find.text(l.vocabLearnNewWords), findsNothing);
      expect(find.text(l.vocabCheckMoreReviews), findsNothing);
      expect(
        tester.getCenter(find.byType(AppEmptyState)).dy,
        closeTo(tester.getCenter(find.byType(RefreshIndicator)).dy, 1),
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        _captureKey,
        'empty-review-${width.toInt()}',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Check needs text and only colors the meaning input border', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = VocabularyFakeRepository();
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    await tester.pumpWidget(
      _app(
        FlashcardPage(
          repository: repo,
          playbackRepository: audio,
          review: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final input = find.byKey(const Key('vocabRecallInput'));
    final check = find.byKey(const Key('vocabCheckRecall'));
    final context = tester.element(input);
    InputDecoration decoration() => tester.widget<TextField>(input).decoration!;
    final initialFill = decoration().fillColor;
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    await tester.enterText(input, '   ');
    await tester.pump();
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('vocabRevealedMeaning')), findsNothing);

    await tester.enterText(input, 'wrong');
    await tester.pump();
    expect(tester.widget<FilledButton>(check).onPressed, isNotNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('vocabRevealedMeaning')), findsNothing);
    expect(decoration().enabledBorder, isNull);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(
      decoration().enabledBorder!.borderSide.color,
      Theme.of(context).colorScheme.error,
    );
    expect(decoration().fillColor, initialFill);
    expect(decoration().errorText, isNull);
    expect(find.byKey(const Key('vocabRevealedMeaning')), findsOneWidget);
    await captureNavigation(tester, _captureKey, 'recall-incorrect-border');

    await tester.enterText(input, '  A   SMALL pet  ');
    await tester.pump();
    expect(decoration().enabledBorder, isNull);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(
      decoration().enabledBorder!.borderSide.color,
      context.appColors.success,
    );
    expect(
      decoration().focusedBorder!.borderSide.color,
      context.appColors.success,
    );
    expect(decoration().fillColor, initialFill);
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
    await captureNavigation(tester, _captureKey, 'recall-correct-border');

    final good = find.byKey(const Key('vocabRate-GOOD'));
    await tester.ensureVisible(good);
    await tester.tap(good);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
    expect(decoration().enabledBorder, isNull);
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('result hides missing XP and does not submit again on replay', (
    tester,
  ) async {
    final repo = VocabularyFakeRepository()
      ..words = [vocabularyTestWords.first]
      ..reviewPending = Completer();
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    await tester.pumpWidget(
      _app(FlashcardPage(repository: repo, playbackRepository: audio)),
    );
    await tester.pumpAndSettle();
    final rating = find.byKey(const Key('vocabRate-AGAIN'));
    await tester.ensureVisible(rating);
    await tester.tap(rating);
    await tester.pump();
    expect(
      find.descendant(of: rating, matching: find.byType(NexLingoLoader)),
      findsOneWidget,
    );
    repo.reviewPending!.complete(
      const Result.success(ReviewReceipt(vocabularyId: 1)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(FlashcardResultPage), findsOneWidget);
    expect(find.text('XP earned'), findsNothing);
    expect(find.text('+0 XP'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('vocabSessionAgain')));
    await tester.tap(find.byKey(const Key('vocabSessionAgain')));
    await tester.pumpAndSettle();
    expect(find.byType(FlashcardView), findsOneWidget);
    expect(repo.reviews, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Check accepts one complete meaning but not a partial phrase', (
    tester,
  ) async {
    final repo = VocabularyFakeRepository()
      ..words = const [
        VocabularyWord(
          id: 1,
          word: 'schedule',
          definitionVi:
              'lịch trình, thời gian biểu; kế hoạch / chương trình\nthời khóa biểu',
        ),
      ];
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    await tester.pumpWidget(
      _app(
        FlashcardPage(
          repository: repo,
          playbackRepository: audio,
          review: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final input = find.byKey(const Key('vocabRecallInput'));
    final check = find.byKey(const Key('vocabCheckRecall'));
    final context = tester.element(input);
    for (final (answer, matches) in [
      ('  LỊCH   TRÌNH  ', true),
      ('thời gian biểu', true),
      ('kế hoạch', true),
      ('chương trình', true),
      ('thời khóa biểu', true),
      ('lịch', false),
      ('con mèo', false),
    ]) {
      await tester.enterText(input, answer);
      await tester.pump();
      await tester.tap(check);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(input)
            .decoration!
            .enabledBorder!
            .borderSide
            .color,
        matches
            ? context.appColors.success
            : Theme.of(context).colorScheme.error,
        reason: answer,
      );
    }
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}

Widget _app(Widget child, {String language = 'en', double scale = 1}) =>
    MaterialApp(
      theme: navigationCaptureTheme(AppTheme.light()),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => AppNotificationHost(
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
      home: RepaintBoundary(key: _captureKey, child: child),
    );

class _PendingQueue extends VocabularyFakeRepository {
  final pending = Completer<Result<VocabularyDuePage>>();
  @override
  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  }) => pending.future;
}
