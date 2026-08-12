import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationExerciseRepository>()) {
      await getIt.unregister<PronunciationExerciseRepository>();
    }
  });

  testWidgets('renders a premium loaded exercise list with filters', (
    tester,
  ) async {
    await _pumpScreen(tester, _FakeExerciseRepository.success(_exercises));

    expect(find.text('Pronunciation'), findsOneWidget);
    expect(find.text('Choose a sentence to practice'), findsOneWidget);
    expect(find.text('Practice your pronunciation'), findsOneWidget);
    expect(
      find.text(
        'Choose a sentence, record your voice and receive detailed feedback.',
      ),
      findsOneWidget,
    );
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Beginner'), findsWidgets);
    expect(find.text('Intermediate'), findsWidgets);
    expect(find.text('Advanced'), findsWidgets);
    expect(find.text('Hello, how are you today?'), findsOneWidget);
    expect(find.text('Xin chào, hôm nay bạn thế nào?'), findsOneWidget);
    expect(find.byTooltip('View history'), findsOneWidget);
  });

  testWidgets('filters exercises by available difficulty', (tester) async {
    await _pumpScreen(tester, _FakeExerciseRepository.success(_exercises));

    await tester.tap(find.text('Intermediate').first);
    await tester.pumpAndSettle();

    expect(find.text('I think this is a good idea.'), findsOneWidget);
    expect(find.text('Hello, how are you today?'), findsNothing);
    expect(
      find.text('The meeting has been rescheduled for next week.'),
      findsNothing,
    );
  });

  testWidgets('opens practice route when an exercise card is tapped', (
    tester,
  ) async {
    await _pumpScreen(tester, _FakeExerciseRepository.success(_exercises));

    await tester.tap(find.text('Hello, how are you today?'));
    await tester.pumpAndSettle();

    expect(find.text('Practice route: ex001'), findsOneWidget);
  });

  testWidgets('opens history route from the compact app bar action', (
    tester,
  ) async {
    await _pumpScreen(tester, _FakeExerciseRepository.success(_exercises));

    await tester.tap(find.byTooltip('View history'));
    await tester.pumpAndSettle();

    expect(find.text('History route'), findsOneWidget);
  });

  testWidgets('shows a back action to return to the practice hub', (
    tester,
  ) async {
    await _pumpScreen(tester, _FakeExerciseRepository.success(_exercises));

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Practice route'), findsOneWidget);
  });

  testWidgets('shows lightweight loading skeletons while exercises load', (
    tester,
  ) async {
    final completer = Completer<Result<List<PronunciationExercise>>>();
    await _pumpScreen(
      tester,
      _FakeExerciseRepository.pending(completer.future),
      settle: false,
    );
    await tester.pump();

    expect(
      find.byKey(const Key('pronunciationExerciseLoadingSkeleton')),
      findsWidgets,
    );

    completer.complete(const Result.success(_exercises));
    await tester.pumpAndSettle();
  });

  testWidgets('shows a localized empty state without fake exercises', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      _FakeExerciseRepository.success(const <PronunciationExercise>[]),
    );

    expect(find.text('No pronunciation exercises'), findsOneWidget);
    expect(
      find.text('New practice sentences will be added soon.'),
      findsOneWidget,
    );
    expect(find.text('Hello, how are you today?'), findsNothing);
  });

  testWidgets('shows a friendly error state and retries loading', (
    tester,
  ) async {
    final repository = _FakeExerciseRepository.failureThenSuccess(_exercises);
    await _pumpScreen(tester, repository);

    expect(find.text('Could not load exercises'), findsOneWidget);
    expect(
      find.text('Please check your connection and try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(repository.loadCount, 2);
    expect(find.text('Hello, how are you today?'), findsOneWidget);
  });

  testWidgets('keeps long content usable at 320 width and 1.3 text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _pumpScreen(
      tester,
      _FakeExerciseRepository.success(_longExercises),
      textScaler: const TextScaler.linear(1.3),
    );

    expect(
      find.text(
        'The phenomenon demonstrates a significant correlation between the variables.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Câu này dài để kiểm tra phần dịch tiếng Việt có thể xuống dòng tự nhiên.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('has no blocking overflow at common compact widths', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in <double>[360, 390, 430]) {
      await tester.binding.setSurfaceSize(Size(width, 780));
      await _pumpScreen(
        tester,
        _FakeExerciseRepository.success(_longExercises),
      );

      expect(
        find.text(
          'The phenomenon demonstrates a significant correlation between the variables.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull, reason: 'width $width');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('provides exercise card semantics and difficulty text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pumpScreen(tester, _FakeExerciseRepository.success(_exercises));

      expect(
        find.bySemanticsLabel('Beginner exercise. Hello, how are you today?'),
        findsOneWidget,
      );
      expect(find.text('Beginner'), findsWidgets);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('keeps bottom content reachable above navigation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _pumpScreen(tester, _FakeExerciseRepository.success(_manyExercises));

    await tester.scrollUntilVisible(
      find.text('Final practice sentence.'),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('pronunciationExerciseList')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.text('Final practice sentence.'), findsOneWidget);
    expect(
      find.byKey(const Key('pronunciationExerciseListBottomPadding')),
      findsOneWidget,
    );
  });
}

Future<void> _pumpScreen(
  WidgetTester tester,
  PronunciationExerciseRepository repository, {
  TextScaler textScaler = TextScaler.noScaling,
  bool settle = true,
}) async {
  if (getIt.isRegistered<PronunciationExerciseRepository>()) {
    await getIt.unregister<PronunciationExerciseRepository>();
  }
  getIt.registerSingleton<PronunciationExerciseRepository>(repository);
  final router = GoRouter(
    initialLocation: AppRoutes.pronunciationList,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.practice,
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Practice route'))),
      ),
      GoRoute(
        path: AppRoutes.pronunciationList,
        builder: (context, state) => const PronunciationExerciseListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'history',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('History route'))),
          ),
          GoRoute(
            path: ':exerciseId',
            builder: (context, state) => Scaffold(
              body: Center(
                child: Text(
                  'Practice route: ${state.pathParameters['exerciseId']}',
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        );
      },
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

final class _FakeExerciseRepository implements PronunciationExerciseRepository {
  _FakeExerciseRepository._(this._loader);

  factory _FakeExerciseRepository.success(
    List<PronunciationExercise> exercises,
  ) {
    return _FakeExerciseRepository._(() async => Result.success(exercises));
  }

  factory _FakeExerciseRepository.pending(
    Future<Result<List<PronunciationExercise>>> future,
  ) {
    return _FakeExerciseRepository._(() => future);
  }

  factory _FakeExerciseRepository.failureThenSuccess(
    List<PronunciationExercise> exercises,
  ) {
    late _FakeExerciseRepository repository;
    repository = _FakeExerciseRepository._(() async {
      if (repository.loadCount == 1) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'SocketException: raw detail',
          ),
        );
      }
      return Result.success(exercises);
    });
    return repository;
  }

  final Future<Result<List<PronunciationExercise>>> Function() _loader;
  int loadCount = 0;

  @override
  Future<Result<List<PronunciationExercise>>> getExercises() {
    loadCount += 1;
    return _loader();
  }

  @override
  Future<Result<PronunciationExercise>> getExerciseById(String id) async {
    final result = await getExercises();
    return result.fold(
      onSuccess: (exercises) {
        final match = exercises
            .where((exercise) => exercise.id == id)
            .firstOrNull;
        if (match == null) {
          return const Result.failure(
            AppFailure(code: AppErrorCode.validation, message: 'Missing'),
          );
        }
        return Result.success(match);
      },
      onFailure: Result.failure,
    );
  }
}

const _exercises = <PronunciationExercise>[
  PronunciationExercise(
    id: 'ex001',
    targetText: 'Hello, how are you today?',
    translation: 'Xin chào, hôm nay bạn thế nào?',
    difficulty: DifficultyLevel.beginner,
  ),
  PronunciationExercise(
    id: 'ex002',
    targetText: 'I think this is a good idea.',
    translation: 'Tôi nghĩ đây là một ý tưởng hay.',
    difficulty: DifficultyLevel.intermediate,
  ),
  PronunciationExercise(
    id: 'ex003',
    targetText: 'The meeting has been rescheduled for next week.',
    translation: 'Cuộc họp đã được dời lại vào tuần tới.',
    difficulty: DifficultyLevel.advanced,
  ),
];

const _longExercises = <PronunciationExercise>[
  PronunciationExercise(
    id: 'long',
    targetText:
        'The phenomenon demonstrates a significant correlation between the variables.',
    translation:
        'Câu này dài để kiểm tra phần dịch tiếng Việt có thể xuống dòng tự nhiên.',
    difficulty: DifficultyLevel.advanced,
  ),
];

final _manyExercises = <PronunciationExercise>[
  ...List<PronunciationExercise>.generate(
    12,
    (index) => PronunciationExercise(
      id: 'generated-$index',
      targetText: 'Practice sentence number $index.',
      translation: 'Câu luyện tập số $index.',
      difficulty: index.isEven
          ? DifficultyLevel.beginner
          : DifficultyLevel.intermediate,
    ),
  ),
  const PronunciationExercise(
    id: 'final',
    targetText: 'Final practice sentence.',
    translation: 'Câu luyện tập cuối cùng.',
    difficulty: DifficultyLevel.advanced,
  ),
];
