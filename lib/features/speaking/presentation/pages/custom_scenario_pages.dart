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
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/entities/custom_scenario.dart';
import '../../domain/repositories/custom_scenario_repository.dart';
import '../bloc/custom_scenario_cubit.dart';
import '../widgets/custom_scenario_widgets.dart';
import 'speaking_scenario_detail_page.dart';

final class CustomScenarioDetailPage extends StatefulWidget {
  const CustomScenarioDetailPage({
    required this.repository,
    required this.id,
    this.initialScenario,
    this.onPrepare,
    super.key,
  });
  final CustomScenarioRepository repository;
  final int id;
  final CustomScenario? initialScenario;
  final Future<bool> Function(CustomScenario)? onPrepare;
  @override
  State<CustomScenarioDetailPage> createState() =>
      _CustomScenarioDetailPageState();
}

final class _CustomScenarioDetailPageState
    extends State<CustomScenarioDetailPage> {
  late final _cubit = ScenarioEditorCubit(
    widget.repository,
    initialScenario: widget.initialScenario?.id == widget.id
        ? widget.initialScenario
        : null,
  );
  bool _preparing = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    if (_cubit.state.scenario == null) unawaited(_cubit.load(widget.id));
  }

  Future<void> _practice(CustomScenario scenario) async {
    if (_preparing || _completed) return;
    final prepare = widget.onPrepare;
    if (prepare == null) {
      setState(() => _preparing = true);
      try {
        await context.push(
          '${AppRoutes.speaking}?scenarioId=${scenario.id}&custom=true',
        );
      } finally {
        if (mounted) setState(() => _preparing = false);
      }
      return;
    }
    setState(() => _preparing = true);
    var ready = false;
    try {
      ready = await prepare(scenario);
    } finally {
      if (mounted) {
        setState(() {
          _preparing = false;
          _completed = ready;
        });
      }
    }
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && ready) Navigator.of(context).pop();
  }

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
  Widget build(BuildContext context) => PopScope(
    canPop: !_preparing,
    child: Scaffold(
      appBar: nexLingoAppBar(context, title: Text(context.l10n.scenarioDetail)),
      bottomNavigationBar:
          BlocBuilder<ScenarioEditorCubit, ScenarioEditorState>(
            bloc: _cubit,
            builder: (context, state) => SpeakingScenarioFooter(
              child: TickerMode(
                enabled:
                    (ModalRoute.of(context)?.isCurrent ?? true) &&
                    !MediaQuery.disableAnimationsOf(context),
                child: NexLingoPrimaryButton(
                  buttonKey: const Key('customScenarioPractice'),
                  label: context.l10n.scenarioPractice,
                  icon: Icons.mic_none,
                  loading: _preparing,
                  loadingLabel: context.l10n.speakingStarting,
                  onPressed:
                      _preparing ||
                          _completed ||
                          state.busy ||
                          state.scenario == null
                      ? null
                      : () => _practice(state.scenario!),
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
              builder: (context, state) => NexLingoRefreshIndicator(
                onRefresh: () async {
                  if (!_preparing) await _cubit.load(widget.id);
                },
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
                            onPressed: state.busy || _preparing
                                ? null
                                : () async {
                                    final saved = await context
                                        .push<CustomScenario>(
                                          AppRoutes.speakingScenarioEdit(
                                            widget.id,
                                          ),
                                        );
                                    if (mounted) {
                                      if (saved != null &&
                                          saved.id == widget.id) {
                                        _cubit.acceptSaved(saved);
                                      } else {
                                        unawaited(_cubit.load(widget.id));
                                      }
                                    }
                                  },
                          ),
                          TextButton.icon(
                            key: const Key('scenarioDelete'),
                            icon: const Icon(Icons.delete_outline),
                            label: Text(context.l10n.scenarioDelete),
                            onPressed: state.busy || _preparing
                                ? null
                                : _delete,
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
    ),
  );
}
