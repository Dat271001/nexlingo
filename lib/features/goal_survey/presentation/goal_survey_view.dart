import 'package:flutter/material.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/goal_survey_option_catalog.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import 'package:nexlingo/shared/widgets/setup_overview_card.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class GoalSurveyView extends StatefulWidget {
  const GoalSurveyView({
    required this.repository,
    required this.onSetupStatusRefreshRequested,
    this.isRefreshing = false,
    super.key,
  });

  final GoalSurveyRepository repository;
  final VoidCallback onSetupStatusRefreshRequested;
  final bool isRefreshing;

  @override
  State<GoalSurveyView> createState() => GoalSurveyViewState();
}

final class GoalSurveyViewState extends State<GoalSurveyView> {
  int _questionIndex = -1;
  LearningGoal? _learningPurpose;
  final _otherGoal = TextEditingController();
  final Set<FocusSkill> _focusSkills = <FocusSkill>{};
  String? _preferredEnvironment;
  String? _previousExperience;
  int? _dailyStudyMinutes;
  bool _isSubmitting = false;
  bool _submissionAccepted = false;
  AppNotificationData? _validationNotification;
  AppFailure? _failure;

  bool get _busy => _isSubmitting || widget.isRefreshing;
  bool get _editable => !_busy && !_submissionAccepted;

