import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import '../../domain/entities/speaking_feedback.dart';
import '../bloc/speaking_performance.dart';
import '../widgets/speaking_session_cards.dart';

/// Metadata preview only. The existing session owner handles Start/Continue.
final class SpeakingScenarioDetailPage extends StatefulWidget {
  const SpeakingScenarioDetailPage({
    required this.scenario,
    this.ongoing = false,
    this.onPrepare,
    super.key,
  });
  final SpeakingScenario? scenario;
  final bool ongoing;
  final Future<bool> Function()? onPrepare;

  @override
  State<SpeakingScenarioDetailPage> createState() =>
      _SpeakingScenarioDetailPageState();
}

final class _SpeakingScenarioDetailPageState
    extends State<SpeakingScenarioDetailPage> {
  bool _preparing = false;
  bool _completed = false;

  Future<void> _continue() async {
    if (_preparing || _completed) return;
    final performance = SpeakingPerformance('continue');
    setState(() => _preparing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) performance.mark('loading_rendered');
    });
    var ready = false;
    try {
      ready = await widget.onPrepare?.call() ?? true;
    } finally {
      if (mounted) {
        setState(() {
          _preparing = false;
          _completed = ready;
        });
      }
    }
    // The owner must render the accepted session before this preview disappears.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && ready) Navigator.of(context).pop(true);
    performance.mark(ready ? 'conversation_visible' : 'preparation_failed');
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_preparing,
    child: Scaffold(
      appBar: nexLingoAppBar(context, title: Text(context.l10n.scenarioDetail)),
      bottomNavigationBar: SpeakingScenarioFooter(
        child: TickerMode(
          enabled:
              (ModalRoute.of(context)?.isCurrent ?? true) &&
              !MediaQuery.disableAnimationsOf(context),
          child: NexLingoPrimaryButton(
            buttonKey: const Key('speakingDetailStart'),
            label: widget.ongoing
                ? context.l10n.speakingResume
                : context.l10n.speakingStart,
            icon: Icons.mic_none,
            loading: _preparing,
            loadingLabel: widget.ongoing
                ? context.l10n.speakingRestoring
                : context.l10n.speakingStarting,
            onPressed: _preparing || _completed ? null : _continue,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              key: const Key('speakingScenarioDetail'),
              padding: const EdgeInsets.all(AppSpacing.space5),
              children: [
                SpeakingScenarioDescription(scenario: widget.scenario),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Keeps the action outside the scrollable metadata, including on large text.
final class SpeakingScenarioFooter extends StatelessWidget {
  const SpeakingScenarioFooter({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(
        top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space5,
              vertical: AppSpacing.space3,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}

final class SpeakingScenarioDescription extends StatelessWidget {
  const SpeakingScenarioDescription({
    required this.scenario,
    this.behavior,
    this.hints = const [],
    super.key,
  });
  final SpeakingScenario? scenario;
  final String? behavior;
  final List<String> hints;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    final goals = (scenario?.goalDescription ?? '')
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final body = text.bodyMedium?.copyWith(height: 1.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          speakingScenarioTitle(context, scenario),
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.space4),
        Row(
          children: [
            if (scenario?.aiRoleAvatarUrl?.isNotEmpty == true)
              AppAvatar(url: scenario?.aiRoleAvatarUrl, size: 64)
            else
              const NexLingoMascot(size: 64, animate: false),
            const SizedBox(width: AppSpacing.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (scenario?.aiRoleName?.isNotEmpty == true) ...[
                    Text(
                      l.scenarioRole,
                      style: text.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(scenario!.aiRoleName!, style: text.titleMedium),
                  ],
                  if (scenario?.cefrLevel case final level?) ...[
                    const SizedBox(height: AppSpacing.space2),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space2,
                          vertical: AppSpacing.space1,
                        ),
                        child: Text(
                          '${l.scenarioLevel} \u00b7 $level',
                          style: text.labelSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (scenario?.contextDescription?.isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.space6),
          Text(l.scenarioSituation, style: text.titleSmall),
          const SizedBox(height: AppSpacing.space2),
          Text(scenario!.contextDescription!, style: body),
        ],
        if (behavior?.isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.space5),
          Text(l.scenarioBehavior, style: text.titleSmall),
          const SizedBox(height: AppSpacing.space2),
          Text(behavior!, style: body),
        ],
        if (goals.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space6),
          Text(l.scenarioGoals, style: text.titleSmall),
          const SizedBox(height: AppSpacing.space2),
          for (var i = 0; i < goals.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.space1),
                    child: Icon(
                      Icons.check_circle_outline,
                      color: colors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(child: Text(goals[i], style: body)),
                ],
              ),
            ),
          ],
        ],
        if (hints.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space6),
          Text(l.scenarioHints, style: text.titleSmall),
          for (final hint in hints)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space3),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: AppSpacing.space2,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: .35),
                  border: Border(
                    left: BorderSide(color: colors.primary, width: 2),
                  ),
                ),
                child: Text(hint, style: body),
              ),
            ),
        ],
      ],
    );
  }
}
