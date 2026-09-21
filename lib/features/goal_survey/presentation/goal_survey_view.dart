import 'package:flutter/material.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/goal_survey_option_catalog.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

final class GoalSurveyView extends StatefulWidget {
  const GoalSurveyView({
    required this.repository,
    required this.onSetupStatusRefreshRequested,
    super.key,
  });

  final GoalSurveyRepository repository;
  final VoidCallback onSetupStatusRefreshRequested;

  @override
  State<GoalSurveyView> createState() => _GoalSurveyViewState();
}

final class _GoalSurveyViewState extends State<GoalSurveyView> {
  String? _learningPurpose;
  final Set<String> _focusSkills = <String>{};
  String? _preferredEnvironment;
  String? _previousExperience;
  int? _dailyStudyMinutes;
  bool _wasSubmitted = false;
  bool _isSubmitting = false;
  bool _showFocusSkillsMaxError = false;
  AppFailure? _failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SurfaceCard(
      key: const Key('goalSurveyView'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _GoalSurveyHeader(
            icon: Icons.flag_rounded,
            title: l10n.onboardingGoalTitle,
            subtitle: l10n.onboardingGoalDescription,
          ),
          const SizedBox(height: AppSpacing.space5),
          _OptionGroup(
            groupKey: 'learningPurpose',
            title: l10n.goalLearningPurposeLabel,
            options: GoalSurveyOptionCatalog.learningPurposes,
            selectedCodes: _learningPurpose == null
                ? const <String>{}
                : <String>{_learningPurpose!},
            enabled: !_isSubmitting,
            errorText: _singleSelectionRequiredError(_learningPurpose),
            onSelected: (option) {
              setState(() {
                _learningPurpose = option.code;
                _failure = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.space4),
          _OptionGroup(
            groupKey: 'focusSkills',
            title: l10n.goalFocusSkillsLabel,
            options: GoalSurveyOptionCatalog.focusSkills,
            selectedCodes: _focusSkills,
            enabled: !_isSubmitting,
            errorText: _focusSkillsError(l10n),
            onSelected: _toggleFocusSkill,
          ),
          const SizedBox(height: AppSpacing.space4),
          _OptionGroup(
            groupKey: 'preferredEnvironment',
            title: l10n.goalEnvironmentLabel,
            options: GoalSurveyOptionCatalog.preferredEnvironments,
            selectedCodes: _preferredEnvironment == null
                ? const <String>{}
                : <String>{_preferredEnvironment!},
            enabled: !_isSubmitting,
            errorText: _singleSelectionRequiredError(_preferredEnvironment),
            onSelected: (option) {
              setState(() {
                _preferredEnvironment = option.code;
                _failure = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.space4),
          _OptionGroup(
            groupKey: 'previousExperience',
            title: l10n.goalExperienceLabel,
            options: GoalSurveyOptionCatalog.previousExperiences,
            selectedCodes: _previousExperience == null
                ? const <String>{}
                : <String>{_previousExperience!},
            enabled: !_isSubmitting,
            errorText: _singleSelectionRequiredError(_previousExperience),
            onSelected: (option) {
              setState(() {
                _previousExperience = option.code;
                _failure = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.space4),
          _DailyMinutesGroup(
            selectedMinutes: _dailyStudyMinutes,
            enabled: !_isSubmitting,
            onSelected: (minutes) {
              setState(() {
                _dailyStudyMinutes = _dailyStudyMinutes == minutes
                    ? null
                    : minutes;
                _failure = null;
              });
            },
          ),
          if (_failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            _FailureBanner(message: _failure!.message),
          ],
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('goalSurveySubmitButton'),
            onPressed: _isSubmitting ? null : _submit,
            icon: _isSubmitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _isSubmitting ? l10n.placementSubmitting : l10n.goalSurveySubmit,
            ),
          ),
        ],
      ),
    );
  }

  String? _singleSelectionRequiredError(String? value) {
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

  void _toggleFocusSkill(GoalSurveyOption option) {
    setState(() {
      _failure = null;
      if (_focusSkills.contains(option.code)) {
        _focusSkills.remove(option.code);
        _showFocusSkillsMaxError = false;
        return;
      }
      if (_focusSkills.length >= GoalSurveyOptionCatalog.maxFocusSkills) {
        _showFocusSkillsMaxError = true;
        return;
      }
      _focusSkills.add(option.code);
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
        learningPurpose: _learningPurpose!,
        focusSkills: List<String>.unmodifiable(_focusSkills),
        dailyStudyMinutes: _dailyStudyMinutes,
        preferredEnvironment: _preferredEnvironment!,
        previousExperience: _previousExperience!,
      ),
    );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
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
        });
      },
    );
  }
}

final class _OptionGroup extends StatelessWidget {
  const _OptionGroup({
    required this.groupKey,
    required this.title,
    required this.options,
    required this.selectedCodes,
    required this.enabled,
    required this.onSelected,
    this.errorText,
  });

  final String groupKey;
  final String title;
  final List<GoalSurveyOption> options;
  final Set<String> selectedCodes;
  final bool enabled;
  final ValueChanged<GoalSurveyOption> onSelected;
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
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.space2),
        for (final option in options) ...<Widget>[
          _GoalSurveyOptionTile(
            key: Key('goalSurveyOption-$groupKey-${option.code}'),
            groupKey: groupKey,
            code: option.code,
            label: option.localizedLabel(context.l10n),
            selected: selectedCodes.contains(option.code),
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
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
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

  final String groupKey;
  final String code;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Ink(
            padding: const EdgeInsets.all(AppSpacing.space3),
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primaryContainer
                  : colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(
                color: selected ? theme.colorScheme.primary : colors.outline,
              ),
            ),
            child: Row(
              children: <Widget>[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 120),
                  child: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    key: selected
                        ? Key('goalSurveySelected-$groupKey-$code')
                        : Key('goalSurveyUnselected-$groupKey-$code'),
                    color: selected ? theme.colorScheme.primary : colors.muted,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.body,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _GoalSurveyHeader extends StatelessWidget {
  const _GoalSurveyHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          title,
          key: const Key('goalSurveyTitle'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: colors.title,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.muted,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

final class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: colors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink900.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: child,
      ),
    );
  }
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

final class _FailureBanner extends StatelessWidget {
  const _FailureBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        ),
      ),
    );
  }
}

extension on GoalSurveyOption {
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
      GoalSurveyOptionLabelKey.focusSkillWriting =>
        l10n.goalSurveyFocusSkillWriting,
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

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      (Theme.of(context).brightness == Brightness.dark
          ? AppColorScheme.dark()
          : AppColorScheme.light());
}
