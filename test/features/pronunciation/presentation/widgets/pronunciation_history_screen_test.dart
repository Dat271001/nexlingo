import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_history_screen.dart';

import 'pronunciation_bloc_test_fixtures.dart';
import 'pronunciation_widget_test_app.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationHistoryBloc>()) {
      await getIt.unregister<PronunciationHistoryBloc>();
    }
  });

  testWidgets(
    'renders populated assessment history and opens its detail route',
    (tester) async {
      final repository = StubAttemptRepository(
        pageResult: Result.success(
          PronunciationAttemptPage(
            items: <PronunciationAttemptSummary>[
              PronunciationAttemptSummary(
                attemptId: 'attempt-1',
                targetText: 'Hello world',
                status: PronunciationAttemptStatus.completed,
                score: 92,
                detailedFeedbackAvailable: true,
                createdAt: DateTime.utc(2026, 7, 15),
              ),
            ],
            page: 1,
            pageSize: 20,
            totalItems: 1,
            totalPages: 1,
          ),
        ),
      );
      getIt.registerFactory<PronunciationHistoryBloc>(
        () => PronunciationHistoryBloc(repository: repository),
      );
      final router = GoRouter(
        initialLocation: '/history',
        routes: <RouteBase>[
          GoRoute(
            path: '/history',
            builder: (context, state) => const PronunciationHistoryScreen(),
          ),
          GoRoute(
            path: '/practice/pronunciation/attempts/:attemptId',
            builder: (_, state) => Scaffold(
              body: Text('Detail route: ${state.pathParameters['attemptId']}'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
      await tester.pumpAndSettle();

      expect(find.text('Assessment history'), findsOneWidget);
      expect(find.text('Hello world'), findsOneWidget);
      expect(find.textContaining('Pronunciation Score: 92'), findsOneWidget);
      expect(
        find.textContaining('Detailed feedback available'),
        findsOneWidget,
      );

      await tester.tap(find.text('Hello world'));
      await tester.pumpAndSettle();

      expect(find.text('Detail route: attempt-1'), findsOneWidget);
    },
  );
}
