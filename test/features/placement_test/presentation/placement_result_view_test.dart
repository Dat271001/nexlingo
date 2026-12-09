import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_result_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final language in ['vi', 'en']) {
    for (final (width, scale) in [(320.0, 1.6), (390.0, 1.0), (800.0, 2.0)]) {
      testWidgets('Bayesian result semantics $language/$width/$scale', (
        tester,
      ) async {
        final result = mapPlacementQuestion(
          PlacementQuestionResponseDto.fromJson({
            'testCompleted': true,
            'placementResult': {
              'cefrLevel': 'B1',
              'assessmentModel': 'BAYES_1PL_V1',
              'correctAnswers': 10,
              'totalQuestions': 20,
              'pronunciationScore': 83,
              'skills': {
                'VOCABULARY': {
                  'cefr': 'B1',
                  'score': 62,
                  'cefrProbabilities': {'A2': .7, 'B1': .21},
                },
                'GRAMMAR': {
                  'cefr': 'A2',
                  'score': 43,
                  'cefrProbabilities': {'A2': 1.2},
                },
              },
            },
          }),
        ).result!;
        final capture = GlobalKey();
        var continues = 0;
        await _pump(
          tester,
          result: result,
          language: language,
          width: width,
          scale: scale,
          capture: capture,
          onContinue: () => continues++,
        );
        final l = AppLocalizations.of(
          tester.element(find.byType(PlacementResultView)),
        );
        expect(find.text('62/100'), findsOneWidget);
        expect(find.text('83/100'), findsOneWidget);
        expect(find.text('10/20'), findsOneWidget);
        expect(find.text('62%'), findsNothing);
        expect(find.text(l.assessmentEstimatedProficiency), findsOneWidget);
        final probability = find.text(l.assessmentEstimatedProbability(21));
        expect(probability, findsOneWidget);
        expect(find.textContaining('70%'), findsNothing);
        expect(find.textContaining('0%'), findsNothing);
        expect(find.textContaining('BAYES_1PL_V1'), findsNothing);
        expect(find.text(l.assessmentEstimateDisclaimer), findsOneWidget);
        // Evidence must remain inside the vocabulary tile, never overall CEFR.
        expect(
          find.descendant(
            of: find.byKey(const Key('placementSkill-0')),
            matching: probability,
          ),
          findsOneWidget,
        );
        await tester.ensureVisible(probability);
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          capture,
          'bayesian-result-$language-$width-$scale',
        );
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.byKey(const Key('placementContinueToGoalButton')),
        );
        expect(continues, 1);
      });
    }
  }
  testWidgets('backend disclaimer is preserved for legacy results', (
    tester,
  ) async {
    final result = mapPlacementQuestion(
      PlacementQuestionResponseDto.fromJson({
        'testCompleted': true,
        'placementResult': {
          'cefrLevel': 'A2',
          'assessmentDisclaimer': 'Backend wording',
        },
      }),
    ).result!;
    await _pump(tester, result: result, onContinue: () {});
    expect(find.text('Backend wording'), findsOneWidget);
    expect(find.textContaining('0%'), findsNothing);
  });
  for (final language in ['vi', 'en']) {
    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (320.0, 2.0),
      (720.0, 1.6),
    ]) {
      testWidgets('result skills and feedback fit $language/$width/$scale', (
        tester,
      ) async {
        final capture = GlobalKey();
        var continues = 0;
        await _pump(
          tester,
          result: _result,
          language: language,
          width: width,
          scale: scale,
          capture: capture,
          onContinue: () => continues++,
        );
        Rect cell(int index) =>
            tester.getRect(find.byKey(ValueKey('placementSkill-$index')));
        expect(find.byKey(const Key('placementSkill-5')), findsNothing);
        final feedback = tester.widget<Table>(
          find.byKey(const Key('placementFeedbackTable')),
        );
        expect(
          feedback.children.first.children.length,
          width == 320 && scale == 2 ? 1 : 2,
        );
        final strengths = tester.getRect(
          find.byKey(const Key('placementFeedback-strengths')),
        );
        final focus = tester.getRect(
          find.byKey(const Key('placementFeedback-focus')),
        );
        if (feedback.children.first.children.length == 2) {
          expect(strengths.top, focus.top);
          expect(strengths.right, lessThanOrEqualTo(focus.left));
          expect(strengths.width, closeTo(focus.width, .01));
        } else {
          expect(focus.top, greaterThan(strengths.bottom));
        }
        final description = tester.widget<Text>(
          find.byKey(const Key('placementLevelDescription')),
        );
        expect(description.data, _result.cefrDescription);
        expect(
          description.style?.fontSize,
          AppTheme.light().textTheme.bodySmall?.fontSize,
        );
        if (scale == 1) {
          expect(cell(0).top, cell(1).top);
          expect(cell(1).top, cell(2).top);
          expect(cell(3).top, cell(4).top);
          expect(cell(3).top, greaterThan(cell(0).bottom));
          expect(cell(3).left, cell(0).left);
          expect(cell(1).width, closeTo(cell(0).width, .01));
          expect(cell(2).height, cell(0).height);
        }
        for (var index = 0; index < 5; index++) {
          final tile = find.byKey(ValueKey('placementSkill-$index'));
          for (final element
              in find
                  .descendant(of: tile, matching: find.byType(RichText))
                  .evaluate()) {
            final paragraph = element.renderObject! as RenderParagraph;
            expect(paragraph.didExceedMaxLines, isFalse);
            // Trailing spaces can extend outside centered selection bounds.
            // Check every visible word without counting those spaces.
            for (final word in RegExp(
              r'\S+',
            ).allMatches(paragraph.text.toPlainText())) {
              for (final box in paragraph.getBoxesForSelection(
                TextSelection(baseOffset: word.start, extentOffset: word.end),
              )) {
                expect(
                  box.left,
                  greaterThanOrEqualTo(-1),
                  reason: word.group(0),
                );
                expect(
                  box.right,
                  lessThanOrEqualTo(paragraph.size.width + 1),
                  reason: word.group(0),
                );
              }
            }
          }
        }
        await captureNavigation(
          tester,
          capture,
          'result-overview-$language-$width-$scale',
        );
        await tester.ensureVisible(
          find.byKey(const Key('placementSkillOverview')),
        );
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          capture,
          'result-grid-$language-$width-$scale',
        );
        for (final feedback in [..._result.strengths, ..._result.weaknesses]) {
          final text = find.text(feedback);
          expect(text, findsOneWidget);
          await tester.ensureVisible(text);
          await tester.pumpAndSettle();
          expect(text.hitTestable(), findsOneWidget);
        }
        await captureNavigation(
          tester,
          capture,
          'result-feedback-$language-$width-$scale',
        );
        final action = find.byKey(const Key('placementContinueToGoalButton'));
        expect(action.hitTestable(), findsOneWidget);
        await tester.tap(action);
        expect(continues, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'missing result invents no scores or feedback; loading guards continuation',
    (tester) async {
      var calls = 0;
      await _pump(
        tester,
        result: null,
        loading: true,
        onContinue: () => calls++,
      );
      expect(find.byKey(const Key('placementSkillOverview')), findsNothing);
      expect(find.text('1.'), findsNothing);
      final action = find.byKey(const Key('placementContinueToGoalButton'));
      expect(tester.widget<FilledButton>(action).onPressed, isNull);
      await tester.tap(action);
      expect(calls, 0);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required PlacementResult? result,
  required VoidCallback onContinue,
  double width = 390,
  double scale = 1,
  String language = 'vi',
  bool loading = false,
  GlobalKey? capture,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: navigationCaptureTheme(AppTheme.light()),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: RepaintBoundary(key: capture, child: child!),
      ),
      home: Scaffold(
        body: SafeArea(
          child: PlacementResultView(
            result: result,
            onContinue: onContinue,
            loading: loading,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

const _result = PlacementResult(
  cefrLevel: 'A2',
  totalQuestions: 20,
  correctAnswers: 15,
  vocabScore: 8,
  grammarScore: 7,
  readingScore: 6,
  listeningScore: 5,
  pronunciationScore: 4,
  radarChartData: {},
  message: null,
  cefrDescription: 'Mới bắt đầu, vốn từ < 500 từ',
  strengths: [
    'Nhận biết từ vựng trong giao tiếp hằng ngày.',
    'Sử dụng cấu trúc câu quen thuộc chính xác.',
  ],
  weaknesses: [
    'Luyện nghe các đoạn hội thoại và phân biệt những âm dễ nhầm lẫn.',
    'Đọc kỹ ngữ cảnh trước khi lựa chọn câu trả lời.',
  ],
  roadmapGenerated: true,
  suggestedModules: [],
  diagnosticTips: [],
);
