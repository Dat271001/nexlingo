import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../bloc/speaking_session_cubit.dart';
import 'speaking_chat_primitives.dart';
import 'speaking_error_feedback.dart';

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
    this.actionKey = const Key('speakingResume'),
    this.loading = false,
    super.key,
  });
  final SpeakingResumeCandidate session;
  final Key actionKey;
  final SpeakingScenario? scenario;
  final VoidCallback? onPressed;
  final bool loading;
  @override
  Widget build(BuildContext context) => SpeakingScenarioCard(
    scenario: scenario,
    ongoing: true,
    actionKey: actionKey,
    metadata: _sessionMetadata(context),
    loading: loading,
    onPressed: loading ? null : onPressed,
  );

  String _sessionMetadata(BuildContext context) {
    final date = DateTime.tryParse(session.startedAt ?? '')?.toLocal();
    final count = context.l10n.speakingTurnCount(session.studentTurnCount);
    if (date == null) return '#${session.sessionId} · $count';
    final l = MaterialLocalizations.of(context);
    return '${l.formatCompactDate(date)} '
        '${l.formatTimeOfDay(TimeOfDay.fromDateTime(date))} · $count';
  }
}

final class SpeakingScenarioCard extends StatelessWidget {
  const SpeakingScenarioCard({
    required this.scenario,
    required this.onPressed,
    this.loading = false,
    this.ongoing = false,
    this.actionKey,
    this.metadata,
    super.key,
  });
  final SpeakingScenario? scenario;
  final VoidCallback? onPressed;
  final bool loading;
  final bool ongoing;
  final Key? actionKey;
  final String? metadata;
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
        key: actionKey ?? ValueKey('speakingScenario-${scenario?.id}'),
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Row(
            children: [
              SpeakingAvatar(ai: true, url: scenario?.aiRoleAvatarUrl),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (scenario?.cefrLevel case final level?)
                          Text(
                            level,
                            style: Theme.of(context).textTheme.labelSmall,
                          )
                        else
                          const SizedBox.shrink(),
                        if (ongoing)
                          Flexible(
                            child: Container(
                              key: ValueKey('speakingOngoing-${scenario?.id}'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space2,
                                vertical: AppSpacing.space1,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.small,
                                ),
                              ),
                              child: Text(
                                context.l10n.scenarioOngoing,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      speakingScenarioTitle(context, scenario),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (scenario?.contextDescription case final description?)
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (metadata case final value?)
                      Text(value, style: Theme.of(context).textTheme.bodySmall),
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

enum SpeakingConflictAction { started, resume }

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
    this.resumeNotice,
    super.key,
  });
  final SpeakingSessionCubit cubit;
  final SpeakingResumeCandidate current;
  final List<SpeakingScenario> scenarios;
  final int nextScenarioId;
  final String? resumeNotice;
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
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(context.l10n.speakingUnfinishedMessage),
                if (widget.resumeNotice case final notice?) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Text(notice),
                ],
                const SizedBox(height: AppSpacing.space4),
                Text(
                  speakingScenarioTitle(context, scenario),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (scenario?.cefrLevel case final level?) Text(level),
                Text(context.l10n.speakingTurnCount(active.studentTurnCount)),
                if (state.failure != null)
                  SpeakingErrorFeedback(
                    message: context.l10n.speakingSwitchFailed,
                    errorIdentity: state.failure,
                  ),
                const SizedBox(height: AppSpacing.space5),
                FilledButton.icon(
                  key: const Key('speakingConflictResume'),
                  onPressed: state.switching || state.activeLoading
                      ? null
                      : () => _choose(
                          SpeakingConflictAction.resume,
                          active.sessionId,
                        ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(context.l10n.speakingResume),
                ),
                const SizedBox(height: AppSpacing.space2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextButton(
                        key: const Key('speakingConflictCancel'),
                        onPressed: state.switching ? null : () => _choose(null),
                        child: Text(context.l10n.speakingDismiss),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        key: const Key('speakingEndAndStart'),
                        onPressed:
                            state.switching ||
                                state.activeLoading ||
                                !active.canEvaluateAndEndSession
                            ? null
                            : () async {
                                final started = await widget.cubit
                                    .endAndStartNew(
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
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.swap_horiz),
                        label: Text(context.l10n.speakingEndAndStart),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
