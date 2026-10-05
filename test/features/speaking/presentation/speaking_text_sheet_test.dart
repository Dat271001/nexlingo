import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_text_sheet.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../speaking_fakes.dart';

void main() {
  late SpeakingFakeRepository repository;
  late SpeakingSessionCubit cubit;
  setUp(() async {
    repository = SpeakingFakeRepository();
    repository.activeCandidates = [repository.snapshot];
    final journal = SpeakingFakeJournal()
      ..entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'original-key',
        sessionId: 42,
        greetingTurnId: 10,
      );
    cubit = SpeakingSessionCubit(repository: repository, journal: journal);
    await cubit.initialize();
    await cubit.resumeSpeakingSession(42);
  });
  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
    await repository.dispose();
  });

  testWidgets(
    'Send loads inside button, preserves bounds and rejects repeat taps',
    (tester) async {
      repository.uploadPending = Completer();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: const SpeakingTextSheet(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'A room please.');
      final button = find.byType(FilledButton);
      final bounds = tester.getRect(button);
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump();
      expect(repository.texts, hasLength(1));
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(
        find.descendant(
          of: button,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.getRect(button), bounds);
      repository.uploadPending!.complete(
        const Result.success(
          SpeakingInputAccepted(
            turnId: 102,
            status: SpeakingTurnStatus.pending,
            transcript: 'A room please.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SpeakingTextSheet), findsNothing);
      expect(find.text('open'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await cubit.close();
    },
  );
}
