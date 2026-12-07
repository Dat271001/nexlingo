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
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/notification_test_support.dart';

void main() {
  for (final general in [true, false]) {
    testWidgets('additional goal text is submitted only for GENERAL=$general', (
      tester,
    ) async {
      final repository = _GoalSurveyRepositorySpy();
      await tester.pumpGoalSurvey(repository: repository);
      await tester.tapGoalSurveyOption('learningPurpose', 'general');
      final field = find.byKey(const Key('goalOtherText'));
      await tester.ensureVisible(field);
      await tester.enterText(field, '  Read novels  ');
      expect(tester.widget<TextField>(field).maxLength, 200);
      await tester.selectRequiredGoalSurveyFields(
        learningPurpose: general ? 'general' : 'work',
      );
      await tester.tapGoalSurveySubmit();
      expect(
        repository.lastSubmission!.otherGoalText,
        general ? 'Read novels' : isNull,
      );
    });
  }
  setUpNotificationTests();
  setUpAll(loadNavigationCaptureFonts);
  for (final (width, scale) in [(390.0, 1.0), (320.0, 1.6)]) {
    testWidgets(
      'survey validation stays above unchanged content $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final capture = GlobalKey();
        await tester.pumpGoalSurvey(
          locale: const Locale('vi'),
          textScaler: TextScaler.linear(scale),
          capture: capture,
        );
        final footer = find.byKey(const Key('goalSurveySubmitButton'));
        final before = tester.getRect(footer);
        await tester.tapGoalSurveySubmit();
        expect(tester.getRect(footer), before);
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        await captureNavigation(
          tester,
          capture,
          'survey-validation-$width-$scale',
        );
        await tester.tap(find.byKey(const Key('goalSurveyPrevious')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('onboardingGetStarted')), findsOneWidget);
        expect(AppNotification.listenable.value, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('welcome starts the survey without a mutation', (tester) async {
    final repository = _GoalSurveyRepositorySpy();
    await tester.pumpGoalSurvey(repository: repository, start: false);
    expect(find.byKey(const Key('onboardingGetStarted')), findsOneWidget);
    expect(find.byKey(const Key('goalSurveySubmitButton')), findsNothing);
    expect(repository.submitCalls, 0);
    final hero = find.byType(SetupHero);
    final mascot = find.descendant(
      of: hero,
      matching: find.byType(NexLingoMascot),
    );
    final title = find.descendant(of: hero, matching: find.byType(Text)).first;
    expect(tester.getRect(mascot).right, lessThan(tester.getRect(title).left));
    await tester.tap(find.byKey(const Key('onboardingGetStarted')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('goalSurveyOption-learningPurpose-work')),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsNWidgets(5));
    expect(find.byKey(const Key('goalSurveyQuestionProgress')), findsOneWidget);
  });

  for (final language in ['en', 'vi']) {
    testWidgets('all approved $language options remain available by step', (
      tester,
    ) async {
      await tester.pumpGoalSurvey(locale: Locale(language));
      final labels = language == 'en'
          ? _englishOptionLabels
          : _vietnameseOptionLabels;
      var offset = 0;
      const groups = [
        'learningPurpose',
        'focusSkills',
        'preferredEnvironment',
        'previousExperience',
        'dailyStudyMinutes',
      ];
      const first = ['work', 'speaking', 'guided', 'basic', '10'];
      const lengths = [5, 6, 4, 4, 5];
      for (var step = 0; step < groups.length; step++) {
        for (final label in labels.skip(offset).take(lengths[step])) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.byKey(const Key('goalSurveyOtherTextField')), findsNothing);
        expect(find.byType(TextField), findsNothing);
        offset += lengths[step];
        if (step < 4) {
          await tester.tapGoalSurveyOption(groups[step], first[step]);
          await tester.tapGoalSurveySubmit();
        }
      }
    });
  }

  testWidgets('single selection changes and survives Back across questions', (
    tester,
  ) async {
    await tester.pumpGoalSurvey();
    await tester.tapGoalSurveyOption('learningPurpose', 'work');
    await tester.tapGoalSurveyOption('learningPurpose', 'travel');
    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-work')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-travel')),
      findsOneWidget,
    );
    await tester.tapGoalSurveySubmit();
    await tester.tapGoalSurveyOption('focusSkills', 'speaking');
    await tester.tap(find.byKey(const Key('goalSurveyPrevious')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('goalSurveySelected-learningPurpose-travel')),
      findsOneWidget,
    );
    await tester.tapGoalSurveySubmit();
    expect(
      find.byKey(const Key('goalSurveySelected-focusSkills-speaking')),
      findsOneWidget,
    );
  });

  testWidgets('single-choice goals use radio indicators', (tester) async {
    await tester.pumpGoalSurvey();
    await tester.tapGoalSurveyOption('learningPurpose', 'work');

    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(4));

    await tester.tapGoalSurveySubmit();
    expect(find.byIcon(Icons.check_box_rounded), findsNothing);
    expect(find.byIcon(Icons.check_box_outline_blank), findsNWidgets(6));
  });

  testWidgets('focusSkills enforces max three and supports deselection', (
    tester,
  ) async {
    await tester.pumpGoalSurvey();
    await tester.tapGoalSurveyOption('learningPurpose', 'work');
    await tester.tapGoalSurveySubmit();
    for (final skill in ['speaking', 'listening', 'pronunciation']) {
      await tester.tapGoalSurveyOption('focusSkills', skill);
    }
    await tester.tapGoalSurveyOption('focusSkills', 'reading');
    expect(find.text('Choose up to 3 focus skills.'), findsOneWidget);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GoalSurveyView),
        matching: find.text('Choose up to 3 focus skills.'),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('appNotificationActionButton')), findsNothing);
    expect(
      find.byKey(const Key('goalSurveySelected-focusSkills-reading')),
      findsNothing,
    );
    await tester.tapGoalSurveyOption('focusSkills', 'pronunciation');
    await tester.tapGoalSurveyOption('focusSkills', 'reading');
    expect(
      find.byKey(const Key('goalSurveySelected-focusSkills-reading')),
      findsOneWidget,
    );
  });

  testWidgets('every required group validates before advancing without POST', (
    tester,
  ) async {
    final repository = _GoalSurveyRepositorySpy();
    await tester.pumpGoalSurvey(repository: repository);
    const choices = [
      ('learningPurpose', 'work'),
      ('focusSkills', 'speaking'),
      ('preferredEnvironment', 'guided'),
      ('previousExperience', 'basic'),
    ];
    for (final choice in choices) {
      final button = find.byKey(const Key('goalSurveySubmitButton'));
      final before = tester.getRect(button);
      await tester.tapGoalSurveySubmit();
      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(tester.getRect(button), before);
      expect(
        find.descendant(
          of: find.byType(GoalSurveyView),
          matching: find.text('This field is required.'),
        ),
        findsNothing,
      );
      expect(repository.submitCalls, 0);
      await tester.tapGoalSurveyOption(choice.$1, choice.$2);
      expect(AppNotification.listenable.value, isNull);
      await tester.tapGoalSurveySubmit();
    }
  });

  testWidgets(
    'validation expires, repeats on another tap and does not dismiss another notice',
    (tester) async {
      await tester.pumpGoalSurvey();
      final back = find.byKey(const Key('goalSurveyPrevious'));
      expect(
        tester.widget<IconButton>(back).color,
        Theme.of(tester.element(back)).colorScheme.primary,
      );
      await tester.tapGoalSurveySubmit();
      await tester.pump(const Duration(milliseconds: 4500));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      await tester.tapGoalSurveySubmit();
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      AppNotification.showSuccess(message: 'Other action saved');
      await tester.pumpAndSettle();
      await tester.tapGoalSurveyOption('learningPurpose', 'work');
      expect(AppNotification.listenable.value?.message, 'Other action saved');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  for (final minutes in <int?>[null, 30]) {
    testWidgets('submits supported codes and optional minutes=$minutes', (
      tester,
    ) async {
      final repository = _GoalSurveyRepositorySpy();
      var refreshes = 0;
      await tester.pumpGoalSurvey(
        repository: repository,
        onSetupStatusRefreshRequested: () => refreshes++,
      );
      await tester.selectRequiredGoalSurveyFields(
        learningPurpose: 'work',
        focusSkills: ['speaking', 'listening'],
        preferredEnvironment: 'mobile',
        previousExperience: 'beginner',
      );
      if (minutes != null) {
        await tester.tapGoalSurveyOption('dailyStudyMinutes', '$minutes');
      }
      await tester.tapGoalSurveySubmit();
      expect(repository.submitCalls, 1);
      final submission = repository.lastSubmission!;
      expect(submission.learningGoal, LearningGoal.work);
      expect(submission.focusSkills, [
        FocusSkill.speaking,
        FocusSkill.listening,
      ]);
      expect(submission.preferredEnvironment, 'mobile');
      expect(submission.previousExperience, 'beginner');
      expect(submission.dailyStudyMinutes, minutes);
      expect(refreshes, 1);
      expect(find.text('Your goals are saved'), findsNothing);
      expect(find.byKey(const Key('onboardingGetStarted')), findsNothing);
      expect(
        find.byKey(const Key('goalSurveyOption-dailyStudyMinutes-30')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('settingsSubmitButton')), findsNothing);
      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsNothing,
      );
      await tester.tapGoalSurveySubmit();
      expect(repository.submitCalls, 1);
      expect(refreshes, 2);
    });
  }

  testWidgets('failed submit retains all choices and retries only on tap', (
    tester,
  ) async {
    final repository = _GoalSurveyRepositorySpy(
      results: [
        const Result.failure(
          AppFailure(code: AppErrorCode.server, message: 'raw failure'),
        ),
        const Result.success(null),
      ],
    );
    await tester.pumpGoalSurvey(repository: repository);
    await tester.selectRequiredGoalSurveyFields();
    await tester.tapGoalSurveyOption('dailyStudyMinutes', '45');
    await tester.tapGoalSurveySubmit();
    expect(repository.submitCalls, 1);
    expect(find.text('raw failure'), findsNothing);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(
      find.text('The connection is unstable. Please try again shortly.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('goalSurveySelected-dailyStudyMinutes-45')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
    const previous = [
      ('previousExperience', 'basic'),
      ('preferredEnvironment', 'guided'),
      ('focusSkills', 'speaking'),
      ('learningPurpose', 'communication'),
    ];
    for (final choice in previous) {
      await tester.tap(find.byKey(const Key('goalSurveyPrevious')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(Key('goalSurveySelected-${choice.$1}-${choice.$2}')),
        findsOneWidget,
      );
    }
    for (var i = 0; i < 4; i++) {
      await tester.tapGoalSurveySubmit();
    }
    await tester.tapGoalSurveySubmit();
    expect(repository.submitCalls, 2);
    expect(repository.lastSubmission?.dailyStudyMinutes, 45);
  });

  testWidgets('submission is single flight and disables editing', (
    tester,
  ) async {
    final pending = Completer<Result<void>>();
    final repository = _GoalSurveyRepositorySpy(pendingResult: pending.future);
    await tester.pumpGoalSurvey(repository: repository);
    await tester.selectRequiredGoalSurveyFields();
    final button = find.byKey(const Key('goalSurveySubmitButton'));
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    expect(repository.submitCalls, 1);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    pending.complete(const Result.success(null));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'accepted survey retains last form through status wait and retry',
    (tester) async {
      final pending = Completer<Result<void>>();
      final repo = _GoalSurveyRepositorySpy(pendingResult: pending.future);
      var refreshes = 0;
      void refresh() => refreshes++;
      await tester.pumpGoalSurvey(
        repository: repo,
        onSetupStatusRefreshRequested: refresh,
      );
      await tester.selectRequiredGoalSurveyFields();
      await tester.tapGoalSurveyOption('dailyStudyMinutes', '30');
      final view = tester.state<GoalSurveyViewState>(
        find.byType(GoalSurveyView),
      );
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      final offset = scroll.position.pixels;
      final button = find.byKey(const Key('goalSurveySubmitButton'));
      await tester.tap(button);
      await tester.pump();
      expect(
        find.descendant(
          of: button,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      pending.complete(const Result.success(null));
      await tester.pump();
      await tester.pumpGoalSurvey(
        repository: repo,
        start: false,
        isRefreshing: true,
        onSetupStatusRefreshRequested: refresh,
      );
      expect(tester.state(find.byType(GoalSurveyView)), same(view));
      expect(tester.state(find.byType(Scrollable).first), same(scroll));
      expect(scroll.position.pixels, offset);
      expect(find.byKey(const Key('onboardingGetStarted')), findsNothing);
      expect(find.text('Your goals are saved'), findsNothing);
      expect(
        find.descendant(
          of: button,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(view.goBack(), isTrue);
      for (final option in tester.widgetList<NexLingoSelectionOption>(
        find.byType(NexLingoSelectionOption),
      )) {
        expect(option.onTap, isNull);
      }
      await tester.pumpGoalSurvey(
        repository: repo,
        start: false,
        onSetupStatusRefreshRequested: refresh,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('goalSurveySelected-dailyStudyMinutes-30')),
        findsOneWidget,
      );
      expect(view.goBack(), isFalse);
      await tester.tapGoalSurveySubmit();
      expect(repo.submitCalls, 1);
      expect(refreshes, 2);
    },
  );

  testWidgets('compact welcome and question at normal Vietnamese text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final capture = GlobalKey();
    await tester.pumpGoalSurvey(
      locale: const Locale('vi'),
      start: false,
      capture: capture,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await captureNavigation(tester, capture, 'onboarding-welcome-390-normal');
    await tester.tap(find.byKey(const Key('onboardingGetStarted')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('goalSurveySubmitButton')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await captureNavigation(tester, capture, 'onboarding-question-390-normal');
  });

  for (final (width, height) in [
    (320.0, 740.0),
    (360.0, 740.0),
    (390.0, 740.0),
    (430.0, 740.0),
    (720.0, 740.0),
    (740.0, 360.0),
  ]) {
    for (final language in ['en', 'vi']) {
      testWidgets('survey footer reachable $width $language at 1.6', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final capture = GlobalKey();
        await tester.pumpGoalSurvey(
          locale: Locale(language),
          textScaler: const TextScaler.linear(1.6),
          start: false,
          capture: capture,
        );
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          capture,
          'setup-welcome-$language-$width',
        );
        await tester.tap(find.byKey(const Key('onboardingGetStarted')));
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          capture,
          'setup-goals-$language-$width',
        );
        final button = find.byKey(const Key('goalSurveySubmitButton'));
        expect(button.hitTestable(), findsOneWidget);
        await tester.selectRequiredGoalSurveyFields();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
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
    bool start = true,
    bool isRefreshing = false,
    GlobalKey? capture,
  }) async {
    await pumpWidget(
      MaterialApp(
        locale: locale,
        theme: navigationCaptureTheme(AppTheme.light()),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: capture,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: textScaler, disableAnimations: true),
            child: buildTestNotificationHost(context, child),
          ),
        ),
        home: Scaffold(
          body: SafeArea(
            child: GoalSurveyView(
              isRefreshing: isRefreshing,
              repository: repository ?? _GoalSurveyRepositorySpy(),
              onSetupStatusRefreshRequested:
                  onSetupStatusRefreshRequested ?? () {},
            ),
          ),
        ),
      ),
    );
    if (start) {
      await tap(find.byKey(const Key('onboardingGetStarted')));
      await pumpAndSettle();
    }
  }

  Future<void> selectRequiredGoalSurveyFields({
    String learningPurpose = 'communication',
    List<String> focusSkills = const <String>['speaking'],
    String preferredEnvironment = 'guided',
    String previousExperience = 'basic',
  }) async {
    await tapGoalSurveyOption('learningPurpose', learningPurpose);
    await tapGoalSurveySubmit();
    for (final skill in focusSkills) {
      await tapGoalSurveyOption('focusSkills', skill);
    }
    await tapGoalSurveySubmit();
    await tapGoalSurveyOption('preferredEnvironment', preferredEnvironment);
    await tapGoalSurveySubmit();
    await tapGoalSurveyOption('previousExperience', previousExperience);
    await tapGoalSurveySubmit();
  }

  Future<void> tapGoalSurveyOption(String group, String code) async {
    final finder = find.byKey(Key('goalSurveyOption-$group-$code'));
    await ensureVisible(finder);
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> tapGoalSurveySubmit() async {
    final finder = find.byKey(const Key('goalSurveySubmitButton'));
    await ensureVisible(finder);
    await tap(finder);
    await pumpAndSettle();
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
