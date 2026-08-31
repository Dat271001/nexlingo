import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/goal_survey/presentation/goal_survey_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('Goal Survey renders approved EN predefined options', (
    tester,
  ) async {
    await tester.pumpGoalSurvey();

    for (final label in _englishOptionLabels) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byKey(const Key('goalSurveyView')), findsOneWidget);
    expect(find.byKey(const Key('goalLearningPurposeField')), findsNothing);
    expect(find.byKey(const Key('goalFocusSkillsField')), findsNothing);
  });

  testWidgets('Goal Survey renders approved VI predefined options', (
    tester,
  ) async {
    await tester.pumpGoalSurvey(locale: const Locale('vi'));

    for (final label in _vietnameseOptionLabels) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets(
    'Goal Survey does not expose a functional Other custom-text option without backend field',
    (tester) async {
      await tester.pumpGoalSurvey(locale: const Locale('vi'));

      expect(find.text('Other'), findsNothing);
      expect(find.text('Khác'), findsNothing);
      expect(find.byKey(const Key('goalSurveyOtherTextField')), findsNothing);
    },
  );

  testWidgets('single-select sections update selected state immediately', (
    tester,
  ) async {
    await tester.pumpGoalSurvey();

    await tester.tapGoalSurveyOption('learningPurpose', 'career');

    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-career')),
      findsOneWidget,
    );

    await tester.tapGoalSurveyOption('learningPurpose', 'travel');

    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-career')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-travel')),
      findsOneWidget,
    );

    await tester.tapGoalSurveyOption('preferredEnvironment', 'guided');
    await tester.tapGoalSurveyOption('preferredEnvironment', 'balanced');
    await tester.tapGoalSurveyOption('previousExperience', 'basic');
    await tester.tapGoalSurveyOption('previousExperience', 'intermediate');

    expect(
      find.byKey(const Key('goalSurveySelected-preferredEnvironment-guided')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('goalSurveySelected-preferredEnvironment-balanced')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('goalSurveySelected-previousExperience-basic')),
      findsNothing,
    );
    expect(
      find.byKey(
        const Key('goalSurveySelected-previousExperience-intermediate'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'focusSkills multi-select enforces verified max of 5 from backend contract',
    (tester) async {
      await tester.pumpGoalSurvey();

      await tester.selectRequiredGoalSurveyFields(
        focusSkills: const <String>[
          'speaking',
          'listening',
          'pronunciation',
          'vocabulary',
          'grammar',
        ],
      );
      await tester.tapGoalSurveyOption('focusSkills', 'reading');

      expect(
        find.byKey(const Key('goalSurveySelected-focusSkills-reading')),
        findsNothing,
      );
      expect(find.text('Choose up to 5 focus skills.'), findsOneWidget);
    },
  );

  testWidgets(
    'local validation enforces required backend-supported sections without calling repository',
    (tester) async {
      final repository = _GoalSurveyRepositorySpy();
      await tester.pumpGoalSurvey(repository: repository);

      await tester.tapGoalSurveySubmit();

      expect(repository.submitCalls, 0);
      expect(find.text('This field is required.'), findsWidgets);
    },
  );

  testWidgets(
    'optional dailyStudyMinutes may be omitted while required sections submit stable codes',
    (tester) async {
      var refreshCount = 0;
      final repository = _GoalSurveyRepositorySpy();
      await tester.pumpGoalSurvey(
        repository: repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );

      await tester.selectRequiredGoalSurveyFields(
        learningPurpose: 'career',
        focusSkills: const <String>['speaking', 'listening'],
        preferredEnvironment: 'mobile',
        previousExperience: 'beginner',
      );
      await tester.tapGoalSurveySubmit();
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 1);
      expect(repository.lastSubmission?.learningPurpose, 'career');
      expect(repository.lastSubmission?.focusSkills, <String>[
        'speaking',
        'listening',
      ]);
      expect(repository.lastSubmission?.preferredEnvironment, 'mobile');
      expect(repository.lastSubmission?.previousExperience, 'beginner');
      expect(repository.lastSubmission?.dailyStudyMinutes, isNull);
      expect(
        repository.lastSubmission?.learningPurpose,
        isNot('Work & career'),
      );
      expect(refreshCount, 1);
    },
  );

  testWidgets(
    'dailyStudyMinutes selection serializes as int with supported stable codes',
    (tester) async {
      final repository = _GoalSurveyRepositorySpy();
      await tester.pumpGoalSurvey(repository: repository);

      await tester.selectRequiredGoalSurveyFields();
      await tester.tapGoalSurveyOption('dailyStudyMinutes', '30');
      await tester.tapGoalSurveySubmit();
      await tester.pumpAndSettle();

      expect(repository.lastSubmission?.dailyStudyMinutes, 30);
      expect(repository.lastSubmission?.learningPurpose, 'daily_communication');
      expect(repository.lastSubmission?.focusSkills, <String>['speaking']);
      expect(repository.lastSubmission?.preferredEnvironment, 'guided');
      expect(repository.lastSubmission?.previousExperience, 'basic');
    },
  );

  testWidgets(
    'Goal Survey submission failure preserves selected supported options',
    (tester) async {
      final repository = _GoalSurveyRepositorySpy(
        results: <Result<void>>[
          const Result<void>.failure(
            AppFailure(
              code: AppErrorCode.server,
              message: 'Could not save goal survey.',
            ),
          ),
          const Result<void>.success(null),
        ],
      );
      var refreshCount = 0;
      await tester.pumpGoalSurvey(
        repository: repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );

      await tester.selectRequiredGoalSurveyFields();
      await tester.tapGoalSurveyOption('dailyStudyMinutes', '45');
      await tester.tapGoalSurveySubmit();
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 1);
      expect(find.text('Could not save goal survey.'), findsOneWidget);
      expect(
        find.byKey(
          const Key('goalSurveySelected-learningPurpose-daily_communication'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('goalSurveySelected-focusSkills-speaking')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('goalSurveySelected-preferredEnvironment-guided')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('goalSurveySelected-previousExperience-basic')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('goalSurveySelected-dailyStudyMinutes-45')),
        findsOneWidget,
      );

      await tester.tapGoalSurveySubmit();
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 2);
      expect(refreshCount, 1);
    },
  );

  testWidgets(
    'Goal Survey success requests backend status re-resolution instead of locally guessing Settings',
    (tester) async {
      final repository = _GoalSurveyRepositorySpy();
      var refreshCount = 0;
      await tester.pumpGoalSurvey(
        repository: repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );

      await tester.selectRequiredGoalSurveyFields();
      await tester.tapGoalSurveySubmit();
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 1);
      expect(refreshCount, 1);
      expect(find.byKey(const Key('settingsSubmitButton')), findsNothing);
      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsNothing,
      );
    },
  );

  testWidgets('Goal Survey prevents duplicate submission while in flight', (
    tester,
  ) async {
    final completer = Completer<Result<void>>();
    final repository = _GoalSurveyRepositorySpy(
      pendingResult: completer.future,
    );
    var refreshCount = 0;
    await tester.pumpGoalSurvey(
      repository: repository,
      onSetupStatusRefreshRequested: () => refreshCount += 1,
    );

    await tester.selectRequiredGoalSurveyFields();
    await tester.tapGoalSurveySubmit();
    await tester.tapGoalSurveySubmit();

    expect(repository.submitCalls, 1);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('goalSurveySubmitButton')))
          .onPressed,
      isNull,
    );

    completer.complete(const Result<void>.success(null));
    await tester.pumpAndSettle();

    expect(repository.submitCalls, 1);
    expect(refreshCount, 1);
  });

  testWidgets(
    'Goal Survey renders responsive states without Flutter layout errors',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final variants = <({Size size, TextScaler textScaler})>[
        (size: const Size(390, 844), textScaler: TextScaler.noScaling),
        (size: const Size(320, 568), textScaler: TextScaler.noScaling),
        (size: const Size(390, 844), textScaler: const TextScaler.linear(1.6)),
        (size: const Size(1024, 768), textScaler: TextScaler.noScaling),
      ];

      for (final variant in variants) {
        tester.view.physicalSize = variant.size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpGoalSurvey(textScaler: variant.textScaler);
        await tester.ensureVisible(
          find.byKey(const Key('goalSurveySubmitButton')),
        );

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('goalSurveySubmitButton')), findsOneWidget);
      }
    },
  );
}

