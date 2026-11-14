import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_roadmap_layout.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_stage_title.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/setup_metric_card.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.milestone,
    required this.initiallyExpanded,
  });
  final OnboardingMilestone milestone;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
      side: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      shape: border,
      collapsedShape: border,
      backgroundColor: theme.colorScheme.surface,
      collapsedBackgroundColor: theme.colorScheme.surface,
      tilePadding: const EdgeInsets.all(AppSpacing.space4),
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        0,
        AppSpacing.space4,
        AppSpacing.space4,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            roadmapStageTitle(l10n, milestone.weekNumber, milestone.title),
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
      subtitle: milestone.modules.isEmpty
          ? null
          : Text(l10n.setupModuleCount(milestone.modules.length)),
      children: [
        if (milestone.description?.trim().isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space3),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                milestone.description!,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
        for (final module in milestone.modules)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(switch (module.type?.toUpperCase()) {
                  'VOCABULARY' => Icons.menu_book_outlined,
                  'PRONUNCIATION' => Icons.mic_none,
                  'LISTENING' => Icons.headphones_outlined,
                  _ => Icons.school_outlined,
                }, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title?.trim().isNotEmpty == true
                            ? module.title!
                            : l10n.setupLearningContent,
                        style: theme.textTheme.bodyLarge,
                      ),
                      Wrap(
                        spacing: AppSpacing.space3,
                        children: [
                          if (module.cefrLevel?.trim().isNotEmpty ?? false)
                            Text(
                              module.cefrLevel!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          if (module.itemCount case final count?
                              when count >= 0)
                            Text(
                              l10n.setupItemCount(count),
                              style: theme.textTheme.bodyMedium,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final class OnboardingSettingsView extends StatefulWidget {
  const OnboardingSettingsView({
    required this.repository,
    required this.onSaved,
    this.initialDailyGoalXp,
    this.initialDailyGoalOptions,
    this.initialRoadmap,
    this.isRefreshing = false,
    super.key,
  });
  final OnboardingRepository repository;
  final VoidCallback onSaved;
  final int? initialDailyGoalXp;
  final List<int>? initialDailyGoalOptions;
  final OnboardingRoadmap? initialRoadmap;
  final bool isRefreshing;

  @override
  State<OnboardingSettingsView> createState() => OnboardingSettingsViewState();
}

final class OnboardingSettingsViewState extends State<OnboardingSettingsView> {
  List<int> _goals = const [];
  int? _goal, _savedGoal;
  bool _loadingGoals = false;
  bool _goalsFailed = false;
  TimeOfDay? _reminder;
  OnboardingRoadmap? _roadmap;
  bool _reviewed = false;
  bool _loading = false;
  bool _loadFailed = false;
  bool _saving = false;
  bool _saveFailed = false;
  bool _saved = false;

  // Settings is forward-only, including system Back from the daily goal form.
  bool goBack() => true;

  @override
  void initState() {
    super.initState();
    _goal = _savedGoal = widget.initialDailyGoalXp;
    _goals = widget.initialDailyGoalOptions ?? const [];
    if (widget.initialDailyGoalOptions == null || _goals.isEmpty) {
      unawaited(_loadGoalOptions());
    }
    _roadmap = widget.initialRoadmap;
    if (_roadmap == null) _loadRoadmap();
  }

  Future<void> _loadGoalOptions({bool reselect = false}) async {
    if (_loadingGoals) return;
    setState(() {
      _loadingGoals = true;
      _goalsFailed = false;
    });
    final result = await widget.repository.getStatus();
    if (!mounted) return;
    setState(() {
      _loadingGoals = false;
      _goalsFailed = result.isFailure;
      if (result.dataOrNull case final status?) {
        _goals = status.dailyGoalOptions;
        _savedGoal = status.dailyGoalXp ?? _savedGoal;
        _goal = reselect ? null : _goal ?? _savedGoal;
      } else if (reselect) {
        _goal = null;
      }
    });
    if (result.isFailure) {
      AppNotification.showError(
        message: context.l10n.onboardingRecoveryNetworkBody,
      );
    }
  }

  Future<void> _loadRoadmap() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    final result = await widget.repository.getRoadmap();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _loadFailed = !result.isSuccess;
      _roadmap = result.dataOrNull;
    });
    if (_requiresStatusRefresh(result.failureOrNull?.cause)) widget.onSaved();
  }

  Future<void> _save() async {
    if (_saving ||
        widget.isRefreshing ||
        _roadmap == null ||
        _loading ||
        _loadingGoals ||
        _goal == null ||
        (!_goals.contains(_goal) && _goal != _savedGoal)) {
      return;
    }
    if (_saved) {
      widget.onSaved();
      return;
    }
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final reminder = _reminder;
    final result = await widget.repository.saveSettings(
      OnboardingSettingsSubmission(
        dailyGoalXp: _goal!,
        reminderTime: reminder == null
            ? null
            : '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}:00',
      ),
    );
    if (!mounted) return;
    if (result.failureOrNull?.cause == OnboardingFailure.invalidPayload) {
      setState(() {
        _saving = false;
        _saveFailed = false;
      });
      await _loadGoalOptions(reselect: true);
      if (!mounted) return;
      AppNotification.showWarning(
        message: context.l10n.dailyGoalOptionsChanged,
      );
      return;
    }
    setState(() {
      _saving = false;
      _saveFailed = !result.isSuccess;
      _saved = result.isSuccess;
    });
    if (_saved || _requiresStatusRefresh(result.failureOrNull?.cause)) {
      widget.onSaved();
    }
  }

  bool _requiresStatusRefresh(Object? cause) => const {
    OnboardingFailure.roadmapGenerating,
    OnboardingFailure.roadmapFailed,
    OnboardingFailure.incompleteTest,
    OnboardingFailure.goalRequired,
  }.contains(cause);

  Future<void> _pickReminder() async {
    final value = await showTimePicker(
      context: context,
      initialTime: _reminder ?? TimeOfDay.now(),
    );
    if (!mounted || value == null) return;
    setState(() => _reminder = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final roadmap = _roadmap;
    if (!_reviewed) {
      return OnboardingRoadmapLayout(
        key: const Key('onboardingSettingsView'),
        onContinue: _roadmap == null || _loading
            ? null
            : () => setState(() => _reviewed = true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_loading)
              const OnboardingRoadmapSkeleton(key: Key('roadmapLoading'))
            else if (_loadFailed || roadmap == null || !roadmap.hasSummary)
              NexLingoNotice(
                tone: _loadFailed
                    ? NexLingoNoticeTone.error
                    : NexLingoNoticeTone.information,
                message: _loadFailed
                    ? l10n.onboardingRoadmapLoadError
                    : l10n.onboardingRoadmapEmpty,
                action: TextButton.icon(
                  key: const Key('roadmapRetry'),
                  onPressed: _loadRoadmap,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.onboardingRetry),
                ),
              )
            else ...[
              SetupMetricGrid(
                children: [
                  if (roadmap.cefrLevel?.trim().isNotEmpty ?? false)
                    SetupMetricCard(
                      label: l10n.setupStartingLevel,
                      value: roadmap.cefrLevel!,
                      icon: Icons.flag_outlined,
                    ),
                  if ((roadmap.totalWeeks ?? 0) > 0)
                    SetupMetricCard(
                      label: l10n.setupPlanDuration,
                      value: l10n.onboardingRoadmapWeeks(roadmap.totalWeeks!),
                      icon: Icons.calendar_month_outlined,
                    ),
                ],
              ),
              if (roadmap.milestones.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space6),
                Text(l10n.setupPlanDetails, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.space3),
                for (var i = 0; i < roadmap.milestones.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                    child: _MilestoneTile(
                      milestone: roadmap.milestones[i],
                      initiallyExpanded: i == 0,
                    ),
                  ),
              ],
            ],
          ],
        ),
      );
    }
    final options = [
      if (_savedGoal != null && !_goals.contains(_savedGoal)) _savedGoal!,
      ..._goals,
    ];
    return SetupStage(
      key: const Key('onboardingSettingsView'),
      scrollKey: const Key('onboardingDailyGoalScroll'),
      header: const OnboardingStepHeader(step: 4),
      footer: NexLingoPrimaryButton(
        buttonKey: const Key('settingsSubmitButton'),
        label: l10n.continueToNext,
        icon: Icons.arrow_forward,
        loading: _saving || widget.isRefreshing,
        onPressed: _loadingGoals || _goal == null ? null : _save,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.setupDailyTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.space2),
            Text(l10n.setupDailyBody, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.space5),
            if (_loadingGoals && _goals.isEmpty)
              const NexLingoSkeleton(rows: 3),
            if (_goalsFailed || (!_loadingGoals && options.isEmpty))
              TextButton.icon(
                onPressed: _loadGoalOptions,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.onboardingRetry),
              ),
            for (final goal in options) ...[
              NexLingoSelectionOption(
                key: Key('dailyGoalChip-$goal'),
                label: l10n.dailyGoalXpOption(goal),
                selected: _goal == goal,
                onTap: _saving || _saved || widget.isRefreshing
                    ? null
                    : () => setState(() => _goal = goal),
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            ListTile(
              key: const Key('onboardingReminder'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_none),
              title: Text(l10n.onboardingReminder),
              subtitle: Text(
                _reminder?.format(context) ?? l10n.onboardingReminderOff,
              ),
              onTap: _saving || _saved || widget.isRefreshing
                  ? null
                  : _pickReminder,
              trailing: _reminder == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      onPressed: _saving || _saved || widget.isRefreshing
                          ? null
                          : () => setState(() => _reminder = null),
                      icon: const Icon(Icons.close),
                    ),
            ),
            if (_saveFailed)
              AppErrorFeedback(message: l10n.onboardingRecoveryNetworkBody),
          ],
        ),
      ),
    );
  }
}
