import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/result.dart';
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

  testWidgets('renders the localized assessment history title', (tester) async {
    const repository = StubAttemptRepository(
      pageResult: Result.success(
        PronunciationAttemptPage(
          items: <PronunciationAttemptSummary>[],
          page: 1,
          pageSize: 20,
          totalItems: 0,
          totalPages: 0,
        ),
      ),
    );
    getIt.registerFactory<PronunciationHistoryBloc>(
      () => PronunciationHistoryBloc(repository: repository),
    );

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(child: PronunciationHistoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Assessment history'), findsOneWidget);
  });
}