const List<String> _englishOptionLabels = <String>[
  'Daily communication',
  'Work & career',
  'Travel',
  'Study & exams',
  'Self-improvement',
  'Speaking',
  'Listening',
  'Pronunciation',
  'Vocabulary',
  'Grammar',
  'Reading',
  'Writing',
  'Mobile & flexible',
  'Guided learning',
  'Practice-first',
  'Balanced',
  'Just starting',
  'Know the basics',
  'Some practical experience',
  'Returning learner',
  '10 minutes',
  '20 minutes',
  '30 minutes',
  '45 minutes',
  '60 minutes',
];

const List<String> _vietnameseOptionLabels = <String>[
  'Giao tiếp hằng ngày',
  'Công việc & sự nghiệp',
  'Du lịch',
  'Học tập & thi cử',
  'Phát triển bản thân',
  'Nói',
  'Nghe',
  'Phát âm',
  'Từ vựng',
  'Ngữ pháp',
  'Đọc',
  'Viết',
  'Học linh hoạt trên điện thoại',
  'Học theo lộ trình hướng dẫn',
  'Học chủ yếu qua luyện tập',
  'Kết hợp cân bằng',
  'Mới bắt đầu',
  'Đã biết một số kiến thức cơ bản',
  'Đã học và có thể giao tiếp cơ bản',
  'Đã từng học nhưng bị gián đoạn',
  '10 phút',
  '20 phút',
  '30 phút',
  '45 phút',
  '60 phút',
];

