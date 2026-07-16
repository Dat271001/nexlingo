import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_colored_text.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  testWidgets('renders exact display segments with punctuation and legend', (
    tester,
  ) async {
    PronunciationWordFeedback? selectedWord;

    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: PronunciationColoredText(
          targetText: 'Hello, world!',
          detailedFeedback: detailedFeedback,
          onWordSelected: (word) => selectedWord = word,
        ),
      ),
    );

    expect(find.text('Hello', findRichText: true), findsOneWidget);
    expect(find.text(', ', findRichText: true), findsOneWidget);
    expect(find.text('world', findRichText: true), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Nearly correct'), findsOneWidget);
    expect(find.text('Wrong'), findsOneWidget);
    expect(find.text('Not assessed'), findsOneWidget);

    await tester.tap(find.text('world', findRichText: true));
    await tester.pump();

    expect(selectedWord?.text, 'world');
  });

  testWidgets(
    'falls back to neutral target text when details are unavailable',
    (tester) async {
      await tester.pumpWidget(
        const PronunciationWidgetTestApp(
          child: PronunciationColoredText(
            targetText: 'Hello, world!',
            detailedFeedback: null,
          ),
        ),
      );

      expect(find.text('Hello, world!', findRichText: true), findsOneWidget);
    },
  );

  testWidgets(
    'falls back without duplicating target suffix when offsets are invalid',
    (tester) async {
      await tester.pumpWidget(
        const PronunciationWidgetTestApp(
          child: PronunciationColoredText(
            targetText: 'Hello, world!',
            detailedFeedback: detailedFeedbackWithInvalidOffsets,
          ),
        ),
      );

      expect(find.text('Hello', findRichText: true), findsOneWidget);
      expect(find.text('world', findRichText: true), findsOneWidget);
      expect(find.text(', world!', findRichText: true), findsNothing);
    },
  );

  testWidgets('uses explicit status contract colors', (tester) async {
    late BuildContext statusContext;

    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Builder(
          builder: (context) {
            statusContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      detailedPronunciationStatusColor(
        statusContext,
        DetailedPronunciationStatus.correct,
      ),
      const Color(0xFF2E7D32),
    );
    expect(
      detailedPronunciationStatusColor(
        statusContext,
        DetailedPronunciationStatus.nearlyCorrect,
      ),
      const Color(0xFFFFA000),
    );
    expect(
      detailedPronunciationStatusColor(
        statusContext,
        DetailedPronunciationStatus.wrong,
      ),
      const Color(0xFFC62828),
    );
    expect(
      detailedPronunciationStatusColor(
        statusContext,
        DetailedPronunciationStatus.unassessed,
      ),
      const Color(0xFF6B7280),
    );
  });
}

const detailedFeedback = PronunciationDetailedFeedback(
  available: true,
  version: 'detailed-feedback-v1',
  statusThresholdVersion: 'detailed-thresholds-v1',
  words: <PronunciationWordFeedback>[
    PronunciationWordFeedback(
      index: 0,
      text: 'Hello',
      startMs: 0,
      endMs: 300,
      status: DetailedPronunciationStatus.correct,
      displaySegments: <PronunciationDisplaySegment>[
        PronunciationDisplaySegment(
          text: 'Hello',
          startChar: 0,
          endChar: 5,
          status: DetailedPronunciationStatus.correct,
          phonemeIndexes: <int>[0],
        ),
      ],
    ),
    PronunciationWordFeedback(
      index: 1,
      text: 'world',
      startMs: 320,
      endMs: 700,
      status: DetailedPronunciationStatus.wrong,
      displaySegments: <PronunciationDisplaySegment>[
        PronunciationDisplaySegment(
          text: 'world',
          startChar: 7,
          endChar: 12,
          status: DetailedPronunciationStatus.wrong,
          phonemeIndexes: <int>[1],
        ),
      ],
    ),
  ],
);

const detailedFeedbackWithInvalidOffsets = PronunciationDetailedFeedback(
  available: true,
  words: <PronunciationWordFeedback>[
    PronunciationWordFeedback(
      index: 0,
      text: 'Hello',
      startMs: 0,
      endMs: 300,
      status: DetailedPronunciationStatus.correct,
      displaySegments: <PronunciationDisplaySegment>[
        PronunciationDisplaySegment(
          text: 'Hello',
          startChar: 0,
          endChar: 5,
          status: DetailedPronunciationStatus.correct,
        ),
      ],
    ),
    PronunciationWordFeedback(
      index: 1,
      text: 'world',
      startMs: 320,
      endMs: 700,
      status: DetailedPronunciationStatus.wrong,
      displaySegments: <PronunciationDisplaySegment>[
        PronunciationDisplaySegment(
          text: 'world',
          status: DetailedPronunciationStatus.wrong,
        ),
      ],
    ),
  ],
);
