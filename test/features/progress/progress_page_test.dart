import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/progress/presentation/progress_page.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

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

Future<void> _pump(WidgetTester tester, _Repository repo) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ProgressPage(repository: repo),
    ),
  );
  await tester.pump();
}

void main() {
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
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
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
