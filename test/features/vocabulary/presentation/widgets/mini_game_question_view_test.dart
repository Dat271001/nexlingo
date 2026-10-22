import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_controls.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/mini_game_question_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

const _cat = VocabularyWord(id: 1, word: 'cat', definitionVi: 'A small pet');
const _sun = VocabularyWord(id: 2, word: 'sun', definitionVi: 'A bright star');
const _tea = VocabularyWord(id: 3, word: 'tea', definitionVi: 'A warm drink');

void main() {
  testWidgets('scramble tiles can be selected, returned, reset and checked', (
    tester,
  ) async {
    var selected = <int>[];
    var checked = 0;
    final question = WordScrambleQuestion(
      target: _cat,
      tiles: const ['t', 'c', 'a'],
      layout: const [null, null, null],
    );
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => _view(
            question,
            selected: selected,
            select: (index) => setState(() => selected = [...selected, index]),
            remove: (index) => setState(() => selected.removeAt(index)),
            reset: () => setState(() => selected = []),
            check: () => checked++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('vocabTile-1')));
    await tester.pump();
    expect(selected, [1]);
    await tester.tap(find.byKey(const Key('vocabAnswerTile-0')));
    await tester.pump();
    expect(selected, isEmpty);
    await tester.tap(find.byKey(const Key('vocabTile-0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('vocabReset')));
    await tester.pump();
    expect(selected, isEmpty);
    for (final index in [1, 2, 0]) {
      await tester.tap(find.byKey(Key('vocabTile-$index')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('vocabCheckAnswer')));
    expect(checked, 1);
  });

  testWidgets(
    'listen icon below answers calls player with no caption and choices lock',
    (tester) async {
      var replayed = 0;
      int? chosen;
      final question = ListenChooseQuestion(
        target: _cat,
        options: const [_cat, _sun, _tea],
        audioUrl: 'https://example.test/cat.mp3',
      );
      await tester.pumpWidget(
        _app(
          _view(
            question,
            replay: () => replayed++,
            choose: (id) => chosen = id,
          ),
        ),
      );
      final l = AppLocalizations.of(
        tester.element(find.byType(MiniGameQuestionView)),
      );
      expect(find.text(l.vocabReplay), findsNothing);
      expect(find.byTooltip(l.vocabReplay), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('vocabReplay'))).top,
        greaterThan(
          tester.getRect(find.byKey(const Key('vocabOption-3'))).bottom,
        ),
      );
      await tester.tap(find.byKey(const Key('vocabReplay')));
      expect(replayed, 1);
      await tester.tap(find.byKey(const Key('vocabOption-2')));
      expect(chosen, 2);
      await tester.pumpWidget(
        _app(_view(question, locked: true, choose: (id) => chosen = id)),
      );
      await tester.tap(find.byKey(const Key('vocabOption-1')));
      expect(chosen, 2);
    },
  );

  testWidgets('matching renders three pairs and matched controls stay locked', (
    tester,
  ) async {
    int? word;
    int? meaning;
    await tester.pumpWidget(
      _app(
        _view(
          MatchingFlashQuestion(
            pairs: const [_cat, _sun, _tea],
            meaningOrder: const [_tea, _cat, _sun],
          ),
          matched: const {1},
          word: (id) => word = id,
          meaning: (id) => meaning = id,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('vocabWord-1')));
    expect(word, isNull);
    await tester.tap(find.byKey(const Key('vocabWord-2')));
    await tester.tap(find.byKey(const Key('vocabMeaning-3')));
    expect(word, 2);
    expect(meaning, 3);
    expect(find.byKey(const Key('vocabMeaning-1')), findsOneWidget);
    expect(find.byKey(const Key('vocabMeaning-2')), findsOneWidget);
  });

  testWidgets('context choices fit 320px large text without layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        _view(
          FillContextQuestion(
            target: _cat,
            sentence:
                'The _____ slept peacefully on the comfortable windowsill.',
            originalSentence:
                'The cat slept peacefully on the comfortable windowsill.',
            options: const [_cat, _sun, _tea],
          ),
        ),
        large: true,
      ),
    );
    expect(find.textContaining('windowsill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choice feedback keeps geometry stable and exposes correctness', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const key = Key('longChoice');
    const text = 'An unusually long answer that must remain fully readable';
    await tester.pumpWidget(
      _app(
        MiniGameChoice(controlKey: key, text: text, onTap: () {}),
        large: true,
      ),
    );
    final size = tester.getSize(find.byKey(key));
    await tester.pumpWidget(
      _app(
        const MiniGameChoice(
          controlKey: key,
          text: text,
          onTap: null,
          wrong: true,
          selected: true,
        ),
        large: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(key)), size);
    expect(find.byIcon(Icons.close), findsOneWidget);
    final labels = AppLocalizations.of(
      tester.element(find.byType(MiniGameChoice)),
    );
    expect(
      find.bySemanticsLabel('$text, ${labels.vocabIncorrect}'),
      findsOneWidget,
    );
    await tester.pumpWidget(
      _app(
        const MiniGameChoice(
          controlKey: key,
          text: text,
          onTap: null,
          correct: true,
        ),
        large: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(key)), size);
    expect(
      find.bySemanticsLabel('$text, ${labels.vocabCorrect}'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets(
    'long scramble wraps repeated letters with complete answer semantics',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const word = VocabularyWord(
        id: 1,
        word: 'extraordinary',
        definitionVi: 'Unusually remarkable and memorable',
      );
      final tiles = word.word.split('');
      await tester.pumpWidget(
        _app(
          _view(
            WordScrambleQuestion(
              target: word,
              tiles: tiles,
              layout: List.filled(tiles.length, null),
            ),
            selected: [0, 1, 2],
          ),
          large: true,
        ),
      );
      expect(find.byKey(const Key('vocabAnswerTile-2')), findsOneWidget);
      final last = find.byKey(Key('vocabTile-${tiles.length - 1}'));
      await tester.ensureVisible(last);
      expect(last.hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('vocabCheckAnswer')));
      expect(
        find.byKey(const Key('vocabCheckAnswer')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('fill selection inserts the chosen word into every blank', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        MiniGameQuestionView(
          question: FillContextQuestion(
            target: _cat,
            sentence: 'A ____ and another ____.',
            originalSentence: 'A cat and another cat.',
            options: const [_cat, _sun],
          ),
          selectedOptionId: 2,
          isCorrect: false,
          locked: true,
          onChoose: (_) {},
          onSelectTile: (_) {},
          onRemoveTile: (_) {},
          onReset: () {},
          onCheck: () {},
          onSelectWord: (_) {},
          onSelectMeaning: (_) {},
        ),
      ),
    );
    final sentence = tester.widget<Text>(
      find.byKey(const Key('miniGameSentence')),
    );
    expect(sentence.textSpan!.toPlainText(), 'A sun and another sun.');
    final correct = tester.widget<MiniGameChoice>(
      find.byWidgetPredicate(
        (w) =>
            w is MiniGameChoice && w.controlKey == const Key('vocabOption-1'),
      ),
    );
    expect(correct.correct, isTrue);
    expect(correct.onTap, isNull);
  });
}

MiniGameQuestionView _view(
  MiniGameQuestion question, {
  List<int> selected = const [],
  Set<int> matched = const {},
  bool locked = false,
  ValueChanged<int>? select,
  ValueChanged<int>? remove,
  ValueChanged<int>? choose,
  ValueChanged<int>? word,
  ValueChanged<int>? meaning,
  VoidCallback? reset,
  VoidCallback? check,
  VoidCallback? replay,
}) => MiniGameQuestionView(
  question: question,
  selectedTileIndices: selected,
  matchedWordIds: matched,
  locked: locked,
  onSelectTile: select ?? (_) {},
  onRemoveTile: remove ?? (_) {},
  onChoose: choose ?? (_) {},
  onSelectWord: word ?? (_) {},
  onSelectMeaning: meaning ?? (_) {},
  onReset: reset ?? () {},
  onCheck: check ?? () {},
  onReplay: replay,
);

Widget _app(Widget child, {bool large = false}) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(large ? 1.6 : 1)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
      ),
    ),
  ),
);
