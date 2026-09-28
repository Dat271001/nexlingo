import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/progress/presentation/progress_page.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../app/router/navigation_capture.dart';
import '../vocabulary/helpers/vocabulary_fakes.dart';

class _Repository extends VocabularyFakeRepository {
  int statsCalls = 0, summaryCalls = 0;
  Completer<Result<VocabularyStats>>? pending;
  bool fail = false;
  VocabularyStats stats = const VocabularyStats(
    totalXp: 127,
    currentStreak: 0,
    longestStreak: 9,
  );
  VocabularySummary summary = const VocabularySummary(
    total: 20,
    masteredCount: 3,
  );
  @override
  Future<Result<VocabularyStats>> getStats() async {
    statsCalls++;
    if (pending != null) return pending!.future;
    return fail
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'private backend text',
            ),
          )
        : Result.success(stats);
  }

  @override
  Future<Result<VocabularySummary>> getSummary() async {
    summaryCalls++;
    return Result.success(summary);
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Repository repo, {
  double width = 390,
  double scale = 1,
  bool dark = false,
  GlobalKey? boundary,
}) async {
  tester.view.physicalSize = Size(width, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: boundary == null ? const Locale('en') : const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => RepaintBoundary(
        key: boundary,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
      home: ProgressPage(repository: repo),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final width in [320.0, 360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('progress cards $width/$scale fit and history is reachable', (
        tester,
      ) async {
        final boundary = GlobalKey();
        await _pump(
          tester,
          _Repository()
            ..summary = const VocabularySummary(
              total: 20,
              masteredCount: 3,
              dueTodayCount: 5,
            ),
          width: width,
          scale: scale,
          dark: width == 430,
          boundary: boundary,
        );
        await tester.pumpAndSettle();
        expect(find.text('15%'), findsOneWidget);
        if (width >= 360 && scale == 1) {
          expect(
            tester.getSize(find.byKey(const Key('progressXp'))).height,
            tester.getSize(find.byKey(const Key('progressStreak'))).height,
          );
        }
        for (final element in find.byType(RichText).evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          expect(paragraph.didExceedMaxLines, isFalse);
          final painter = TextPainter(
            text: paragraph.text,
            textScaler: paragraph.textScaler,
            textDirection: paragraph.textDirection,
          )..layout(maxWidth: paragraph.size.width);
          for (final line in painter.computeLineMetrics()) {
            expect(
              line.width,
              lessThanOrEqualTo(paragraph.size.width + .1),
              reason: paragraph.text.toPlainText(),
            );
          }
          painter.dispose();
        }
        await captureNavigation(tester, boundary, 'progress-$width-$scale');
        final history = find.byKey(const Key('progressHistory'));
        await tester.scrollUntilVisible(history, 250);
        await tester.pumpAndSettle();
        expect(history.hitTestable(), findsOneWidget);
        await captureNavigation(
          tester,
          boundary,
          'progress-$width-$scale-bottom',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('invalid or zero denominator does not invent a mastery ratio', (
    tester,
  ) async {
    for (final summary in [
      const VocabularySummary(total: 0, masteredCount: 0),
      const VocabularySummary(total: 2, masteredCount: 3),
      const VocabularySummary(total: 2),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _Repository()..summary = summary);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    }
  });
  testWidgets(
    'snapshot uses exact server metrics, retains zero and omits absent values',
    (tester) async {
      final repo = _Repository();
      await _pump(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('127'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(repo.statsCalls, 1);
      expect(repo.summaryCalls, 1);
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
    },
  );

  testWidgets(
    'partial failure preserves summary and retries only failed read',
    (tester) async {
      final repo = _Repository()..fail = true;
      await _pump(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('private backend text'), findsNothing);
      expect(find.text('20'), findsOneWidget);
      repo.fail = false;
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(find.text('127'), findsOneWidget);
      expect(repo.statsCalls, 2);
      expect(repo.summaryCalls, 1);
    },
  );

  testWidgets(
    'pending reads are not duplicated by refresh and late disposal is safe',
    (tester) async {
      final repo = _Repository()
        ..pending = Completer<Result<VocabularyStats>>();
      await _pump(tester, repo);
      expect(find.byType(NexLingoSkeleton), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is LinearProgressIndicator && w.value == .15,
        ),
        findsOneWidget,
      );
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      final first = refresh.onRefresh();
      final second = refresh.onRefresh();
      expect(repo.statsCalls, 1);
      expect(repo.summaryCalls, 2);
      await tester.pumpWidget(const SizedBox());
      repo.pending!.complete(Result.success(repo.stats));
      await tester.pump();
      // Stream cancellation can complete outside the widget test's fake clock.
      await tester.runAsync(() => Future.wait([first, second]));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'empty optional metrics stay unavailable rather than becoming invented zero',
    (tester) async {
      final repo = _Repository()
        ..stats = const VocabularyStats()
        ..summary = const VocabularySummary();
      await _pump(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('No progress available yet.'), findsNWidgets(2));
      expect(find.text('0'), findsNothing);
    },
  );
}
