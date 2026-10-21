import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/entities/custom_scenario.dart';
import '../../domain/repositories/custom_scenario_repository.dart';
import '../bloc/custom_scenario_cubit.dart';
import '../widgets/custom_scenario_widgets.dart';
import '../widgets/scenario_editor_controls.dart';

final class ScenarioEditorPage extends StatefulWidget {
  const ScenarioEditorPage({
    required this.repository,
    this.id,
    this.profileRepository,
    super.key,
  });
  final CustomScenarioRepository repository;
  final int? id;
  final AdaptiveLearningRepository? profileRepository;
  @override
  State<ScenarioEditorPage> createState() => _ScenarioEditorPageState();
}

final class _ScenarioEditorPageState extends State<ScenarioEditorPage> {
  late final _cubit = ScenarioEditorCubit(
    widget.repository,
    profileRepository: widget.profileRepository,
  );
  final _title = TextEditingController(),
      _situation = TextEditingController(),
      _role = TextEditingController(),
      _behavior = TextEditingController(),
      _idea = TextEditingController();
  final _goals = [TextEditingController()];
  final _hints = <TextEditingController>[];
  String? _level;
  bool _allowExit = false,
      _loaded = false,
      _exitOpen = false,
      _quotaOpen = false,
      _advanced = false;
  ScenarioDraft _original = const ScenarioDraft(goals: ['']);
  ScenarioDraft get _draft => ScenarioDraft(
    title: _title.text,
    situation: _situation.text,
    aiRole: _role.text,
    aiBehavior: _behavior.text,
    cefrLevel: _level,
    goals: _goals.map((c) => c.text).toList(),
    hints: _hints.map((c) => c.text).toList(),
  );
  bool get _dirty => _draft != _original || _idea.text.isNotEmpty;
  @override
  void initState() {
    super.initState();
    _advanced = widget.id != null;
    if (widget.id != null) unawaited(_cubit.load(widget.id!));
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    for (final c in [
      _title,
      _situation,
      _role,
      _behavior,
      _idea,
      ..._goals,
      ..._hints,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(ScenarioDraft draft) {
    _title.text = draft.title;
    _situation.text = draft.situation;
    _role.text = draft.aiRole;
    _behavior.text = draft.aiBehavior;
    _level = draft.cefrLevel;
    for (final c in [..._goals, ..._hints]) {
      c.dispose();
    }
    _goals
      ..clear()
      ..addAll(
        (draft.goals.isEmpty ? [''] : draft.goals).map(
          (s) => TextEditingController(text: s),
        ),
      );
    _hints
      ..clear()
      ..addAll(draft.hints.map((s) => TextEditingController(text: s)));
  }

  Future<void> _exit() async {
    if (_cubit.state.busy || _exitOpen) return;
    _exitOpen = true;
    final l = context.l10n;
    final discard =
        !_dirty ||
        await showNexLingoDialog(
              context: context,
              title: l.scenarioDiscardTitle,
              message: l.scenarioDiscardMessage,
              icon: Icons.edit_off_outlined,
              destructive: true,
              primaryLabel: l.scenarioDiscard,
              secondaryLabel: l.scenarioKeepEditing,
            ) ==
            NexLingoDialogResult.primary;
    _exitOpen = false;
    if (!mounted || !discard) return;
    setState(() => _allowExit = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.pop();
  }

  Future<void> _save() async {
    final draft = _draft;
    if (draft.invalidFields.isNotEmpty) {
      final error = draft.invalidFields.entries.first;
      final l = context.l10n;
      final label = switch (error.key.split('.').first) {
        'title' => l.scenarioTitle,
        'situation' => l.scenarioSituation,
        'aiRole' => l.scenarioRole,
        'aiBehavior' => l.scenarioBehavior,
        'goals' => l.scenarioGoals,
        'hints' => l.scenarioHints,
        _ => l.scenarioLevel,
      };
      AppNotification.showWarning(
        message: '$label: ${l.scenarioLength(error.value.$1, error.value.$2)}',
      );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await _cubit.save(draft, id: widget.id);
    if (!mounted || saved == null) return;
    setState(() => _allowExit = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.pop(saved);
  }

  Future<void> _failure(ScenarioEditorState state) async {
    if (isScenarioQuotaFailure(state.failure)) {
      if (_quotaOpen) return;
      _quotaOpen = true;
      await showScenarioUpgrade(context);
      _quotaOpen = false;
    } else {
      showScenarioFailure(context, state.failure);
    }
  }

  Future<void> _selectLevel(String value) async {
    if (value != 'profile') {
      setState(() => _level = value);
      return;
    }
    final level = await _cubit.profileLevel();
    if (!mounted) return;
    if (level != null) {
      setState(() => _level = level);
    } else if (_cubit.state.failure == null) {
      AppNotification.showWarning(
        message: context.l10n.scenarioProfileUnavailable,
      );
    }
  }

  Future<void> _suggest() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_idea.text.trim().isEmpty && _situation.text.trim().isEmpty) {
      showScenarioMessage(context, context.l10n.scenarioIdea);
      return;
    }
    final draft = _draft;
    await _cubit.suggest(
      _idea.text,
      ScenarioDraft(
        title: draft.title,
        situation: draft.situation,
        aiRole: draft.aiRole,
        aiBehavior: draft.aiBehavior,
        cefrLevel: draft.cefrLevel,
        goals: draft.goals.where((s) => s.trim().isNotEmpty).toList(),
        hints: draft.hints.where((s) => s.trim().isNotEmpty).toList(),
      ),
    );
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller,
    int max, {
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.space2),
          TextField(
            key: ValueKey('scenarioField-$key'),
            controller: controller,
            enabled: !_cubit.state.busy,
            minLines: lines,
            maxLines: lines == 1 ? 2 : lines + 2,
            inputFormatters: [
              ScenarioLengthFormatter(
                max,
                () => AppNotification.showWarning(
                  message: context.l10n.scenarioInputLimit(label, max),
                ),
              ),
            ],
            textInputAction: lines == 1
                ? TextInputAction.next
                : TextInputAction.newline,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.all(AppSpacing.space3),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _listFields(
    List<TextEditingController> controllers,
    String key,
    String label,
    String addLabel,
    int max,
    int count, {
    bool required = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < controllers.length; i++)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field('$key.$i', '$label ${i + 1}', controllers[i], max),
            ),
            if (!required || controllers.length > 1)
              IconButton(
                tooltip: context.l10n.scenarioRemove,
                onPressed: _cubit.state.busy
                    ? null
                    : () => setState(() {
                        controllers.removeAt(i).dispose();
                      }),
                icon: const Icon(Icons.remove_circle_outline),
              ),
          ],
        ),
      if (controllers.length < count)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: ValueKey('scenarioAdd-$key'),
            onPressed: _cubit.state.busy
                ? null
                : () => setState(() {
                    controllers.add(TextEditingController());
                  }),
            icon: const Icon(Icons.add),
            label: Text(addLabel),
          ),
        ),
      const SizedBox(height: AppSpacing.space3),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<ScenarioEditorCubit, ScenarioEditorState>(
      bloc: _cubit,
      listenWhen: (a, b) =>
          a.failure != b.failure ||
          a.scenario != b.scenario ||
          a.suggestion != b.suggestion,
      listener: (context, state) {
        unawaited(_failure(state));
        if (!_loaded && widget.id != null && state.scenario != null) {
          setState(() {
            _fill(state.scenario!.draft);
            _original = _draft;
            _loaded = true;
          });
        }
        if (state.suggestion case final suggestion?) {
          if (suggestion.rejected) {
            showScenarioMessage(
              context,
              suggestion.rejectReason ?? l.scenarioRejected,
            );
          } else if (suggestion.suggestion case final draft?) {
            setState(() => _fill(draft));
          }
          _cubit.clearSuggestion();
        }
      },
      builder: (context, state) => PopScope(
        canPop: _allowExit || (!_dirty && !state.busy),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_exit());
        },
        child: Scaffold(
          appBar: nexLingoAppBar(
            context,
            title: Text(widget.id == null ? l.scenarioCreate : l.scenarioEdit),
            leading: BackButton(onPressed: _exit),
            actions: [
              if (widget.id != null && !_loaded && !state.busy)
                IconButton(
                  tooltip: l.speakingCheckStatus,
                  onPressed: () => _cubit.load(widget.id!),
                  icon: const Icon(Icons.refresh),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: widget.id != null && !_loaded
                    ? (state.loading
                          ? const NexLingoSkeleton()
                          : const SizedBox.expand())
                    : ListView(
                        key: const Key('scenarioEditorScroll'),
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        children: [
                          _field(
                            'description',
                            l.scenarioIdea,
                            _idea,
                            300,
                            lines: 2,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.tonalIcon(
                              key: const Key('scenarioSuggest'),
                              onPressed: state.busy ? null : _suggest,
                              icon: state.suggesting
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.auto_awesome_outlined,
                                      size: 18,
                                    ),
                              label: Text(l.scenarioSuggest),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          _field('title', l.scenarioTitle, _title, 100),
                          _field(
                            'situation',
                            l.scenarioSituation,
                            _situation,
                            500,
                            lines: 2,
                          ),
                          _field('aiRole', l.scenarioRole, _role, 80),
                          _listFields(
                            _goals,
                            'goals',
                            l.scenarioGoals,
                            l.scenarioAddGoal,
                            150,
                            3,
                            required: true,
                          ),
                          TextButton(
                            key: const Key('scenarioAdvanced'),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              overlayColor: Colors.transparent,
                              alignment: Alignment.centerLeft,
                              splashFactory: NoSplash.splashFactory,
                            ),
                            onPressed: state.busy
                                ? null
                                : () => setState(() => _advanced = !_advanced),
                            child: Row(
                              children: [
                                Expanded(child: Text(l.scenarioAdvanced)),
                                Icon(
                                  _advanced
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                ),
                              ],
                            ),
                          ),
                          if (_advanced) ...[
                            const SizedBox(height: AppSpacing.space2),
                            _field(
                              'aiBehavior',
                              l.scenarioBehavior,
                              _behavior,
                              300,
                              lines: 2,
                            ),
                            ScenarioLevelPicker(
                              value: _level,
                              enabled: !state.busy,
                              loading: state.profileLoading,
                              onSelected: _selectLevel,
                            ),
                            const SizedBox(height: AppSpacing.space3),
                            _listFields(
                              _hints,
                              'hints',
                              l.scenarioHints,
                              l.scenarioAddHint,
                              120,
                              5,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.space3),
                          NexLingoPrimaryButton(
                            buttonKey: const Key('scenarioSave'),
                            label: widget.id == null
                                ? l.scenarioCreate
                                : l.scenarioSave,
                            loading: state.saving,
                            icon: widget.id == null ? Icons.add : Icons.check,
                            onPressed: state.busy ? null : _save,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
