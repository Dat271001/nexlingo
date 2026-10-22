import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/repositories/custom_scenario_repository.dart';
import '../bloc/custom_scenario_cubit.dart';
import '../widgets/custom_scenario_widgets.dart';
import 'speaking_scenario_detail_page.dart';

final class CustomScenarioDetailPage extends StatefulWidget {
  const CustomScenarioDetailPage({
    required this.repository,
    required this.id,
    super.key,
  });
  final CustomScenarioRepository repository;
  final int id;
  @override
  State<CustomScenarioDetailPage> createState() =>
      _CustomScenarioDetailPageState();
}

final class _CustomScenarioDetailPageState
    extends State<CustomScenarioDetailPage> {
  late final _cubit = ScenarioEditorCubit(widget.repository)..load(widget.id);
  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final result = await showNexLingoDialog(
      context: context,
      title: l.scenarioDelete,
      message: l.scenarioDeleteConfirm,
      icon: Icons.delete_outline_rounded,
      destructive: true,
      primaryLabel: l.scenarioDelete,
      secondaryLabel: l.speakingCancel,
      primaryKey: const Key('scenarioConfirmDelete'),
      secondaryKey: const Key('scenarioCancelDelete'),
      onPrimary: () => _cubit.delete(widget.id),
    );
    if (mounted && result == NexLingoDialogResult.primary) context.pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(context, title: Text(context.l10n.scenarioDetail)),
    bottomNavigationBar: BlocBuilder<ScenarioEditorCubit, ScenarioEditorState>(
      bloc: _cubit,
      builder: (context, state) => SpeakingScenarioFooter(
        child: NexLingoPrimaryButton(
          buttonKey: const Key('customScenarioPractice'),
          label: context.l10n.scenarioPractice,
          icon: Icons.mic_none,
          onPressed: state.busy || state.scenario == null
              ? null
              : () => context.push(
                  '${AppRoutes.speaking}?scenarioId=${state.scenario!.id}&custom=true',
                ),
        ),
      ),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: BlocConsumer<ScenarioEditorCubit, ScenarioEditorState>(
            bloc: _cubit,
            listener: (context, state) =>
                showScenarioFailure(context, state.failure),
            builder: (context, state) => RefreshIndicator(
              onRefresh: () => _cubit.load(widget.id),
              child: ListView(
                key: const Key('customScenarioDetail'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.space5),
                children: [
                  if (state.scenario == null && state.loading)
                    const NexLingoSkeleton(),
                  if (state.scenario case final scenario?) ...[
                    SpeakingScenarioDescription(
                      scenario: scenario.speakingScenario,
                      behavior: scenario.draft.aiBehavior,
                      hints: scenario.draft.hints,
                    ),
                    const SizedBox(height: AppSpacing.space6),
                    Wrap(
                      spacing: AppSpacing.space3,
                      children: [
                        TextButton.icon(
                          key: const Key('scenarioEdit'),
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(context.l10n.scenarioEdit),
                          onPressed: state.busy
                              ? null
                              : () async {
                                  await context.push(
                                    AppRoutes.speakingScenarioEdit(widget.id),
                                  );
                                  if (mounted) {
                                    unawaited(_cubit.load(widget.id));
                                  }
                                },
                        ),
                        TextButton.icon(
                          key: const Key('scenarioDelete'),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(context.l10n.scenarioDelete),
                          onPressed: state.busy ? null : _delete,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
