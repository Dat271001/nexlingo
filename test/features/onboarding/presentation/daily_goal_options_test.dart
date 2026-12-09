import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_settings_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';

OnboardingStatus status(List<int> options, {int? saved}) => OnboardingStatus(
  goalSurveyCompleted: true,
  placementTestCompleted: true,
  settingsCompleted: false,
  onboardingCompleted: false,
  nextStep: OnboardingStep.fromRaw('SETTINGS'),
  stepNumber: 4,
  totalSteps: 4,
  userName: null,
  placementCefrLevel: null,
  dailyGoalXp: saved,
  dailyGoalOptions: options,
  roadmapGenerated: true,
);

Future<void> pump(WidgetTester tester, FakeOnboardingRepository repo) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: OnboardingSettingsView(
          repository: repo,
          initialRoadmap: const OnboardingRoadmap(cefrLevel: 'A2'),
          onSaved: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('roadmapContinueButton')));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(AppNotification.removeCurrent);
  test('status DTO reads variable daily goal options', () {
    final dto = OnboardingStatusResponseDto.fromJson({
      'goalSurveyCompleted': true,
      'placementTestCompleted': true,
      'settingsCompleted': false,
      'onboardingCompleted': false,
      'nextStep': 'SETTINGS',
      'stepNumber': 4,
      'totalSteps': 4,
      'dailyGoalXp': 31,
      'dailyGoalOptions': [7, 13, 25, 70, 90, 110],
    });
    expect(dto.dailyGoalOptions, [7, 13, 25, 70, 90, 110]);
    expect(dto.dailyGoalXp, 31);
  });
  testWidgets(
    'six server options and saved legacy goal remain selectable without silent save',
    (tester) async {
      final repo = FakeOnboardingRepository(
        status: status([7, 13, 25, 70, 90, 110], saved: 31),
      );
      await pump(tester, repo);
      for (final value in [7, 13, 25, 70, 90, 110, 31]) {
        expect(find.byKey(Key('dailyGoalChip-$value')), findsOneWidget);
      }
      expect(find.byKey(const Key('dailyGoalChip-20')), findsNothing);
      expect(
        tester
            .widget<NexLingoSelectionOption>(
              find.byKey(const Key('dailyGoalChip-31')),
            )
            .selected,
        true,
      );
      expect(repo.settingsCallCount, 0);
      await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
      await tester.tap(find.byKey(const Key('settingsSubmitButton')));
      await tester.pumpAndSettle();
      expect(repo.lastSettings?.dailyGoalXp, 31);
    },
  );
  testWidgets(
    '4001 reloads options and waits for explicit reselection without replay',
    (tester) async {
      var options = [7, 13];
      var attempts = 0;
      final repo = FakeOnboardingRepository(
        statusLoader: () async => Result.success(status(options)),
        settingsAction: () async => ++attempts == 1
            ? const Result.failure(
                AppFailure(
                  code: AppErrorCode.validation,
                  message: '4001',
                  cause: OnboardingFailure.invalidPayload,
                ),
              )
            : const Result.success(null),
      );
      await pump(tester, repo);
      await tester.tap(find.byKey(const Key('dailyGoalChip-7')));
      await tester.pump();
      options = [25, 70];
      await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
      await tester.tap(find.byKey(const Key('settingsSubmitButton')));
      await tester.pumpAndSettle();
      expect(repo.statusCallCount, 2);
      expect(repo.settingsCallCount, 1);
      expect(find.byKey(const Key('dailyGoalChip-7')), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('settingsSubmitButton')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('dailyGoalChip-25')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('settingsSubmitButton')));
      await tester.pumpAndSettle();
      expect(repo.settingsCallCount, 2);
      expect(repo.lastSettings?.dailyGoalXp, 25);
      expect(repo.lastSettings?.reminderTime, isNull);
      AppNotification.removeCurrent();
    },
  );
}
