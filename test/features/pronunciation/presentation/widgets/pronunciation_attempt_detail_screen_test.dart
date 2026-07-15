import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart';

import 'pronunciation_bloc_test_fixtures.dart';
import 'pronunciation_widget_test_app.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationDetailBloc>()) {
      await getIt.unregister<PronunciationDetailBloc>();
    }
  });

  testWidgets('renders the localized attempt detail title', (tester) async {
    final repository = StubAttemptRepository(
      detailResult: Result.success(
        PronunciationAttemptDetail(
          attemptId: 'attempt-1',
          targetText: 'Hello world',
          status: PronunciationAttemptStatus.completed,
          createdAt: DateTime.utc(2026, 7, 15),
        ),
      ),
    );
    getIt.registerFactory<PronunciationDetailBloc>(
      () => PronunciationDetailBloc(repository: repository),
    );

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationAttemptDetailScreen(attemptId: 'attempt-1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Attempt detail'), findsOneWidget);
  });
}