  bool goBack() {
    if (_busy) return true;
    if (_submissionAccepted || _questionIndex < 0) return false;
    _clearValidation();
    setState(() {
      _questionIndex--;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_questionIndex < 0) {
      return SetupStage(
        key: const Key('goalSurveyView'),
        header: const OnboardingStepHeader(step: 1),
        footer: NexLingoPrimaryButton(
          buttonKey: const Key('onboardingGetStarted'),
          label: l10n.setupGetStarted,
          icon: Icons.arrow_forward,
          onPressed: () => setState(() => _questionIndex = 0),
        ),
        child: NexLingoLayeredContent(
          brandedHeader: true,
          header: SetupHero(
            title: l10n.setupWelcomeTitle,
            subtitle: l10n.setupWelcomeBody,
            mascot: NexLingoMascotState.greeting,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in [
                (Icons.flag_outlined, l10n.setupStepGoals),
                (Icons.quiz_outlined, l10n.setupStepPlacement),
                (Icons.route_outlined, l10n.setupStepRoadmap),
                (Icons.today_outlined, l10n.setupStepDailyGoal),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.space2,
                  ),
                  child: SetupOverviewCard(icon: item.$1, label: item.$2),
                ),
            ],
          ),
        ),
      );
    }
    final groups = <Widget>[
      _OptionGroup<LearningGoal>(
        groupKey: 'learningPurpose',
        title: l10n.goalLearningPurposeLabel,
        options: GoalSurveyOptionCatalog.learningPurposes,
        selectedValues: _learningPurpose == null
            ? const {}
            : {_learningPurpose!},
        enabled: _editable,
        onSelected: (option) => setState(() {
          _clearValidation();
          _learningPurpose = option.value;
          _failure = null;
        }),
      ),
      _OptionGroup<FocusSkill>(
        groupKey: 'focusSkills',
        title: l10n.goalFocusSkillsLabel,
        options: GoalSurveyOptionCatalog.focusSkills,
        selectedValues: _focusSkills,
        enabled: _editable,
        onSelected: _toggleFocusSkill,
      ),
      _OptionGroup<String>(
        groupKey: 'preferredEnvironment',
        title: l10n.goalEnvironmentLabel,
        options: GoalSurveyOptionCatalog.preferredEnvironments,
        selectedValues: _preferredEnvironment == null
            ? const {}
            : {_preferredEnvironment!},
        enabled: _editable,
        onSelected: (option) => setState(() {
          _clearValidation();
          _preferredEnvironment = option.value;
          _failure = null;
        }),
      ),
      _OptionGroup<String>(
        groupKey: 'previousExperience',
        title: l10n.goalExperienceLabel,
        options: GoalSurveyOptionCatalog.previousExperiences,
        selectedValues: _previousExperience == null
            ? const {}
            : {_previousExperience!},
        enabled: _editable,
        onSelected: (option) => setState(() {
          _clearValidation();
          _previousExperience = option.value;
          _failure = null;
        }),
      ),
      _DailyMinutesGroup(
        selectedMinutes: _dailyStudyMinutes,
        enabled: _editable,
        onSelected: (minutes) => setState(() {
          _dailyStudyMinutes = _dailyStudyMinutes == minutes ? null : minutes;
          _failure = null;
        }),
      ),
    ];
    return SetupStage(
      key: const Key('goalSurveyView'),
      scrollKey: ValueKey('goalSurveyScroll-$_questionIndex'),
      header: const OnboardingStepHeader(step: 1),
      footer: Row(
        children: [
          IconButton(
            key: const Key('goalSurveyPrevious'),
            color: Theme.of(context).colorScheme.primary,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: !_editable ? null : goBack,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: AppSpacing.space2),
          Expanded(
            child: NexLingoPrimaryButton(
              buttonKey: const Key('goalSurveySubmitButton'),
              label: _questionIndex == groups.length - 1
                  ? l10n.goalSurveySubmit
                  : l10n.continueToNext,
              icon: Icons.arrow_forward,
              loading: _busy,
              onPressed: _next,
            ),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.onboardingGoalTitle,
              key: const Key('goalSurveyTitle'),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.setupGoalsBody,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.space3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.appColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space3,
                    vertical: AppSpacing.space1,
                  ),
                  child: Text(
                    l10n.placementProgress(_questionIndex + 1, groups.length),
                    key: const Key('goalSurveyQuestionProgress'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            if (_questionIndex == groups.length - 1) ...[
              Text(
                l10n.setupOptional,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
            groups[_questionIndex],
            if (_questionIndex == 0 &&
                _learningPurpose == LearningGoal.general) ...[
              const SizedBox(height: AppSpacing.space3),
              TextField(
                key: const Key('goalOtherText'),
                controller: _otherGoal,
                enabled: _editable,
                maxLength: 200,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.goalOtherText),
              ),
            ],
            if (_failure != null)
              AppErrorFeedback(
                message: l10n.onboardingRecoveryNetworkBody,
                errorIdentity: _failure,
              ),
          ],
        ),
      ),
    );
  }

  void _next() {
    if (_busy) return;
    final valid = switch (_questionIndex) {
      0 => _learningPurpose != null,
      1 =>
        _focusSkills.isNotEmpty &&
            _focusSkills.length <= GoalSurveyOptionCatalog.maxFocusSkills,
      2 => _preferredEnvironment != null,
      3 => _previousExperience != null,
      _ => true,
    };
    if (!valid) {
      _showValidation(context.l10n.requiredField);
      return;
    }
    _clearValidation();
    if (_questionIndex == 4) {
      _submit();
    } else {
      setState(() {
        _questionIndex++;
      });
    }
  }

  void _showValidation(String message) {
    final notification = AppNotificationData(
      type: AppNotificationType.error,
      message: message,
    );
    _validationNotification = notification;
    AppNotification.show(notification);
  }

  void _clearValidation({bool deferred = false}) {
    final notification = _validationNotification;
    _validationNotification = null;
    if (notification == null) return;
    void dismiss() {
      if (identical(AppNotification.listenable.value, notification)) {
        AppNotification.dismissCurrent();
      }
    }

    if (deferred) {
      WidgetsBinding.instance.addPostFrameCallback((_) => dismiss());
    } else {
      dismiss();
    }
  }

  @override
  void dispose() {
    _otherGoal.dispose();
    _clearValidation(deferred: true);
    super.dispose();
  }

  void _toggleFocusSkill(GoalSurveyOption<FocusSkill> option) {
    if (!_editable) return;
    if (!_focusSkills.contains(option.value) &&
        _focusSkills.length >= GoalSurveyOptionCatalog.maxFocusSkills) {
      _showValidation(
        context.l10n.goalFocusSkillsMaxError(
          GoalSurveyOptionCatalog.maxFocusSkills,
        ),
      );
      return;
    }
    _clearValidation();
    setState(() {
      _failure = null;
      if (_focusSkills.contains(option.value)) {
        _focusSkills.remove(option.value);
        return;
      }
      _focusSkills.add(option.value);
    });
  }

  bool get _isValid {
    return _learningPurpose != null &&
        _focusSkills.isNotEmpty &&
        _focusSkills.length <= GoalSurveyOptionCatalog.maxFocusSkills &&
        _preferredEnvironment != null &&
        _previousExperience != null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_submissionAccepted) {
      widget.onSetupStatusRefreshRequested();
      return;
    }
    if (!_isValid) {
      _showValidation(context.l10n.requiredField);
      return;
    }
    setState(() {
      _failure = null;
      _isSubmitting = true;
    });
    final result = await widget.repository.submitGoalSurvey(
      GoalSurveySubmission(
        learningGoal: _learningPurpose!,
        otherGoalText:
            _learningPurpose == LearningGoal.general &&
                _otherGoal.text.trim().isNotEmpty
            ? _otherGoal.text.trim()
            : null,
        focusSkills: List<FocusSkill>.unmodifiable(_focusSkills),
        dailyStudyMinutes: _dailyStudyMinutes,
        preferredEnvironment: _preferredEnvironment!,
        previousExperience: _previousExperience!,
      ),
    );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        _submissionAccepted = true;
        setState(() {
          _isSubmitting = false;
          _failure = null;
        });
        widget.onSetupStatusRefreshRequested();
      },
      onFailure: (failure) {
        setState(() {
          _isSubmitting = false;
          _failure = failure;
          if (failure.cause == OnboardingFailure.goalLocked) {
            _submissionAccepted = true;
          }
        });
        if (failure.cause == OnboardingFailure.goalLocked ||
            failure.cause == OnboardingFailure.goalRequired) {
          widget.onSetupStatusRefreshRequested();
        }
      },
    );
  }
}

