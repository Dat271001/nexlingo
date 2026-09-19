import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../bloc/speaking_audio_cubit.dart';
import '../bloc/speaking_home_cubit.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import '../widgets/speaking_mascot.dart';
import 'speaking_report_view.dart';
import 'speaking_text_sheet.dart';

final class _SpeakingNavigationFocus extends StatelessWidget {
  const _SpeakingNavigationFocus({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<SpeakingSessionCubit, SpeakingSessionState, bool>(
        selector: (state) =>
            state.session != null ||
            state.hasRecovery ||
            state.phase == SpeakingPhase.starting,
        builder: (context, focused) =>
            FocusedLearningSurface(active: focused, child: child),
      );
}

final class SpeakingPage extends StatefulWidget {
  const SpeakingPage({
    required this.repository,
    required this.journal,
    required this.recorder,
    required this.player,
    required this.permissions,
    super.key,
  });
  final SpeakingRepository repository;
  final SpeakingJournal journal;
  final AudioRecordingRepository recorder;
  final AudioPlaybackRepository player;
  final PermissionRepository permissions;
  @override
  State<SpeakingPage> createState() => _SpeakingPageState();
}

final class _SpeakingPageState extends State<SpeakingPage>
    with WidgetsBindingObserver {
  late final _home = SpeakingHomeCubit(widget.repository);
  late final _session = SpeakingSessionCubit(
    repository: widget.repository,
    journal: widget.journal,
  );
  late final _audio = SpeakingAudioCubit(
    repository: widget.repository,
    journal: widget.journal,
    player: widget.player,
  );
  late final _recorder = SpeakingRecorderCubit(
    recorder: widget.recorder,
    permissions: widget.permissions,
    audio: _audio,
  );
  final _scroll = ScrollController();
  bool _leaving = false, _newResponse = false, _foreground = true;
  bool _scrollingLatest = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_home.load());
    unawaited(_session.initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      unawaited(_session.foreground());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _foreground = false;
      unawaited(_session.suspend());
      unawaited(_recorder.cancel());
      unawaited(_audio.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_session.close());
    unawaited(() async {
      await _recorder.close();
      await _audio.close();
      await _home.close();
    }());
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_leaving) return;
    final active = _session.state.session != null || _session.state.hasRecovery;
    final leave =
        !active ||
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(context.l10n.speakingLeaveTitle),
                content: Text(context.l10n.speakingLeaveMessage),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(context.l10n.speakingStay),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(context.l10n.speakingLeave),
                  ),
                ],
              ),
            ) ==
            true;
    if (!leave || !mounted) return;
    await _session.suspend();
    await _recorder.cancel();
    await _audio.stop();
    if (!mounted) return;
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<void> _showText() async {
    if (!_session.state.canRecord) return;
    await _audio.stop();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          BlocProvider.value(value: _session, child: const SpeakingTextSheet()),
    );
  }

  Future<void> _showHints() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: _session,
        child: BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
          builder: (context, state) => SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .7,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.speakingHints,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (state.hintsLoading) const LinearProgressIndicator(),
                    for (final phrase in state.hints)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        child: Text(phrase),
                      ),
                    if (state.hintsLoaded && state.hints.isEmpty)
                      Text(context.l10n.speakingHintsEmpty),
                    if (state.hintsFailure != null)
                      Text(_error(context, state.hintsFailure)),
                    if (!state.hintsLoaded || state.hintsFailure != null)
                      TextButton.icon(
                        onPressed: state.hintsLoading
                            ? null
                            : _session.requestHints,
                        icon: const Icon(Icons.lightbulb_outline),
                        label: Text(
                          state.hintsFailure == null
                              ? context.l10n.speakingRequestHints
                              : context.l10n.speakingRetry,
                        ),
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

  Future<void> _end() async {
    if (!_session.canEnd) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.speakingEnd),
        content: Text(context.l10n.speakingEndConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.speakingStay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.speakingEnd),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _audio.stop();
    await _session.endSession();
  }

  Future<void> _finishSelection({bool confirm = false}) async {
    if (confirm &&
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(context.l10n.speakingChooseAnother),
                content: Text(context.l10n.speakingAbandonConfirm),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(context.l10n.speakingStay),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(context.l10n.speakingLeave),
                  ),
                ],
              ),
            ) !=
            true) {
      return;
    }
    await _audio.stop();
    await _session.finishSelection();
  }

  void _onSession(SpeakingSessionState state) {
    if (state.failure != null) {
      AppNotification.showError(message: _error(context, state.failure));
    }
    final target = _session.targetAi;
    if (_foreground &&
        target != null &&
        (state.audioReadyIds.contains(target.id) ||
            (target.status == SpeakingTurnStatus.completed &&
                target.audioStatus == SpeakingAudioStatus.ready))) {
      if (_recorder.state.phase != SpeakingRecordPhase.recording &&
          _recorder.state.phase != SpeakingRecordPhase.preparing) {
        unawaited(_audio.autoplay(state.session!.id, target.id));
      }
    }
    if (!_scroll.hasClients || _scrollingLatest) return;
    if (_scroll.position.extentAfter < 100) {
      unawaited(_scrollLatest());
    } else if (!_newResponse) {
      setState(() => _newResponse = true);
    }
  }

  Future<void> _scrollLatest() async {
    if (_scrollingLatest || !_scroll.hasClients) return;
    _scrollingLatest = true;
    setState(() => _newResponse = false);
    try {
      // Lazy variable-height turns refine their scroll extent after layout.
      for (var pass = 0; pass < 8; pass++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !_scroll.hasClients) return;
        if (_scroll.position.extentAfter < 1) break;
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    } finally {
      _scrollingLatest = false;
      if (mounted && _scroll.hasClients && _scroll.position.extentAfter >= 1) {
        setState(() => _newResponse = true);
      }
    }
  }

  Future<void> _onRecording(SpeakingRecorderState state) async {
    if (state.failure != null) {
      AppNotification.showError(
        message: state.permanentlyDenied
            ? context.l10n.speakingPermission
            : _error(context, state.failure),
      );
    }
    if (state.phase == SpeakingRecordPhase.ready && state.recording != null) {
      // Detach the finalized recording before async work: page disposal must
      // not delete it while the journal is copying its exact bytes.
      final recording = _recorder.takeReady();
      if (recording == null) return;
      try {
        await _session.submitRecording(recording.filePath);
      } finally {
        await widget.recorder.deleteRecording(recording.filePath);
      }
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _home),
      BlocProvider.value(value: _session),
      BlocProvider.value(value: _audio),
      BlocProvider.value(value: _recorder),
    ],
    child: MultiBlocListener(
      listeners: [
        BlocListener<SpeakingSessionCubit, SpeakingSessionState>(
          listener: (_, state) => _onSession(state),
        ),
        BlocListener<SpeakingRecorderCubit, SpeakingRecorderState>(
          listenWhen: (a, b) => a.phase != b.phase,
          listener: (_, state) => unawaited(_onRecording(state)),
        ),
        BlocListener<SpeakingAudioCubit, SpeakingAudioState>(
          listener: (_, state) {
            if (state.phase == SpeakingPlaybackPhase.failure) {
              AppNotification.showError(
                message: context.l10n.speakingAudioUnavailable,
              );
            }
          },
        ),
      ],
      child: _SpeakingNavigationFocus(
        child: PopScope(
          canPop: _leaving,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_leave());
          },
          child: Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: _leave),
              title: Row(
                children: [
                  const SpeakingMascot(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(context.l10n.speakingTitle, maxLines: 2),
                  ),
                ],
              ),
              actions: [
                BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                  builder: (context, state) {
                    final record = context
                        .watch<SpeakingRecorderCubit>()
                        .state
                        .phase;
                    return IconButton(
                      tooltip: context.l10n.speakingEnd,
                      onPressed:
                          _session.canEnd &&
                              record != SpeakingRecordPhase.recording &&
                              record != SpeakingRecordPhase.preparing
                          ? _end
                          : null,
                      icon: const Icon(Icons.stop_circle_outlined),
                    );
                  },
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child:
                      BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                        buildWhen: (a, b) =>
                            a.phase != b.phase ||
                            a.hasRecovery != b.hasRecovery ||
                            a.failure != b.failure ||
                            a.pendingInput != b.pendingInput ||
                            a.hintsLoading != b.hintsLoading ||
                            a.activeLoading != b.activeLoading ||
                            a.activeFailure != b.activeFailure ||
                            a.activeSessions != b.activeSessions ||
                            (b.phase == SpeakingPhase.report &&
                                a.session != b.session) ||
                            a.session?.status != b.session?.status ||
                            !listEquals(
                              a.session?.turns.map((e) => e.id).toList(),
                              b.session?.turns.map((e) => e.id).toList(),
                            ),
                        builder: (context, state) => state.session == null
                            ? _selection(context, state)
                            : state.phase == SpeakingPhase.report
                            ? SpeakingReportView(
                                session: state.session!,
                                onRefresh: _session.reconcile,
                                onRetry: _session.canRetrySession
                                    ? () => _session.retryProcessing()
                                    : null,
                                onDone: () => _finishSelection(),
                              )
                            : LayoutBuilder(
                                builder: (context, constraints) => Column(
                                  children: [
                                    Expanded(
                                      child: _conversation(context, state),
                                    ),
                                    if (_newResponse)
                                      TextButton.icon(
                                        onPressed: _scrollLatest,
                                        icon: const Icon(Icons.arrow_downward),
                                        label: Text(
                                          context.l10n.speakingNewResponse,
                                        ),
                                      ),
                                    _composer(
                                      context,
                                      state,
                                      constraints.maxHeight,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _selection(
    BuildContext context,
    SpeakingSessionState session,
  ) => BlocBuilder<SpeakingHomeCubit, SpeakingHomeState>(
    builder: (context, state) => ListView(
      padding: ContentConstraints.pagePadding(MediaQuery.sizeOf(context).width),
      children: [
        if (!session.hasRecovery) ...[
          Text(
            context.l10n.speakingActive,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (session.activeLoading) const LinearProgressIndicator(),
          if (session.activeFailure != null)
            _notice(
              context,
              _error(context, session.activeFailure),
              _session.loadActive,
            ),
          if (!session.activeLoading &&
              session.activeFailure == null &&
              session.activeSessions.isEmpty)
            Text(context.l10n.speakingActiveEmpty),
          for (final active in session.activeSessions)
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text('${context.l10n.speakingResume} #${active.id}'),
              onTap: session.phase == SpeakingPhase.recovering
                  ? null
                  : () => _session.selectActive(active),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (session.hasRecovery) ...[
          FilledButton.icon(
            onPressed:
                session.phase == SpeakingPhase.starting ||
                    session.phase == SpeakingPhase.recovering
                ? null
                : _session.resume,
            icon: const Icon(Icons.restore),
            label: Text(context.l10n.speakingResume),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(
          context.l10n.speakingScenarios,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (state.loading) const LinearProgressIndicator(),
        if (state.failure != null)
          _notice(context, context.l10n.speakingError, () => _home.load()),
        if (!state.loading && state.items.isEmpty && state.failure == null)
          Text(context.l10n.speakingEmpty),
        ...state.items.map(
          (scenario) => ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            leading: _avatar(scenario),
            title: Text(_title(context, scenario)),
            subtitle: scenario.cefrLevel == null
                ? null
                : Text(scenario.cefrLevel!),
            selected: state.selected?.id == scenario.id,
            trailing: Icon(
              state.selected?.id == scenario.id
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            onTap: session.hasRecovery ? null : () => _home.select(scenario),
          ),
        ),
        if (state.hasMore && !state.loading)
          TextButton(
            onPressed: () => _home.load(more: true),
            child: Text(context.l10n.speakingLoadMore),
          ),
        if (state.selected case final scenario?) ...[
          const Divider(height: 32),
          Text(
            _title(context, scenario),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (scenario.aiRoleName case final role?)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(role)),
          if (scenario.contextDescription case final description?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(description),
            ),
          if (scenario.goalDescription case final goal?)
            Text(goal, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          if (!session.hasRecovery)
            FilledButton.icon(
              key: const Key('speakingStart'),
              onPressed: session.phase == SpeakingPhase.starting
                  ? null
                  : () => _session.start(scenario.id),
              icon: const Icon(Icons.mic_none),
              label: Text(context.l10n.speakingStart),
            ),
        ],
        if (session.phase == SpeakingPhase.starting ||
            session.phase == SpeakingPhase.recovering)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(context.l10n.speakingStarting),
          ),
        if (session.failure != null)
          _notice(
            context,
            _error(context, session.failure),
            _session.retryMutation,
          ),
      ],
    ),
  );

  Widget _avatar(SpeakingScenario scenario) => SizedBox(
    width: 48,
    height: 48,
    child: scenario.aiRoleAvatarUrl == null
        ? const Icon(Icons.record_voice_over_outlined)
        : ClipOval(
            child: Image.network(
              scenario.aiRoleAvatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.record_voice_over_outlined),
            ),
          ),
  );

  Widget _conversation(BuildContext context, SpeakingSessionState state) {
    final ids = state.session!.turns.map((e) => e.id).toList();
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: ids.length + (state.pendingInput ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == ids.length) {
          return Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.l10n.speakingUploading),
            ),
          );
        }
        return _SpeakingTurnView(key: ValueKey(ids[index]), turnId: ids[index]);
      },
    );
  }

  Widget _composer(
    BuildContext context,
    SpeakingSessionState session,
    double availableHeight,
  ) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: availableHeight * .46),
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: BlocBuilder<SpeakingRecorderCubit, SpeakingRecorderState>(
          builder: (context, record) {
            final recording = record.phase == SpeakingRecordPhase.recording;
            final preparing =
                record.phase == SpeakingRecordPhase.preparing ||
                record.phase == SpeakingRecordPhase.stopping;
            final retrying = session.phase == SpeakingPhase.retrying;
            final status = recording
                ? context.l10n.speakingListening
                : preparing
                ? context.l10n.speakingPreparing
                : switch (session.phase) {
                    SpeakingPhase.ready => context.l10n.speakingReady,
                    SpeakingPhase.uploading => context.l10n.speakingUploading,
                    SpeakingPhase.recovering => context.l10n.speakingRecovering,
                    SpeakingPhase.retrying => context.l10n.speakingRetrying,
                    SpeakingPhase.ending => context.l10n.speakingEnding,
                    SpeakingPhase.failure => _error(context, session.failure),
                    _ => context.l10n.speakingWaiting,
                  };
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(),
                Semantics(
                  liveRegion: true,
                  child: Text(status, textAlign: TextAlign.center),
                ),
                if (recording) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${record.duration.inSeconds ~/ 60}:${(record.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                  ),
                  SizedBox(
                    height: 28,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        24,
                        (i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: SizedBox(
                            width: 3,
                            height:
                                4 +
                                (i < record.amplitudes.length
                                    ? record.amplitudes[i] * 24
                                    : 0),
                            child: ColoredBox(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (_session.canRetryGreeting || retrying)
                  TextButton.icon(
                    key: const Key('speakingRetryProcessing'),
                    onPressed: retrying
                        ? null
                        : _session.retryGreetingProcessing,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.speakingRetryProcessing),
                  ),
                if (_session.canLeaveSelection)
                  TextButton.icon(
                    onPressed: () => _finishSelection(confirm: true),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(context.l10n.speakingChooseAnother),
                  ),
                if (session.phase == SpeakingPhase.failure)
                  TextButton.icon(
                    onPressed: _session.retryMutation,
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      !session.pendingInput &&
                              session.session!.turns.any(
                                (turn) =>
                                    turn.status == SpeakingTurnStatus.failed,
                              )
                          ? context.l10n.speakingCheckStatus
                          : context.l10n.speakingRetry,
                    ),
                  ),
                if (record.permanentlyDenied)
                  TextButton(
                    onPressed: _recorder.openSettings,
                    child: Text(context.l10n.speakingSettings),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    IconButton(
                      tooltip: context.l10n.speakingTextInput,
                      onPressed: !recording && !preparing && session.canRecord
                          ? _showText
                          : null,
                      icon: const Icon(Icons.keyboard_outlined),
                    ),
                    IconButton(
                      tooltip: context.l10n.speakingHints,
                      onPressed: !recording && !preparing ? _showHints : null,
                      icon: const Icon(Icons.lightbulb_outline),
                    ),
                    if (recording || preparing)
                      IconButton(
                        tooltip: context.l10n.speakingCancel,
                        onPressed: _recorder.cancel,
                        icon: const Icon(Icons.close),
                      ),
                    FilledButton.icon(
                      key: const Key('speakingMic'),
                      onPressed: preparing
                          ? null
                          : recording
                          ? _recorder.stop
                          : session.canRecord
                          ? _recorder.start
                          : null,
                      icon: Icon(recording ? Icons.stop : Icons.mic),
                      label: Text(
                        recording
                            ? context.l10n.speakingStop
                            : context.l10n.speakingMic,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

final class _SpeakingTurnView extends StatelessWidget {
  const _SpeakingTurnView({required this.turnId, super.key});
  final int turnId;
  @override
  Widget build(
    BuildContext context,
  ) => BlocSelector<SpeakingSessionCubit, SpeakingSessionState, (SpeakingTurn?, bool)>(
    selector: (state) {
      final turns = state.session?.turns.where((t) => t.id == turnId);
      return (
        turns == null || turns.isEmpty ? null : turns.first,
        state.finalTextIds.contains(turnId),
      );
    },
    builder: (context, selected) {
      final turn = selected.$1;
      if (turn == null) return const SizedBox.shrink();
      final student = turn.speaker == SpeakingRole.student;
      final text = turn.transcriptText;
      final failed = turn.status == SpeakingTurnStatus.failed;
      final colors = Theme.of(context).colorScheme;
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Align(
          alignment: student ? Alignment.centerRight : Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: .94,
            child: Material(
              color: student
                  ? colors.primaryContainer
                  : colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student
                          ? context.l10n.speakingYou
                          : context.l10n.speakingCoach,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      text.isEmpty
                          ? failed
                                ? context.l10n.speakingTurnFailed
                                : student
                                ? context.l10n.speakingProcessing
                                : context.l10n.speakingWaiting
                          : text,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (failed && text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(context.l10n.speakingTurnFailed),
                      ),
                    if (student)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(context.l10n.speakingCorrections),
                        children: [
                          if (turn.evaluationStatus ==
                              SpeakingEvaluationStatus.pending)
                            Text(context.l10n.speakingEvaluationPending)
                          else if (turn.evaluationStatus ==
                              SpeakingEvaluationStatus.failed)
                            Text(context.l10n.speakingTurnFailed)
                          else if (turn.evaluationStatus ==
                              SpeakingEvaluationStatus.completed) ...[
                            for (final correction in turn.grammarErrors)
                              ListTile(
                                title: Text(
                                  '${correction.original ?? ''} → ${correction.correction ?? ''}',
                                ),
                                subtitle: correction.explanation == null
                                    ? null
                                    : Text(correction.explanation!),
                              ),
                            for (final suggestion in turn.vocabularySuggestions)
                              ListTile(
                                title: Text(
                                  '${suggestion.original ?? ''} → ${suggestion.suggestion ?? ''}',
                                ),
                                subtitle: suggestion.reason == null
                                    ? null
                                    : Text(suggestion.reason!),
                              ),
                            if (turn.grammarErrors.isEmpty &&
                                turn.vocabularySuggestions.isEmpty)
                              Text(context.l10n.speakingNoCorrections),
                          ] else
                            Text(context.l10n.speakingNotAssessed),
                          TextButton.icon(
                            onPressed: context
                                .read<SpeakingSessionCubit>()
                                .reconcile,
                            icon: const Icon(Icons.refresh),
                            label: Text(context.l10n.speakingCheckStatus),
                          ),
                        ],
                      ),
                    BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                      builder: (context, state) {
                        final owner = context.read<SpeakingSessionCubit>();
                        final hasFailure =
                            turn.status == SpeakingTurnStatus.failed ||
                            turn.audioStatus == SpeakingAudioStatus.failed ||
                            turn.evaluationStatus ==
                                SpeakingEvaluationStatus.failed;
                        if (!hasFailure ||
                            turn.id == state.session?.turns.first.id) {
                          return const SizedBox.shrink();
                        }
                        return TextButton.icon(
                          onPressed: owner.canRetryTurn(turn.id)
                              ? () => owner.retryProcessing(turnId: turn.id)
                              : null,
                          icon: const Icon(Icons.replay),
                          label: Text(context.l10n.speakingRetryProcessing),
                        );
                      },
                    ),
                    if (!student &&
                        selected.$2 &&
                        !failed &&
                        turn.audioStatus == SpeakingAudioStatus.pending)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(context.l10n.speakingAudioPending),
                      ),
                    if (!student &&
                        !failed &&
                        (turn.audioStatus == SpeakingAudioStatus.ready ||
                            turn.status == SpeakingTurnStatus.completed))
                      BlocBuilder<SpeakingAudioCubit, SpeakingAudioState>(
                        builder: (context, audio) {
                          final recording = context.select(
                            (SpeakingRecorderCubit value) =>
                                value.state.phase ==
                                    SpeakingRecordPhase.recording ||
                                value.state.phase ==
                                    SpeakingRecordPhase.preparing,
                          );
                          final active =
                              audio.turnId == turn.id &&
                              (audio.phase == SpeakingPlaybackPhase.playing ||
                                  audio.phase == SpeakingPlaybackPhase.loading);
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              tooltip: active
                                  ? context.l10n.speakingStopAudio
                                  : context.l10n.speakingReplay,
                              onPressed: recording
                                  ? null
                                  : () {
                                      final controller = context
                                          .read<SpeakingAudioCubit>();
                                      if (active) {
                                        unawaited(controller.stop());
                                      } else {
                                        unawaited(
                                          controller.play(
                                            context
                                                .read<SpeakingSessionCubit>()
                                                .state
                                                .session!
                                                .id,
                                            turn.id,
                                          ),
                                        );
                                      }
                                    },
                              icon: Icon(
                                active
                                    ? Icons.stop_circle_outlined
                                    : Icons.volume_up_outlined,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

String _title(BuildContext context, SpeakingScenario value) =>
    (Localizations.localeOf(context).languageCode == 'vi'
        ? value.titleVi ?? value.titleEn
        : value.titleEn ?? value.titleVi) ??
    context.l10n.speakingTitle;
Widget _notice(BuildContext context, String message, VoidCallback retry) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.speakingRetry),
          ),
        ],
      ),
    );
String _error(BuildContext context, AppFailure? failure) {
  final cause = failure?.cause;
  if (cause is SpeakingError) {
    return switch (cause.code) {
      5010 || 5012 => context.l10n.speakingFormat,
      5011 => context.l10n.speakingSize,
      8104 => context.l10n.speakingConflict,
      6001 => context.l10n.speakingQuota,
      _ =>
        cause.symbolicCode == 'SPEAKING_AUDIO_NO_SPEECH'
            ? context.l10n.speakingSilence
            : context.l10n.speakingError,
    };
  }
  return context.l10n.speakingError;
}
