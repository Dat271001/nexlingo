import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_mapper.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise_repository.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_catalog_cubit.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_catalog_page.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_page.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_question.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_question_picker.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_result_page.dart';
import 'package:nexlingo/features/skill_practice/presentation/grammar_catalog_filters.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/notification_test_support.dart';
import 'fixtures.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  setUpNotificationTests();
  for (final initialSkill in [...ExerciseSkill.values, null]) {
    testWidgets('attempt loading uses skill hint $initialSkill, not catalog', (
      tester,
    ) async {
      final pending = Completer<Result<ExerciseAttempt>>();
      final repo = ExerciseFake()..startCompleter = pending;
      final boundary = await pump(
        tester,
        ExercisePageView(
          repository: repo,
          store: MemoryDraftStore(),
          exerciseId: 12,
          initialSkill: initialSkill,
          createAudio: FakeExerciseAudio.new,
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      final context = tester.element(find.byType(ExercisePageView));
      final l = AppLocalizations.of(context);
      expect(find.text(l.rlgCatalog), findsNothing);
      expect(
        find.text(
          initialSkill == null
              ? l.practiceTitle
              : exerciseSkillLabel(context, initialSkill),
        ),
        findsOneWidget,
      );
      expect(repo.starts, 1);
      expect(repo.catalogReads, 0);
      await captureNavigation(
        tester,
        boundary,
        'exercise-entry-${initialSkill?.name ?? 'unknown'}',
      );
      // Server skill takes precedence even when the entry hint differs.
      pending.complete(Result.success(repo.attempt));
      await tester.pumpAndSettle();
      expect(find.text(l.rlgReading), findsOneWidget);
      expect(find.text('A weekend in Da Lat'), findsOneWidget);
      expect(find.text(l.rlgCatalog), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
  test('attempt skill hint preserves assignment identity and legacy URLs', () {
    expect(ExerciseLocations.attempt(12), '${ExerciseLocations.root}/start/12');
    final uri = Uri.parse(
      ExerciseLocations.attempt(
        12,
        skill: ExerciseSkill.reading,
        assignment: const ExerciseAssignment(3, 6),
      ),
    );
    expect(uri.queryParameters, {
      'skill': 'reading',
      'courseId': '3',
      'assignmentId': '6',
    });
  });
  for (final width in [320.0, 390.0]) {
    testWidgets('grammar menu is anchored bounded and scrollable at $width', (
      tester,
    ) async {
      int? selected;
      final key = await pump(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
            child: GrammarCatalogFilters(
              state: ExerciseCatalogState(
                grammarPointId: 1,
                points: List.generate(
                  24,
                  (index) => GrammarPoint(
                    index + 1,
                    'Chủ điểm ${index + 1}',
                    'Topic ${index + 1}',
                  ),
                ),
              ),
              onLevel: (_) {},
              onTopic: (value) => selected = value,
            ),
          ),
        ),
        size: Size(width, 640),
      );
      final anchor = find.byKey(const Key('grammarTopicFilter'));
      final anchorRect = tester.getRect(anchor);
      await tester.tap(anchor);
      await tester.pumpAndSettle();
      final option = find.byKey(const ValueKey('Chủ điểm-option-1'));
      final colors = Theme.of(tester.element(option)).colorScheme;
      final decoration =
          tester.widget<Container>(option).decoration! as BoxDecoration;
      expect(decoration.color, colors.primaryContainer);
      final surface = find
          .ancestor(of: option, matching: find.byType(Material))
          .first;
      final rect = tester.getRect(surface);
      expect(rect.top, greaterThanOrEqualTo(anchorRect.bottom));
      expect(rect.width, closeTo(anchorRect.width, 1));
      expect(rect.height, lessThanOrEqualTo(280));
      expect(tester.widget<Material>(surface).color, colors.surface);
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await tester.pump();
        await captureNavigation(tester, key, 'grammar-bounded-menu-$width');
      } finally {
        debugDisableShadows = shadows;
      }
      await tester.ensureVisible(
        find.byKey(const ValueKey('Chủ điểm-option-24')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('Chủ điểm-option-24')));
      await tester.pumpAndSettle();
      expect(selected, 24);
      expect(tester.takeException(), isNull);
    });
  }
  for (final width in [320.0, 390.0]) {
    testWidgets('question picker uses dense accessible rows at $width', (
      tester,
    ) async {
      final key = await pump(
        tester,
        Scaffold(
          body: ExerciseQuestionPicker(
            positions: List.generate(18, (index) => index + 1),
            unanswered: const {1, 2, 3},
            selected: 0,
          ),
        ),
        size: Size(width, 640),
      );
      final first = tester.getRect(
        find.byKey(const ValueKey('question-nav-0')),
      );
      final count = width == 320 ? 5 : 6;
      final last = tester.getRect(
        find.byKey(ValueKey('question-nav-${count - 1}')),
      );
      final next = tester.getRect(find.byKey(ValueKey('question-nav-$count')));
      expect(last.top, first.top);
      expect(next.top, greaterThan(first.bottom));
      expect(first.width, greaterThanOrEqualTo(48));
      expect(first.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, key, 'rlg-dense-picker-$width');
    });
  }
  for (final scale in [1.0, 2.0]) {
    testWidgets('grammar filters select reset and dismiss at scale $scale', (
      tester,
    ) async {
      final repo = ExerciseFake();
      final key = await pump(
        tester,
        ExerciseCatalogPage(repository: repo, skill: ExerciseSkill.grammar),
        size: const Size(320, 640),
        scale: scale,
      );
      final level = find.byKey(const Key('grammarLevelFilter'));
      final topic = find.byKey(const Key('grammarTopicFilter'));
      if (scale == 1) {
        expect(tester.getRect(level).top, tester.getRect(topic).top);
      } else {
        expect(
          tester.getRect(topic).top,
          greaterThan(tester.getRect(level).bottom),
        );
      }
      await tester.tap(level);
      await tester.pumpAndSettle();
      await tester.tap(find.text('B1'));
      await tester.pumpAndSettle();
      expect(repo.catalogFilters.last, (cefr: 'B1', grammarPointId: null));
      await tester.tap(topic);
      await tester.pumpAndSettle();
      await captureNavigation(tester, key, 'rlg-topic-menu-$scale');
      await tester.tap(find.text('Hiện tại đơn'));
      await tester.pumpAndSettle();
      expect(repo.catalogFilters.last, (cefr: 'B1', grammarPointId: 1));
      await captureNavigation(tester, key, 'rlg-selected-filters-$scale');
      await tester.tap(topic);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mọi chủ điểm'));
      await tester.pumpAndSettle();
      expect(repo.catalogFilters.last, (cefr: 'B1', grammarPointId: null));
      await tester.tap(level);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mọi cấp độ'));
      await tester.pumpAndSettle();
      expect(repo.catalogFilters.last, (cefr: null, grammarPointId: null));
      final reads = repo.catalogReads;
      await tester.tap(topic);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(repo.catalogReads, reads);
      expect(find.byType(ExerciseCatalogPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  for (final skill in ['READING', 'LISTENING', 'GRAMMAR']) {
    testWidgets(
      '$skill picker changes questions in place and retains answers',
      (tester) async {
        final repo = ExerciseFake()
          ..attempt = SkillExerciseMapper.attempt(exerciseJson(skill: skill));
        final store = MemoryDraftStore()
          ..draft = ExerciseDraft(
            attempt: repo.attempt,
            answers: {101: ExerciseAnswer(text: 'B')},
          );
        final boundary = await pump(
          tester,
          ExercisePageView(
            repository: repo,
            store: store,
            exerciseId: 12,
            createAudio: FakeExerciseAudio.new,
          ),
        );
        final l = AppLocalizations.of(
          tester.element(find.byType(ExercisePageView)),
        );
        expect(find.text(l.rlgAnswered(1, 6)), findsNothing);
        expect(find.textContaining(l.rlgUnanswered), findsNothing);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byKey(const Key('exerciseProgress')),
              )
              .value,
          closeTo(1 / 6, .001),
        );
        final headingRow = find
            .ancestor(
              of: find.text(repo.attempt.title),
              matching: find.byType(Row),
            )
            .first;
        expect(
          find.descendant(of: headingRow, matching: find.text('A2')),
          findsOneWidget,
        );
        final picker = find.byKey(const Key('exerciseQuestionPicker'));
        await tester.ensureVisible(picker);
        await tester.pumpAndSettle();
        await tester.tap(picker);
        await tester.tap(picker, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byType(ExerciseQuestionPicker), findsOneWidget);
        final answered = tester.widget<OutlinedButton>(
          find.byKey(const ValueKey('question-nav-0')),
        );
        expect(
          answered.style!.backgroundColor!.resolve({}),
          Theme.of(tester.element(picker)).colorScheme.primary,
        );
        await captureNavigation(tester, boundary, 'rlg-picker-$skill');
        await tester.tap(find.byKey(const ValueKey('question-nav-2')));
        await tester.pumpAndSettle();
        expect(find.byType(ExerciseQuestionPicker), findsNothing);
        expect(
          tester
              .widget<ExerciseQuestion>(find.byType(ExerciseQuestion))
              .item
              .id,
          103,
        );
        final input = find.byKey(const ValueKey('text-103'));
        await tester.ensureVisible(input);
        await tester.pumpAndSettle();
        await tester.enterText(input, 'goes');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isFalse);
        expect(store.draft!.answers[103]!.text, 'goes');
        await tester.ensureVisible(picker);
        await tester.pumpAndSettle();
        await tester.tap(picker);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ExerciseQuestionPicker), findsNothing);
        expect(find.byType(ExercisePageView), findsOneWidget);
        await tester.tap(picker);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('question-nav-0')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ExerciseQuestion>(find.byType(ExerciseQuestion))
              .answer!
              .text,
          'B',
        );
        expect(repo.starts, 1);
        expect(repo.submissions, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('question sheet fits narrow screens and large text', (
    tester,
  ) async {
    final key = await pump(
      tester,
      ExercisePageView(
        repository: ExerciseFake(),
        store: MemoryDraftStore(),
        exerciseId: 12,
        createAudio: FakeExerciseAudio.new,
      ),
      size: const Size(320, 640),
      scale: 2,
    );
    final picker = find.byKey(const Key('exerciseQuestionPicker'));
    await tester.scrollUntilVisible(
      picker,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('question-nav-5')),
      100,
      scrollable: find.descendant(
        of: find.byType(ExerciseQuestionPicker),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await captureNavigation(tester, key, 'rlg-picker-large-text');
    await tester.tap(find.byKey(const ValueKey('question-nav-5')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ExerciseQuestion>(find.byType(ExerciseQuestion)).item.id,
      106,
    );
    expect(tester.takeException(), isNull);
  });
  for (final index in [2, 3]) {
    testWidgets(
      'text item $index dismisses keyboard on Done and outside touch',
      (tester) async {
        final item = SkillExerciseMapper.attempt(exerciseJson()).items[index];
        ExerciseAnswer? answer;
        await pump(
          tester,
          Scaffold(
            appBar: AppBar(title: const Text('Exercise')),
            body: SingleChildScrollView(
              child: ExerciseQuestion(
                item: item,
                skill: ExerciseSkill.grammar,
                answer: null,
                enabled: true,
                onChanged: (value) => answer = value,
              ),
            ),
          ),
        );
        final field = find.byKey(ValueKey('text-${item.id}'));
        await tester.enterText(field, 'goes');
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).last)
              .textInputAction,
          TextInputAction.done,
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isFalse);
        expect(answer!.text, 'goes');
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Exercise'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).last)
              .focusNode
              .hasFocus,
          isFalse,
        );
        expect(answer!.text, 'goes');
      },
    );
  }
  for (final size in [
    const Size(390, 844),
    const Size(320, 640),
    const Size(800, 600),
  ]) {
    testWidgets('attempt is readable and hides feedback at $size', (
      tester,
    ) async {
      final repo = ExerciseFake();
      final key = await pump(
        tester,
        ExercisePageView(
          repository: repo,
          store: MemoryDraftStore(),
          exerciseId: 12,
          createAudio: FakeExerciseAudio.new,
        ),
        size: size,
      );
      expect(find.text('A weekend in Da Lat'), findsOneWidget);
      expect(find.text('Server explanation only'), findsNothing);
      expect(find.text('Server transcript'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('exerciseSubmit')))
            .onPressed,
        isNull,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('answer-101-B')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('answer-101-B')));
      await tester.pumpAndSettle();
      expect(repo.submissions, isEmpty);
      expect(
        tester
            .widget<ExerciseQuestion>(find.byType(ExerciseQuestion))
            .answer!
            .text,
        'B',
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, key, 'rlg-reading-${size.width.toInt()}');
    });
  }
  testWidgets(
    'one confirmation submits a restored complete draft and reveals result',
    (tester) async {
      final repo = ExerciseFake(), store = MemoryDraftStore();
      store.draft = ExerciseDraft(
        attempt: repo.attempt,
        answers: completeAnswers(),
      );
      await pump(
        tester,
        ExercisePageView(
          repository: repo,
          store: store,
          exerciseId: 12,
          createAudio: FakeExerciseAudio.new,
        ),
      );
      expect(find.text('Server transcript'), findsNothing);
      await tester.tap(find.byKey(const Key('exerciseSubmit')));
      await tester.pumpAndSettle();
      expect(repo.submissions, isEmpty);
      await tester.tap(find.byKey(const Key('confirmExerciseSubmit')));
      await tester.pumpAndSettle();
      expect(repo.submissions, hasLength(1));
      expect(find.text('83/100'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('six question layouts support narrow width and large text', (
    tester,
  ) async {
    final a = SkillExerciseMapper.attempt(exerciseJson());
    for (final item in a.items) {
      await pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ExerciseQuestion(
              item: item,
              skill: a.skill,
              answer: null,
              enabled: true,
              onChanged: (_) {},
            ),
          ),
        ),
        size: const Size(320, 640),
        scale: 2,
      );
      expect(tester.takeException(), isNull, reason: item.type.name);
    }
  });
  testWidgets('listening renders controls but no transcript', (tester) async {
    final repo = ExerciseFake()
      ..attempt = SkillExerciseMapper.attempt(exerciseJson(skill: 'LISTENING'));
    final key = await pump(
      tester,
      ExercisePageView(
        repository: repo,
        store: MemoryDraftStore(),
        exerciseId: 12,
        createAudio: FakeExerciseAudio.new,
      ),
    );
    expect(find.byTooltip('Phát'), findsOneWidget);
    expect(find.text('Server transcript'), findsNothing);
    await captureNavigation(tester, key, 'rlg-listening');
  });
  testWidgets('catalog uses existing filters and lazy pagination', (
    tester,
  ) async {
    final repo = ExerciseFake();
    final key = await pump(
      tester,
      ExerciseCatalogPage(repository: repo, skill: ExerciseSkill.grammar),
    );
    expect(find.text('Cấp độ'), findsOneWidget);
    expect(find.text('Chủ điểm'), findsOneWidget);
    expect(find.text('Hiện tại đơn'), findsNothing);
    await captureNavigation(tester, key, 'rlg-catalog');
    await tester.tap(find.text('Xem thêm'));
    await tester.pumpAndSettle();
    expect(repo.catalogReads, 2);
    expect(find.text('A weekend in Da Lat'), findsNWidgets(2));
  });
  testWidgets('official result renders server metrics and explanations', (
    tester,
  ) async {
    final key = await pump(
      tester,
      ExerciseResultPage(repository: ExerciseFake(), attemptId: 501),
    );
    expect(find.text('83/100'), findsOneWidget);
    final source = find.byType(ExpansionTile);
    final sourceTheme = Theme.of(tester.element(source));
    expect(sourceTheme.splashFactory, NoSplash.splashFactory);
    expect(sourceTheme.highlightColor, Colors.transparent);
    await tester.tap(find.text('Bài đọc'));
    await tester.pumpAndSettle();
    expect(tester.widget<ExpansionTile>(source).children, isNotEmpty);
    await tester.tap(find.text('Bài đọc'));
    await tester.pumpAndSettle();
    await captureNavigation(tester, key, 'rlg-result');
    expect(tester.takeException(), isNull);
  });
  for (final (size, scale, dark, skill) in [
    (const Size(390, 844), 1.0, false, ExerciseSkill.reading),
    (const Size(320, 740), 1.6, false, ExerciseSkill.listening),
    (const Size(430, 900), 1.0, true, ExerciseSkill.grammar),
  ]) {
    testWidgets(
      'structured result preserves answers and fits $size/$scale/$dark',
      (tester) async {
        final json = resultJson()..['skill'] = skill.apiValue;
        final items = json['items'] as List<Map<String, dynamic>>;
        items.first
          ..['correct'] = true
          ..['answer'] = 'A'
          ..['expectedAnswer'] = 'A';
        final repo = ExerciseFake()
          ..completed = SkillExerciseMapper.result(json);
        final key = await pump(
          tester,
          ExerciseResultPage(repository: repo, attemptId: 501),
          size: size,
          scale: scale,
          dark: dark,
        );
        expect(find.text('83/100'), findsOneWidget);
        expect(find.text('5/6 câu đúng'), findsOneWidget);
        expect(find.text('Đã nộp bài tập'), findsNothing);
        expect(find.text('Chi tiết câu trả lời'), findsOneWidget);
        expect(
          find.byKey(const Key('exerciseQuestionResult-102')),
          findsNothing,
        );
        expect(find.byKey(const Key('result-question-106')), findsOneWidget);
        await captureNavigation(
          tester,
          key,
          'result-summary-${skill.name}-$scale',
        );
        final first = find.byKey(const Key('exerciseQuestionResult-101'));
        await tester.ensureVisible(first);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: first, matching: find.text('Chính xác')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: first, matching: find.text('Đáp án')),
          findsNothing,
        );
        expect(
          find.descendant(of: first, matching: find.text('Da Lat')),
          findsOneWidget,
        );
        await captureNavigation(
          tester,
          key,
          'result-correct-${skill.name}-$scale',
        );
        final second = find.byKey(const Key('exerciseQuestionResult-102'));
        final selectSecond = find.byKey(const Key('result-question-102'));
        await tester.ensureVisible(selectSecond);
        await tester.pumpAndSettle();
        await tester.tap(selectSecond);
        await tester.pumpAndSettle();
        expect(first, findsNothing);
        await tester.ensureVisible(second);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: second, matching: find.text('Cần xem lại')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: second, matching: find.text('Đáp án')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: second,
            matching: find.text('Server explanation only'),
          ),
          findsOneWidget,
        );
        final footer = tester.getRect(find.text('Hoàn tất'));
        await captureNavigation(
          tester,
          key,
          'result-review-${skill.name}-$scale',
        );
        await tester.drag(find.byType(ListView), const Offset(0, -200));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.text('Hoàn tất')), footer);
        final selectFirst = find.byKey(const Key('result-question-101'));
        await tester.ensureVisible(selectFirst);
        await tester.pumpAndSettle();
        await tester.tap(selectFirst);
        await tester.pumpAndSettle();
        expect(first, findsOneWidget);
        expect(second, findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final failed in [false, true]) {
    testWidgets(
      'result removes linked success but retains assignment recovery: $failed',
      (tester) async {
        final repo = ExerciseFake();
        repo.firstResult = repo.completed;
        if (failed) repo.linkFailure = networkFailure;
        await pump(
          tester,
          ExercisePageView(
            repository: repo,
            store: MemoryDraftStore(),
            exerciseId: 12,
            assignment: const ExerciseAssignment(1, 3),
            createAudio: FakeExerciseAudio.new,
          ),
        );
        expect(find.text('83/100'), findsOneWidget);
        expect(find.text('Đã nộp bài tập'), findsNothing);
        expect(
          find.text('Nộp bài tập'),
          failed ? findsOneWidget : findsNothing,
        );
        expect(find.text('Hoàn tất'), findsOneWidget);
        expect(repo.links, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'assignment first-attempt notice fits small screens with large text',
    (tester) async {
      final key = await pump(
        tester,
        ExercisePageView(
          repository: ExerciseFake(),
          store: MemoryDraftStore(),
          exerciseId: 12,
          assignment: const ExerciseAssignment(1, 3),
          createAudio: FakeExerciseAudio.new,
        ),
        size: const Size(320, 640),
        scale: 1.4,
      );
      expect(
        find.text('Lần nộp đầu tiên sẽ được tính cho bài tập này.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, key, 'backend-assignment-first-attempt');
    },
  );
}

Future<GlobalKey> pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  double scale = 1,
  bool settle = true,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        builder: (context, child) => buildTestNotificationHost(
          context,
          child,
          textScaler: TextScaler.linear(scale),
        ),
        home: page,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  }
  return key;
}