final class _OptionGroup<T> extends StatelessWidget {
  const _OptionGroup({
    required this.groupKey,
    required this.title,
    required this.options,
    required this.selectedValues,
    required this.enabled,
    required this.onSelected,
  });

  final String groupKey;
  final String title;
  final List<GoalSurveyOption<T>> options;
  final Set<T> selectedValues;
  final bool enabled;
  final ValueChanged<GoalSurveyOption<T>> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.space2),
        for (final option in options) ...<Widget>[
          _GoalSurveyOptionTile(
            key: Key('goalSurveyOption-$groupKey-${option.code}'),
            groupKey: groupKey,
            code: option.code,
            label: option.localizedLabel(context.l10n),
            selected: selectedValues.contains(option.value),
            enabled: enabled,
            onTap: () => onSelected(option),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
      ],
    );
  }
}

final class _DailyMinutesGroup extends StatelessWidget {
  const _DailyMinutesGroup({
    required this.selectedMinutes,
    required this.enabled,
    required this.onSelected,
  });

  final int? selectedMinutes;
  final bool enabled;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.goalDailyMinutesLabel,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.space2),
        for (final minutes in GoalSurveyOptionCatalog.dailyStudyMinutes) ...[
          _GoalSurveyOptionTile(
            key: Key('goalSurveyOption-dailyStudyMinutes-$minutes'),
            groupKey: 'dailyStudyMinutes',
            code: minutes.toString(),
            label: l10n.goalSurveyDailyMinutesOption(minutes),
            selected: selectedMinutes == minutes,
            enabled: enabled,
            onTap: () => onSelected(minutes),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
      ],
    );
  }
}

final class _GoalSurveyOptionTile extends StatelessWidget {
  const _GoalSurveyOptionTile({
    required this.groupKey,
    required this.code,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
    super.key,
  });
  final String groupKey, code, label;
  final bool selected, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NexLingoSelectionOption(
    label: label,
    selected: selected,
    multiple: groupKey == 'focusSkills',
    indicatorKey: Key(
      'goalSurvey${selected ? 'Selected' : 'Unselected'}-$groupKey-$code',
    ),
    onTap: enabled ? onTap : null,
  );
}

extension<T> on GoalSurveyOption<T> {
  String localizedLabel(AppLocalizations l10n) {
    return switch (labelKey) {
      GoalSurveyOptionLabelKey.learningPurposeDailyCommunication =>
        l10n.goalSurveyLearningPurposeDailyCommunication,
      GoalSurveyOptionLabelKey.learningPurposeCareer =>
        l10n.goalSurveyLearningPurposeCareer,
      GoalSurveyOptionLabelKey.learningPurposeTravel =>
        l10n.goalSurveyLearningPurposeTravel,
      GoalSurveyOptionLabelKey.learningPurposeStudyExam =>
        l10n.goalSurveyLearningPurposeStudyExam,
      GoalSurveyOptionLabelKey.learningPurposeSelfImprovement =>
        l10n.goalSurveyLearningPurposeSelfImprovement,
      GoalSurveyOptionLabelKey.focusSkillSpeaking =>
        l10n.goalSurveyFocusSkillSpeaking,
      GoalSurveyOptionLabelKey.focusSkillListening =>
        l10n.goalSurveyFocusSkillListening,
      GoalSurveyOptionLabelKey.focusSkillPronunciation =>
        l10n.goalSurveyFocusSkillPronunciation,
      GoalSurveyOptionLabelKey.focusSkillVocabulary =>
        l10n.goalSurveyFocusSkillVocabulary,
      GoalSurveyOptionLabelKey.focusSkillGrammar =>
        l10n.goalSurveyFocusSkillGrammar,
      GoalSurveyOptionLabelKey.focusSkillReading =>
        l10n.goalSurveyFocusSkillReading,
      GoalSurveyOptionLabelKey.preferredEnvironmentMobile =>
        l10n.goalSurveyPreferredEnvironmentMobile,
      GoalSurveyOptionLabelKey.preferredEnvironmentGuided =>
        l10n.goalSurveyPreferredEnvironmentGuided,
      GoalSurveyOptionLabelKey.preferredEnvironmentPracticeFirst =>
        l10n.goalSurveyPreferredEnvironmentPracticeFirst,
      GoalSurveyOptionLabelKey.preferredEnvironmentBalanced =>
        l10n.goalSurveyPreferredEnvironmentBalanced,
      GoalSurveyOptionLabelKey.previousExperienceBeginner =>
        l10n.goalSurveyPreviousExperienceBeginner,
      GoalSurveyOptionLabelKey.previousExperienceBasic =>
        l10n.goalSurveyPreviousExperienceBasic,
      GoalSurveyOptionLabelKey.previousExperienceIntermediate =>
        l10n.goalSurveyPreviousExperienceIntermediate,
      GoalSurveyOptionLabelKey.previousExperienceReturning =>
        l10n.goalSurveyPreviousExperienceReturning,
    };
  }
}