extension on WidgetTester {
  Future<void> pumpGoalSurvey({
    _GoalSurveyRepositorySpy? repository,
    Locale? locale,
    VoidCallback? onSetupStatusRefreshRequested,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    return pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: MaterialApp(
          locale: locale,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GoalSurveyView(
                    repository: repository ?? _GoalSurveyRepositorySpy(),
                    onSetupStatusRefreshRequested:
                        onSetupStatusRefreshRequested ?? () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> selectRequiredGoalSurveyFields({
    String learningPurpose = 'daily_communication',
    List<String> focusSkills = const <String>['speaking'],
    String preferredEnvironment = 'guided',
    String previousExperience = 'basic',
  }) async {
    await tapGoalSurveyOption('learningPurpose', learningPurpose);
    for (final skill in focusSkills) {
      await tapGoalSurveyOption('focusSkills', skill);
    }
    await tapGoalSurveyOption('preferredEnvironment', preferredEnvironment);
    await tapGoalSurveyOption('previousExperience', previousExperience);
  }

  Future<void> tapGoalSurveyOption(String group, String code) async {
    final finder = find.byKey(Key('goalSurveyOption-$group-$code'));
    await ensureVisible(finder);
    await tap(finder);
    await pump();
  }

  Future<void> tapGoalSurveySubmit() async {
    final finder = find.byKey(const Key('goalSurveySubmitButton'));
    await ensureVisible(finder);
    await tap(finder);
    await pump();
  }
}

final class _GoalSurveyRepositorySpy implements GoalSurveyRepository {
  _GoalSurveyRepositorySpy({
    List<Result<void>>? results,
    Future<Result<void>>? pendingResult,
  }) : _results = List<Result<void>>.of(
         results ?? const <Result<void>>[Result<void>.success(null)],
       ),
       _pendingResult = pendingResult;

  final List<Result<void>> _results;
  final Future<Result<void>>? _pendingResult;
  int submitCalls = 0;
  GoalSurveySubmission? lastSubmission;

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    submitCalls += 1;
    lastSubmission = submission;
    final pendingResult = _pendingResult;
    if (pendingResult != null) return pendingResult;
    if (_results.isEmpty) return const Result<void>.success(null);
    return _results.removeAt(0);
  }
}
