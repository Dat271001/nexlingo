import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/data/dto/review_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/review_session.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/review_session_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/review_word_history.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';
import '../review_v2_fixtures.dart';

Future<void> pumpReview(
  WidgetTester tester,
  ReviewFakeRepository repo, {
  double width = 390,
  double scale = 1,
  String locale = 'vi',
  double keyboard = 0,
  Widget? child,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final audio = VocabularyFakeAudio();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await audio.states.close();
  });
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('review-capture'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: navigationCaptureTheme(
          AppTheme.light(),
          force: const bool.fromEnvironment('REVIEW_CAPTURE'),
        ),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: child!,
        ),
        home:
            child ??
            ReviewSessionPage(repository: repo, playbackRepository: audio),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(
    () => loadNavigationCaptureFonts(
      force: const bool.fromEnvironment('REVIEW_CAPTURE'),
    ),
  );
  for (final type in reviewTypes) {
    for (final config in [
      (320.0, 1.6, 'vi'),
      (390.0, 1.0, 'en'),
      (800.0, 1.3, 'vi'),
    ]) {
      testWidgets('$type fits ${config.$1}/${config.$2}/${config.$3}', (
        tester,
      ) async {
        final repo = ReviewFakeRepository()
          ..value = ReviewMapper.session(reviewSessionJson(type: type));
        await pumpReview(
          tester,
          repo,
          width: config.$1,
          scale: config.$2,
          locale: config.$3,
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('review-primary')), findsOneWidget);
        expect(repo.submissions, isEmpty);
        if (const bool.fromEnvironment('REVIEW_CAPTURE')) {
          if ((type == 'MATCH_PAIRS' && config.$1 == 320) ||
              (type == 'TYPE_FROM_MEANING' && config.$1 == 390) ||
              (type == 'PICK_IPA' && config.$1 == 800)) {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const Key('review-capture')),
            );
            await tester.runAsync(() async {
              final image = await boundary.toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File(
                'artifacts/ui-review/adaptive-v2/$type-${config.$1}.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
        }
      });
    }
  }
  testWidgets('choice selection, deselection, hint and server feedback', (
    tester,
  ) async {
    final repo = ReviewFakeRepository()
      ..value = ReviewMapper.session(reviewSessionJson(type: 'PICK_IPA'));
    await pumpReview(tester, repo, locale: 'en');
    final primary = find.byKey(const Key('review-primary'));
    expect(tester.widget<FilledButton>(primary).onPressed, isNull);
    await tester.tap(find.byKey(const Key('review-option-A')));
    await tester.pump();
    expect(tester.widget<FilledButton>(primary).onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('review-option-A')));
    await tester.pump();
    expect(tester.widget<FilledButton>(primary).onPressed, isNull);
    await tester.ensureVisible(find.byKey(const Key('review-hint')));
    await tester.tap(find.byKey(const Key('review-hint')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-option-B')), findsNothing);
    await tester.tap(find.byKey(const Key('review-option-A')));
    await tester.pump();
    repo.answerPending = Completer();
    await tester.tap(primary);
    await tester.pump();
    expect(tester.widget<FilledButton>(primary).onPressed, isNull);
    repo.answerPending!.complete(
      Result.success(
        ReviewMapper.answer({...reviewAnswerJson(), 'expectedAnswer': 'A'}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);
    expect(repo.submissions.single.$3.answer, 'A');
    await tester.tap(primary);
    await tester.pumpAndSettle();
    expect(find.text('Review results'), findsOneWidget);
  });
  testWidgets(
    'typing remains reachable with keyboard; whitespace cannot submit',
    (tester) async {
      final repo = ReviewFakeRepository();
      await pumpReview(tester, repo, width: 320, scale: 1.6, keyboard: 300);
      await tester.enterText(find.byKey(const Key('review-answer')), ' ');
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('review-primary')))
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byKey(const Key('review-answer')), 'harvest');
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('review-primary')));
      await tester.pumpAndSettle();
      expect(repo.submissions.single.$3.answer, 'harvest');
    },
  );
  testWidgets('scramble uses distinct repeated-letter tiles', (tester) async {
    final repo = ReviewFakeRepository()
      ..value = ReviewMapper.session(reviewSessionJson(type: 'SCRAMBLE'));
    await pumpReview(tester, repo);
    await tester.tap(find.byKey(const Key('review-letter-2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('review-letter-3')));
    await tester.pump();
    expect(find.text('tt'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review-letter-2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('review-primary')));
    await tester.pumpAndSettle();
    expect(repo.submissions.single.$3.answer, 't');
  });
  testWidgets('tap matching sends vocabulary identities and keys', (
    tester,
  ) async {
    final repo = ReviewFakeRepository()
      ..value = ReviewMapper.session(reviewSessionJson(type: 'MATCH_PAIRS'));
    await pumpReview(tester, repo);
    for (var i = 1; i <= 4; i++) {
      final word = find.byKey(Key('review-word-$i')),
          meaning = find.byKey(
            Key('review-meaning-${['A', 'B', 'C', 'D'][i - 1]}'),
          );
      await tester.ensureVisible(word);
      await tester.tap(word);
      await tester.pump();
      await tester.ensureVisible(meaning);
      await tester.tap(meaning);
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('review-primary')));
    await tester.pumpAndSettle();
    expect(repo.submissions.single.$3.pairs.map((p) => p.vocabularyId), [
      1,
      2,
      3,
      4,
    ]);
  });
  testWidgets('history loads on demand and legacy FAIR stays readable', (
    tester,
  ) async {
    final repo = ReviewFakeRepository();
    await pumpReview(
      tester,
      repo,
      locale: 'en',
      child: Scaffold(
        body: ListView(
          children: [
            ReviewWordHistoryView(repository: repo, wordId: 5),
            Builder(
              builder: (context) => Text(
                vocabularyStatusLabel(context, VocabularyStatus.proficient),
              ),
            ),
            Builder(
              builder: (context) => Text(
                vocabularyStatusLabel(context, VocabularyStatus.unknown),
              ),
            ),
          ],
        ),
      ),
    );
    expect(repo.histories, 0);
    expect(find.text('Proficient'), findsOneWidget);
    expect(find.text('Mastered'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review-word-history')));
    await tester.pumpAndSettle();
    expect(repo.histories, 1);
    expect(find.text('Recall: 82%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('empty due review has no answer controls', (tester) async {
    final repo = ReviewFakeRepository()
      ..startFailure = const AppFailure(
        code: AppErrorCode.validation,
        message: 'none',
        cause: ReviewProblem.noDue,
      );
    await pumpReview(tester, repo, locale: 'en');
    expect(find.text('No words are due for review'), findsOneWidget);
    expect(find.byKey(const Key('review-primary')), findsNothing);
    expect(repo.completes, 0);
  });
  testWidgets('missing listening media never reveals a word fallback', (
    tester,
  ) async {
    final repo = ReviewFakeRepository()
      ..value = ReviewMapper.session(
        reviewSessionJson(
          exercises: [
            {
              ...reviewExerciseJson('DICTATION'),
              'question': {'word': 'secret answer', 'audioUrl': null},
            },
          ],
        ),
      );
    await pumpReview(tester, repo, locale: 'en');
    expect(find.text('secret answer'), findsNothing);
    final l = AppLocalizations.of(
      tester.element(find.byType(ReviewSessionPage)),
    );
    expect(find.text(l.vocabRetry), findsOneWidget);
    expect(repo.submissions, isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets('known-check mode hides hints even if payload allows them', (
    tester,
  ) async {
    final repo = ReviewFakeRepository()
      ..value = ReviewMapper.session({
        ...reviewSessionJson(),
        'mode': 'KNOWN_CHECK',
      });
    await pumpReview(tester, repo);
    expect(find.byKey(const Key('review-hint')), findsNothing);
  });
  testWidgets('unsupported content has reload, never a usable submit', (
    tester,
  ) async {
    final repo = ReviewFakeRepository()
      ..value = ReviewMapper.session(reviewSessionJson(type: 'FUTURE'));
    await pumpReview(tester, repo, locale: 'en');
    expect(find.text('This exercise is not available yet'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('review-primary')))
          .onPressed,
      isNull,
    );
  });
}
