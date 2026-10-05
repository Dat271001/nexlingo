import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../bloc/speaking_session_cubit.dart';
import 'speaking_chat_primitives.dart';

String speakingScenarioTitle(BuildContext context, SpeakingScenario? value) =>
    (Localizations.localeOf(context).languageCode == 'vi'
        ? value?.titleVi ?? value?.titleEn
        : value?.titleEn ?? value?.titleVi) ??
    context.l10n.speakingTitle;

final class SpeakingSessionCard extends StatelessWidget {
  const SpeakingSessionCard({
    required this.session,
    required this.scenario,
    required this.onPressed,
    this.loading = false,
    super.key,
  });
  final SpeakingResumeCandidate session;
  final SpeakingScenario? scenario;
  final VoidCallback? onPressed;
  final bool loading;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            speakingScenarioTitle(context, scenario),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (scenario?.cefrLevel case final level?) Text(level),
          Text(context.l10n.speakingTurnCount(session.studentTurnCount)),
          const SizedBox(height: AppSpacing.space3),
          NexLingoPrimaryButton(
            buttonKey: const Key('speakingResume'),
            label: context.l10n.speakingResume,
            icon: Icons.restore,
            loading: loading,
            onPressed: onPressed,
          ),
        ],
      ),
    ),
  );
}

final class SpeakingScenarioCard extends StatelessWidget {
  const SpeakingScenarioCard({
    required this.scenario,
    required this.onPressed,
    this.loading = false,
    super.key,
  });
  final SpeakingScenario scenario;
  final VoidCallback? onPressed;
  final bool loading;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: InkWell(
        key: ValueKey('speakingScenario-${scenario.id}'),
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Row(
            children: [
              SpeakingAvatar(ai: true, url: scenario.aiRoleAvatarUrl),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      speakingScenarioTitle(context, scenario),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (scenario.cefrLevel case final level?)
                      Text(level, style: Theme.of(context).textTheme.bodySmall),
                    if (scenario.contextDescription case final description?)
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              loading
                  ? const SizedBox.square(
                      dimension: AppSpacing.space5,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    ),
  );
}

enum SpeakingConflictAction { resume, started }

typedef SpeakingConflictChoice = ({
  SpeakingConflictAction action,
  int sessionId,
});

final class SpeakingConflictSheet extends StatefulWidget {
  const SpeakingConflictSheet({
    required this.cubit,
    required this.current,
    required this.scenarios,
    required this.nextScenarioId,
    super.key,
  });
  final SpeakingSessionCubit cubit;
  final SpeakingResumeCandidate current;
  final List<SpeakingScenario> scenarios;
  final int nextScenarioId;
  @override
  State<SpeakingConflictSheet> createState() => _SpeakingConflictSheetState();
}

final class _SpeakingConflictSheetState extends State<SpeakingConflictSheet> {
  bool _chosen = false;

  void _choose(SpeakingConflictAction? action, [int? sessionId]) {
    if (_chosen || !mounted) return;
    _chosen = true;
    Navigator.pop(
      context,
      action == null
          ? null
          : (action: action, sessionId: sessionId ?? widget.current.sessionId),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
    bloc: widget.cubit,
    builder: (context, state) {
      final active = state.resumeCandidate ?? widget.current;
      final matches = widget.scenarios.where((s) => s.id == active.scenarioId);
      final scenario = matches.isEmpty ? null : matches.first;
      return PopScope(
        canPop: !state.switching,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.speakingUnfinishedTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(context.l10n.speakingUnfinishedMessage),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  speakingScenarioTitle(context, scenario),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (scenario?.cefrLevel case final level?) Text(level),
                Text(context.l10n.speakingTurnCount(active.studentTurnCount)),
                if (state.failure != null)
                  AppErrorFeedback(
                    message: context.l10n.speakingSwitchFailed,
                    errorIdentity: state.failure,
                  ),
                const SizedBox(height: AppSpacing.space5),
                NexLingoPrimaryButton(
                  buttonKey: const Key('speakingConflictResume'),
                  label: context.l10n.speakingResume,
                  icon: Icons.restore,
                  onPressed: state.switching || state.activeLoading
                      ? null
                      : () => _choose(
                          SpeakingConflictAction.resume,
                          active.sessionId,
                        ),
                ),
                const SizedBox(height: AppSpacing.space2),
                OutlinedButton.icon(
                  key: const Key('speakingEndAndStart'),
                  onPressed:
                      state.switching ||
                          state.activeLoading ||
                          !active.canEvaluateAndEndSession
                      ? null
                      : () async {
                          final started = await widget.cubit.endAndStartNew(
                            widget.nextScenarioId,
                            active.sessionId,
                          );
                          if (started && context.mounted) {
                            _choose(SpeakingConflictAction.started);
                          }
                        },
                  icon: state.switching
                      ? const SizedBox.square(
                          dimension: AppSpacing.space5,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.swap_horiz),
                  label: Text(context.l10n.speakingEndAndStart),
                ),
                TextButton(
                  key: const Key('speakingConflictCancel'),
                  onPressed: state.switching ? null : () => _choose(null),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  child: Text(context.l10n.speakingDismiss),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
