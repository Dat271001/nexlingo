import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/flashcard_view.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  const codes = [
    'PHRASAL_VERB',
    'NOUN',
    'VERB',
    'MODAL_VERB',
    'ADJECTIVE',
    'ADVERB',
    'PRONOUN',
    'PREPOSITION',
    'CONJUNCTION',
    'DETERMINER',
    'INTERJECTION',
    'NUMERAL',
    'PHRASE',
    'UNSUPPORTED',
  ];
  const labels = {
    'en':
        'Phrasal verb · Noun · Verb · Modal verb · Adjective · Adverb · '
        'Pronoun · Preposition · Conjunction · Determiner · Interjection · '
        'Numeral · Phrase',
    'vi':
        'Cụm động từ · Danh từ · Động từ · Động từ khuyết thiếu · Tính từ · '
        'Trạng từ · Đại từ · Giới từ · Liên từ · Từ hạn định · Thán từ · '
        'Số từ · Cụm từ',
  };
  for (final locale in labels.keys) {
    testWidgets('word types keep backend order and wrap at 320/2x in $locale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(locale, const VocabularyWordTypes(partsOfSpeech: codes), scale: 2),
      );
      expect(find.text(labels[locale]!), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty and unknown types leave no text', (tester) async {
    await tester.pumpWidget(
      _app(
        'en',
        const Column(
          children: [
            VocabularyWordTypes(partsOfSpeech: []),
            VocabularyWordTypes(partsOfSpeech: ['UNKNOWN']),
          ],
        ),
      ),
    );
    expect(find.byType(Text), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('flashcard displays ordered types on both faces', (tester) async {
    await tester.pumpWidget(
      _app(
        'en',
        FlashcardView(
          word: 'run',
          partsOfSpeech: const ['VERB', 'NOUN'],
          definition: 'Move quickly',
          showImage: false,
          revealed: false,
          onReveal: () {},
        ),
      ),
    );
    expect(find.text('Verb · Noun'), findsOneWidget);
    await tester.tap(find.text('Tap to flip'));
    await tester.pumpAndSettle();
    expect(find.text('Verb · Noun'), findsOneWidget);
    expect(find.text('Move quickly'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(String locale, Widget child, {double scale = 1}) => MaterialApp(
  locale: Locale(locale),
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(
        size: const Size(320, 800),
        textScaler: TextScaler.linear(scale),
      ),
      child: SingleChildScrollView(child: SizedBox(width: 320, child: child)),
    ),
  ),
);
