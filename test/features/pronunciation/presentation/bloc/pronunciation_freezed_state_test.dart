import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';

void main() {
  group('pronunciation Freezed events and states', () {
    test('practice events use value equality', () {
      expect(const LoadExercise('ex001'), const LoadExercise('ex001'));
      expect(const StartRecording(), const StartRecording());
    });

    test('practice state has defaults, value equality, and copyWith', () {
      const initial = PronunciationPracticeState();

      expect(initial.status, PronunciationPracticeStatus.initial);
      expect(initial.uploadCanBeCancelled, isFalse);
      expect(initial.operationVersion, 0);
      expect(initial, const PronunciationPracticeState());
      expect(
        initial.copyWith(status: PronunciationPracticeStatus.ready),
        const PronunciationPracticeState(
          status: PronunciationPracticeStatus.ready,
        ),
      );
    });

    test('history event and state unions use value equality', () {
      expect(
        const PronunciationHistoryRequested(),
        const PronunciationHistoryRequested(),
      );
      expect(
        const PronunciationHistoryLoading(),
        const PronunciationHistoryLoading(),
      );
    });

    test('detail event and state unions use value equality', () {
      expect(
        const PronunciationDetailRequested('attempt-1'),
        const PronunciationDetailRequested('attempt-1'),
      );
      expect(
        const PronunciationDetailNotFound(),
        const PronunciationDetailNotFound(),
      );
    });
  });
}
