import 'package:flutter/material.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/goal_survey_option_catalog.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class GoalSurveyView extends StatefulWidget {
  const GoalSurveyView({
    required this.repository,
    required this.onSetupStatusRefreshRequested,
    super.key,
  });

  final GoalSurveyRepository repository;
  final VoidCallback onSetupStatusRefreshRequested;

  @override
  State<GoalSurveyView> createState() => GoalSurveyViewState();
}

final class GoalSurveyViewState extends State<GoalSurveyView> {
  int _questionIndex = -1;
  LearningGoal? _learningPurpose;
  final Set<FocusSkill> _focusSkills = <FocusSkill>{};
  String? _preferredEnvironment;
  String? _previousExperience;
  int? _dailyStudyMinutes;
  bool _wasSubmitted = false;
  bool _isSubmitting = false;
  bool _submissionAccepted = false;
  bool _showFocusSkillsMaxError = false;
  AppFailure? _failure;

  bool goBack() {
    if (_isSubmitting) return true;
    if (_submissionAccepted || _questionIndex < 0) return false;
    setState(() {
      _questionIndex--;
      _wasSubmitted = false;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_questionIndex < 0 || _submissionAccepted) {
      return SetupStage(
        key: const Key('goalSurveyView'),
        header: const OnboardingStepHeader(step: 1),
        footer: NexLingoPrimaryButton(
          buttonKey: Key(
            _submissionAccepted
                ? 'goalSurveySubmitButton'
                : 'onboardingGetStarted',
          ),
          label: _submissionAccepted
              ? l10n.onboardingRecoveryCheckAgain
              : l10n.setupGetStarted,
          icon: Icons.arrow_forward,
          onPressed: _submissionAccepted
              ? _submit
              : () => setState(() => _questionIndex = 0),
        ),
        child: NexLingoLayeredContent(
          brandedHeader: true,
          header: SetupHero(
            title: _submissionAccepted
                ? l10n.setupGoalsSaved
                : l10n.setupWelcomeTitle,
            subtitle: _submissionAccepted
                ? l10n.setupGoalsSavedBody
                : l10n.setupWelcomeBody,
            mascot: _submissionAccepted
                ? NexLingoMascotState.success
                : NexLingoMascotState.greeting,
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
                  child: Row(
                    children: [
                      Icon(item.$1),
                      const SizedBox(width: AppSpacing.space3),
                      Expanded(child: Text(item.$2)),
                    ],
                  ),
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
        enabled: !_isSubmitting,
        errorText: _singleSelectionRequiredError(_learningPurpose),
        onSelected: (option) => setState(() {
          _learningPurpose = option.value;
          _failure = null;
        }),
      ),
      _OptionGroup<FocusSkill>(
        groupKey: 'focusSkills',
        title: l10n.goalFocusSkillsLabel,
        options: GoalSurveyOptionCatalog.focusSkills,
        selectedValues: _focusSkills,
        enabled: !_isSubmitting,
        errorText: _focusSkillsError(l10n),
        onSelected: _toggleFocusSkill,
      ),
      _OptionGroup<String>(
        groupKey: 'preferredEnvironment',
        title: l10n.goalEnvironmentLabel,
        options: GoalSurveyOptionCatalog.preferredEnvironments,
        selectedValues: _preferredEnvironment == null
            ? const {}
            : {_preferredEnvironment!},
        enabled: !_isSubmitting,
        errorText: _singleSelectionRequiredError(_preferredEnvironment),
        onSelected: (option) => setState(() {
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
        enabled: !_isSubmitting,
        errorText: _singleSelectionRequiredError(_previousExperience),
        onSelected: (option) => setState(() {
          _previousExperience = option.value;
          _failure = null;
        }),
      ),
      _DailyMinutesGroup(
        selectedMinutes: _dailyStudyMinutes,
        enabled: !_isSubmitting,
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
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: _isSubmitting
                ? null
                : () => setState(() {
                    _questionIndex--;
                    _wasSubmitted = false;
                  }),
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
              loading: _isSubmitting,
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
            LinearProgressIndicator(
              value: (_questionIndex + 1) / groups.length,
              semanticsLabel: l10n.setupStepProgress(
                _questionIndex + 1,
                groups.length,
                l10n.onboardingGoalTitle,
              ),
            ),
            const SizedBox(height: AppSpacing.space6),
            if (_questionIndex == groups.length - 1) ...[
              Text(
                l10n.setupOptional,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
            groups[_questionIndex],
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
    if (_isSubmitting) return;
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
      setState(() => _wasSubmitted = true);
      return;
    }
    if (_questionIndex == 4) {
      _submit();
    } else {
      setState(() {
        _questionIndex++;
        _wasSubmitted = false;
      });
    }
  }

  String? _singleSelectionRequiredError(Object? value) {
    if (!_wasSubmitted || value != null) return null;
    return context.l10n.requiredField;
  }

  String? _focusSkillsError(AppLocalizations l10n) {
    if (_showFocusSkillsMaxError) {
      return l10n.goalFocusSkillsMaxError(
        GoalSurveyOptionCatalog.maxFocusSkills,
      );
    }
    if (!_wasSubmitted || _focusSkills.isNotEmpty) return null;
    return l10n.requiredField;
  }

  void _toggleFocusSkill(GoalSurveyOption<FocusSkill> option) {
    setState(() {
      _failure = null;
      if (_focusSkills.contains(option.value)) {
        _focusSkills.remove(option.value);
        _showFocusSkillsMaxError = false;
        return;
      }
      if (_focusSkills.length >= GoalSurveyOptionCatalog.maxFocusSkills) {
        _showFocusSkillsMaxError = true;
        return;
      }
      _focusSkills.add(option.value);
      _showFocusSkillsMaxError = false;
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
    if (_isSubmitting) return;
    if (_submissionAccepted) {
      widget.onSetupStatusRefreshRequested();
      return;
    }
    setState(() {
      _wasSubmitted = true;
      _failure = null;
      _showFocusSkillsMaxError =
          _focusSkills.length > GoalSurveyOptionCatalog.maxFocusSkills;
    });
    if (!_isValid) return;

    setState(() => _isSubmitting = true);
    final result = await widget.repository.submitGoalSurvey(
      GoalSurveySubmission(
        learningGoal: _learningPurpose!,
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
    this.errorText,
  });

  final String groupKey;
  final String title;
  final List<GoalSurveyOption<T>> options;
  final Set<T> selectedValues;
  final bool enabled;
  final ValueChanged<GoalSurveyOption<T>> onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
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
        if (error != null) _ValidationText(error),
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

final class _ValidationText extends StatelessWidget {
  const _ValidationText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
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
