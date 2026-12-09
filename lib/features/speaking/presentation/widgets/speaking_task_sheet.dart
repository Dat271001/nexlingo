import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/entities/speaking_feedback.dart';
import 'speaking_chat_primitives.dart';
import 'speaking_session_cards.dart';

final class SpeakingTaskSheet extends StatelessWidget {
  const SpeakingTaskSheet({required this.scenario, super.key});
  final SpeakingScenario scenario;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    final role = scenario.aiRoleName?.trim();
    final description = scenario.contextDescription?.trim();
    final goal = scenario.goalDescription?.trim();
    final goals = goal == null ? const <String>[] : _splitGoals(goal);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        key: const Key('speakingTaskSheet'),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space5,
                0,
                AppSpacing.space3,
                AppSpacing.space3,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: AppMetrics.iconSmall,
                    color: colors.primary,
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(
                      l.speakingTaskTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  IconButton(
                    key: const Key('speakingTaskClose'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: AppMetrics.iconSmall,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space5,
                  AppSpacing.space4,
                  AppSpacing.space5,
                  AppSpacing.space6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      speakingScenarioTitle(context, scenario),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (role?.isNotEmpty == true) ...[
                      const SizedBox(height: AppSpacing.space4),
                      Row(
                        children: [
                          SpeakingAvatar(
                            ai: true,
                            url: scenario.aiRoleAvatarUrl,
                          ),
                          const SizedBox(width: AppSpacing.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.scenarioRole,
                                  style: theme.textTheme.labelSmall,
                                ),
                                const SizedBox(height: AppSpacing.space1),
                                Text(role!, style: theme.textTheme.titleSmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (description?.isNotEmpty == true) ...[
                      const SizedBox(height: AppSpacing.space5),
                      _TaskSectionTitle(
                        icon: Icons.forum_outlined,
                        title: l.scenarioSituation,
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(description!, style: theme.textTheme.bodyMedium),
                    ],
                    if (goals.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space5),
                      DecoratedBox(
                        key: const Key('speakingTaskGoal'),
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(
                            colors.primary.withValues(alpha: .05),
                            colors.surface,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.large),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: .14),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.space4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _TaskSectionTitle(
                                icon: Icons.flag_outlined,
                                title: l.scenarioGoals,
                              ),
                              const SizedBox(height: AppSpacing.space2),
                              for (var index = 0; index < goals.length; index++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index == goals.length - 1
                                        ? 0
                                        : AppSpacing.space2,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: AppMetrics.iconSmall,
                                        color: colors.primary,
                                      ),
                                      const SizedBox(width: AppSpacing.space2),
                                      Expanded(
                                        child: Text(
                                          goals[index],
                                          key: ValueKey(
                                            'speakingTaskGoalItem-$index',
                                          ),
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.onSurface,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<String> _splitGoals(String value) => value
    .split(RegExp(r'\s*;\s*|\r?\n'))
    .map((item) => item.trim())
    .where((item) => item.isNotEmpty)
    .toList(growable: false);

final class _TaskSectionTitle extends StatelessWidget {
  const _TaskSectionTitle({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Row(
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: AppMetrics.iconSmall,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.space2),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
      ],
    ),
  );
}
