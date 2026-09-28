import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../bloc/speaking_audio_cubit.dart';
import '../bloc/speaking_cleanup.dart';
import '../bloc/speaking_home_cubit.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import '../widgets/speaking_mascot.dart';
import 'speaking_report_view.dart';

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
  late SpeakingSessionCubit _session = _createSession();
  SpeakingSessionCubit _createSession() => SpeakingSessionCubit(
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
  final _text = TextEditingController();
  bool _textMode = false, _hintsVisible = false;
  SpeakingSessionState? _previousSession;
  bool _leaving = false, _newResponse = false, _foreground = true;
  bool _scrollingLatest = false;
  bool _leavePromptOpen = false, _resourcesDetached = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_home.load());
    unawaited(_session.initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_leaving) return;
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      if (_inConversation || !_session.state.hasRecovery) {
        unawaited(_session.foreground());
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _foreground = false;
      unawaited(_session.suspend());
      unawaited(_recorder.cancel());
      unawaited(_audio.stop());
    }
  }

  bool get _inConversation =>
      _session.state.session != null ||
      _session.state.phase == SpeakingPhase.starting ||
      _session.state.phase == SpeakingPhase.recovering;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeResources();
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _disposeResources() {
    if (_resourcesDetached) return;
    _resourcesDetached = true;
    unawaited(speakingCleanup(_session.close));
    unawaited(speakingCleanup(_recorder.close));
    unawaited(speakingCleanup(_audio.close));
    unawaited(speakingCleanup(_home.close));
  }

  Future<void> _leave() async {
    if (_leaving || _leavePromptOpen) return;
    _leavePromptOpen = true;
    final active = _inConversation;
    final leave =
        !active ||
        await showNexLingoBottomSheet<bool>(
              context: context,
              builder: (sheetContext) => SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.space5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.l10n.speakingLeaveTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      Text(context.l10n.speakingLeaveMessage),
                      const SizedBox(height: AppSpacing.space5),
                      NexLingoPrimaryButton(
                        buttonKey: const Key('speakingKeepPracticing'),
                        label: context.l10n.speakingStay,
                        onPressed: () => Navigator.pop(sheetContext, false),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      TextButton(
                        key: const Key('speakingConfirmLeave'),
                        onPressed: () => Navigator.pop(sheetContext, true),
                        child: Text(context.l10n.speakingLeave),
                      ),
                    ],
                  ),
                ),
              ),
            ) ==
            true;
    _leavePromptOpen = false;
    if (!leave || !mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (active) {
      _returnToSelection();
      return;
    }
    setState(() => _leaving = true);
    _disposeResources();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.practice);
      }
    });
  }

  void _returnToSelection() {
    // Detach the old session immediately, retaining its journal for explicit resume.
    unawaited(speakingCleanup(_session.close));
    unawaited(speakingCleanup(_recorder.cancel));
    unawaited(speakingCleanup(_audio.stop));
    _home.select(null);
    _text.clear();
    setState(() {
      _session = _createSession();
      _previousSession = null;
      _textMode = false;
      _hintsVisible = false;
      _newResponse = false;
      _scrollingLatest = false;
    });
    unawaited(_session.initialize());
  }

  void _sendText() {
    if (!_session.state.canRecord || _text.text.trim().isEmpty) return;
    final text = _text.text;
    _text.clear();
    unawaited(_audio.stop());
    unawaited(_session.submitText(text));
  }

  void _showHints() {
    setState(() => _hintsVisible = !_hintsVisible);
    if (_hintsVisible && !_session.state.hintsLoaded) {
      unawaited(_session.requestHints());
    }
  }

  Future<void> _end() async {
    if (!_session.canEnd) return;
    final session = _session;
    final confirmed = await showNexLingoDialog(
      context: context,
      title: context.l10n.speakingEnd,
      message: context.l10n.speakingEndConfirm,
      primaryLabel: context.l10n.speakingEnd,
      secondaryLabel: context.l10n.speakingStay,
    );
    if (confirmed != NexLingoDialogResult.primary ||
        !mounted ||
        !identical(session, _session)) {
      return;
    }
    await _audio.stop();
    if (mounted && identical(session, _session)) await session.endSession();
  }

  Future<void> _finishSelection({bool confirm = false}) async {
    final session = _session;
    if (confirm &&
        await showNexLingoDialog(
              context: context,
              title: context.l10n.speakingChooseAnother,
              message: context.l10n.speakingAbandonConfirm,
              primaryLabel: context.l10n.speakingLeave,
              secondaryLabel: context.l10n.speakingStay,
              destructive: true,
            ) !=
            NexLingoDialogResult.primary) {
      return;
    }
    if (!mounted || !identical(session, _session)) return;
    await _audio.stop();
    if (mounted && identical(session, _session)) {
      await session.finishSelection();
    }
  }

  void _onSession(SpeakingSessionState state) {
    if (_leaving || !mounted) return;
    final previous = _previousSession;
    _previousSession = state;
    if (state.phase == SpeakingPhase.report ||
        state.phase == SpeakingPhase.ending) {
      unawaited(speakingCleanup(_audio.stop));
      unawaited(speakingCleanup(_recorder.cancel));
      return;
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
    final sent =
        state.localMessage != null &&
        previous?.localMessage?.key != state.localMessage!.key;
    final changed =
        !identical(previous?.session?.turns, state.session?.turns) ||
        previous?.localMessage != state.localMessage;
    if (!sent && !changed) return;
    if (_scrollingLatest) return;
    if (sent || !_scroll.hasClients || _scroll.position.extentAfter < 100) {
      unawaited(_scrollLatest());
    } else if (!_newResponse) {
      setState(() => _newResponse = true);
    }
  }

  Future<void> _scrollLatest() async {
    if (_scrollingLatest || _leaving) return;
    final session = _session;
    _scrollingLatest = true;
    setState(() => _newResponse = false);
    try {
      // Lazy variable-height turns refine their scroll extent after layout.
      for (var pass = 0; pass < 8; pass++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted ||
            _leaving ||
            !identical(session, _session) ||
            !_scroll.hasClients) {
          return;
        }
        if (_scroll.position.extentAfter < 1) break;
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    } finally {
      if (identical(session, _session)) {
        _scrollingLatest = false;
        if (mounted &&
            _scroll.hasClients &&
            _scroll.position.extentAfter >= 1) {
          setState(() => _newResponse = true);
        }
      }
    }
  }

  Future<void> _onRecording(SpeakingRecorderState state) async {
    if (_leaving || !mounted) return;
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
        await _session.submitRecording(
          recording.filePath,
          duration: recording.duration,
        );
      } finally {
        await widget.recorder.deleteRecording(recording.filePath);
      }
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    key: ObjectKey(_session),
    providers: [
      BlocProvider.value(value: _home),
      BlocProvider.value(value: _session),
      BlocProvider.value(value: _audio),
      BlocProvider.value(value: _recorder),
    ],
    child: MultiBlocListener(
      listeners: [
        BlocListener<SpeakingSessionCubit, SpeakingSessionState>(
          listener: (context, state) {
            if (identical(context.read<SpeakingSessionCubit>(), _session)) {
              _onSession(state);
            }
          },
        ),
        BlocListener<SpeakingRecorderCubit, SpeakingRecorderState>(
          listenWhen: (a, b) => a.phase != b.phase,
          listener: (_, state) => unawaited(_onRecording(state)),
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
              title:
                  BlocSelector<
                    SpeakingHomeCubit,
                    SpeakingHomeState,
                    SpeakingScenario?
                  >(
                    selector: (state) => state.selected,
                    builder: (context, scenario) => Text(
                      scenario == null
                          ? context.l10n.speakingTitle
                          : _title(context, scenario),
                      maxLines: 2,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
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
                            a.localMessage != b.localMessage ||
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
          if (session.activeLoading && session.activeSessions.isEmpty)
            const NexLingoSkeleton(rows: 1)
          else if (session.activeLoading)
            const LinearProgressIndicator(),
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
          NexLingoPrimaryButton(
            buttonKey: const Key('speakingResume'),
            onPressed: _session.resume,
            loading:
                session.phase == SpeakingPhase.starting ||
                session.phase == SpeakingPhase.recovering,
            icon: Icons.restore,
            label: context.l10n.speakingResume,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(
          context.l10n.speakingScenarios,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (state.loading && state.items.isEmpty)
          const NexLingoSkeleton()
        else if (state.loading)
          const LinearProgressIndicator(),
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
            NexLingoPrimaryButton(
              buttonKey: const Key('speakingStart'),
              onPressed: () => _session.start(scenario.id),
              loading: session.phase == SpeakingPhase.starting,
              icon: Icons.mic_none,
              label: context.l10n.speakingStart,
            ),
        ],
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
      key: const Key('speakingTimeline'),
      controller: _scroll,
      padding: const EdgeInsets.all(AppSpacing.space4),
      itemCount: ids.length + 1,
      findChildIndexCallback: (key) {
        if (key is! ValueKey<int>) return null;
        final index = ids.indexOf(key.value);
        return index < 0 ? null : index;
      },
      itemBuilder: (context, index) => index == ids.length
          ? _ConversationTail(onRetry: _session.retryMutation)
          : _SpeakingTurnView(key: ValueKey(ids[index]), turnId: ids[index]),
    );
  }

  Widget _composer(
    BuildContext context,
    SpeakingSessionState session,
    double availableHeight,
  ) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: availableHeight * .46),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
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
                      SpeakingPhase.recovering =>
                        context.l10n.speakingRecovering,
                      SpeakingPhase.retrying => context.l10n.speakingRetrying,
                      SpeakingPhase.ending => context.l10n.speakingEnding,
                      SpeakingPhase.failure => _error(context, session.failure),
                      _ => context.l10n.speakingWaiting,
                    };
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_hintsVisible)
                    BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                      buildWhen: (a, b) =>
                          a.hints != b.hints ||
                          a.hintsLoading != b.hintsLoading ||
                          a.hintsFailure != b.hintsFailure,
                      builder: (context, state) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.space3,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.hintsLoading)
                              const LinearProgressIndicator(),
                            for (final phrase in state.hints)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.space1,
                                ),
                                child: Text(
                                  phrase,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            if (state.hintsLoaded && state.hints.isEmpty)
                              Text(context.l10n.speakingHintsEmpty),
                            if (state.hintsFailure != null)
                              TextButton.icon(
                                onPressed: state.hintsLoading
                                    ? null
                                    : _session.requestHints,
                                icon: const Icon(Icons.refresh),
                                label: Text(context.l10n.speakingRetry),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (recording)
                    Row(
                      children: [
                        Icon(
                          Icons.fiber_manual_record,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Text(_duration(record.duration)),
                        const SizedBox(width: AppSpacing.space3),
                        Expanded(
                          child: SizedBox(
                            height: 24,
                            child: Row(
                              children: List.generate(
                                24,
                                (i) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: Center(
                                      child: Container(
                                        height:
                                            4 +
                                            (i < record.amplitudes.length
                                                ? record.amplitudes[i] * 20
                                                : 0),
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else if (!session.canRecord)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        status,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  if (session.phase == SpeakingPhase.failure &&
                      session.localMessage == null)
                    TextButton.icon(
                      onPressed: _session.retryMutation,
                      icon: const Icon(Icons.refresh),
                      label: Text(context.l10n.speakingCheckStatus),
                    ),
                  if (_session.canLeaveSelection)
                    TextButton.icon(
                      onPressed: () => _finishSelection(confirm: true),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(context.l10n.speakingChooseAnother),
                    ),
                  if (record.failure != null)
                    Text(
                      _error(context, record.failure),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (record.permanentlyDenied)
                    TextButton(
                      onPressed: _recorder.openSettings,
                      child: Text(context.l10n.speakingSettings),
                    ),
                  const SizedBox(height: AppSpacing.space2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (!recording && !preparing)
                        IconButton(
                          tooltip: _textMode
                              ? context.l10n.speakingMic
                              : context.l10n.speakingTextInput,
                          onPressed: () =>
                              setState(() => _textMode = !_textMode),
                          icon: Icon(
                            _textMode
                                ? Icons.mic_none
                                : Icons.keyboard_outlined,
                          ),
                        ),
                      if (recording || preparing)
                        IconButton(
                          tooltip: context.l10n.speakingCancel,
                          onPressed: _recorder.cancel,
                          icon: const Icon(Icons.close),
                        ),
                      Expanded(
                        child: _textMode && !recording && !preparing
                            ? TextField(
                                key: const Key('speakingTextField'),
                                controller: _text,
                                minLines: 1,
                                maxLines: availableHeight < 360 ? 1 : 3,
                                maxLength: 4000,
                                textInputAction: TextInputAction.newline,
                                decoration: InputDecoration(
                                  hintText: context.l10n.speakingTextInput,
                                  counterText: '',
                                ),
                              )
                            : Text(
                                recording
                                    ? context.l10n.speakingListening
                                    : context.l10n.speakingMic,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                      ),
                      if (!recording && !preparing && !_textMode)
                        IconButton(
                          tooltip: context.l10n.speakingHints,
                          onPressed: session.hintsLoading ? null : _showHints,
                          icon: Icon(
                            _hintsVisible
                                ? Icons.lightbulb
                                : Icons.lightbulb_outline,
                          ),
                        ),
                      const SizedBox(width: AppSpacing.space2),
                      if (_textMode && !recording && !preparing)
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _text,
                          builder: (context, value, _) => IconButton.filled(
                            key: const Key('speakingTextSend'),
                            style: IconButton.styleFrom(
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onPrimary,
                            ),
                            tooltip: context.l10n.speakingSend,
                            onPressed:
                                session.canRecord &&
                                    value.text.trim().isNotEmpty
                                ? _sendText
                                : null,
                            icon: const Icon(Icons.send_rounded),
                          ),
                        )
                      else
                        IconButton.filled(
                          key: const Key('speakingMic'),
                          style: IconButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                          ),
                          tooltip: recording
                              ? context.l10n.speakingStop
                              : context.l10n.speakingMic,
                          onPressed: preparing || retrying
                              ? null
                              : recording
                              ? _recorder.stop
                              : session.canRecord
                              ? _recorder.start
                              : null,
                          icon: Icon(
                            recording ? Icons.stop_rounded : Icons.mic,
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
    ),
  );
}

String _duration(Duration value) =>
    '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';

final class _ConversationTail extends StatelessWidget {
  const _ConversationTail({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
    builder: (context, state) {
      final local = state.localMessage;
      final waiting = {
        SpeakingPhase.waiting,
        SpeakingPhase.uploading,
        SpeakingPhase.recovering,
        SpeakingPhase.retrying,
      }.contains(state.phase);
      final target = context.read<SpeakingSessionCubit>().targetAi;
      final hasText =
          target != null &&
          target.transcriptText.isNotEmpty &&
          (local == null || state.session!.turns.last.id != target.id);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.session!.turns.isEmpty)
            const Align(
              alignment: Alignment.centerLeft,
              child: SpeakingMascot(),
            ),
          if (local != null)
            Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: .82,
                child: Container(
                  key: ValueKey('speakingPending-${local.key}'),
                  margin: const EdgeInsets.only(bottom: AppSpacing.space3),
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (local.text != null)
                          Text(
                            local.text!,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                ),
                          )
                        else
                          Row(
                            children: [
                              Icon(
                                Icons.graphic_eq,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              const SizedBox(width: AppSpacing.space2),
                              Text(
                                local.duration == null
                                    ? context.l10n.speakingVoiceMessage
                                    : _duration(local.duration!),
                              ),
                            ],
                          ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          state.phase == SpeakingPhase.failure
                              ? context.l10n.speakingTurnFailed
                              : local.turnId == null
                              ? context.l10n.speakingUploading
                              : context.l10n.speakingAccepted,
                        ),
                        if (state.phase == SpeakingPhase.failure)
                          TextButton(
                            onPressed: onRetry,
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onPrimary,
                            ),
                            child: Text(context.l10n.speakingRetry),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (waiting && (!hasText || state.phase == SpeakingPhase.uploading))
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space3,
                ),
                child: Text(
                  context.l10n.speakingWaiting,
                  key: const Key('speakingTyping'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
        ],
      );
    },
  );
}

final class _SpeakingTurnView extends StatelessWidget {
  const _SpeakingTurnView({required this.turnId, super.key});
  final int turnId;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        SpeakingSessionCubit,
        SpeakingSessionState,
        (SpeakingTurn?, bool, bool)
      >(
        selector: (state) {
          final turns = state.session?.turns.where((t) => t.id == turnId);
          return (
            turns == null || turns.isEmpty ? null : turns.first,
            state.finalTextIds.contains(turnId),
            state.audioReadyIds.contains(turnId),
          );
        },
        builder: (context, selected) {
          final turn = selected.$1;
          if (turn == null) return const SizedBox.shrink();
          final student = turn.speaker == SpeakingRole.student;
          final text = turn.transcriptText;
          final failed = turn.status == SpeakingTurnStatus.failed;
          final colors = Theme.of(context).colorScheme;
          final foreground = student ? colors.onPrimary : colors.onSurface;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space3),
            child: Align(
              alignment: student ? Alignment.centerRight : Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: .82,
                child: Material(
                  color: student ? colors.primary : colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                    side: student
                        ? BorderSide.none
                        : BorderSide(color: colors.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: foreground),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student
                                ? context.l10n.speakingYou
                                : context.l10n.speakingCoach,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: foreground),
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
                            style: Theme.of(
                              context,
                            ).textTheme.bodyLarge?.copyWith(color: foreground),
                          ),
                          if (failed && text.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(context.l10n.speakingTurnFailed),
                            ),
                          if (student)
                            ExpansionTile(
                              textColor: foreground,
                              collapsedTextColor: foreground,
                              iconColor: foreground,
                              collapsedIconColor: foreground,
                              tilePadding: EdgeInsets.zero,
                              title: Text(
                                context.l10n.speakingCorrections,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(color: foreground),
                              ),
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
                                      contentPadding: EdgeInsets.zero,
                                      textColor: foreground,
                                      title: Text(
                                        '${correction.original ?? ''} → ${correction.correction ?? ''}',
                                      ),
                                      subtitle: correction.explanation == null
                                          ? null
                                          : Text(correction.explanation!),
                                    ),
                                  for (final suggestion
                                      in turn.vocabularySuggestions)
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      textColor: foreground,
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
                                  style: TextButton.styleFrom(
                                    foregroundColor: foreground,
                                  ),
                                  onPressed: context
                                      .read<SpeakingSessionCubit>()
                                      .reconcile,
                                  icon: const Icon(Icons.refresh),
                                  label: Text(context.l10n.speakingCheckStatus),
                                ),
                              ],
                            ),
                          BlocBuilder<
                            SpeakingSessionCubit,
                            SpeakingSessionState
                          >(
                            builder: (context, state) {
                              final owner = context
                                  .read<SpeakingSessionCubit>();
                              final hasFailure =
                                  turn.status == SpeakingTurnStatus.failed ||
                                  turn.audioStatus ==
                                      SpeakingAudioStatus.failed ||
                                  turn.evaluationStatus ==
                                      SpeakingEvaluationStatus.failed;
                              final greeting =
                                  turn.id == state.session?.greetingTurnId;
                              if (!hasFailure &&
                                  !(greeting &&
                                      state.phase == SpeakingPhase.retrying)) {
                                return const SizedBox.shrink();
                              }
                              return TextButton.icon(
                                key: greeting
                                    ? const Key('speakingRetryProcessing')
                                    : ValueKey('speakingRetryTurn-${turn.id}'),
                                style: TextButton.styleFrom(
                                  foregroundColor: student
                                      ? foreground
                                      : colors.primary,
                                ),
                                onPressed: owner.canRetryTurn(turn.id)
                                    ? () =>
                                          owner.retryProcessing(turnId: turn.id)
                                    : null,
                                icon: const Icon(Icons.replay),
                                label: Text(
                                  context.l10n.speakingRetryProcessing,
                                ),
                              );
                            },
                          ),
                          if (!student &&
                              selected.$2 &&
                              !failed &&
                              !selected.$3 &&
                              turn.audioStatus == SpeakingAudioStatus.pending)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(context.l10n.speakingAudioPending),
                            ),
                          if (!student &&
                              turn.audioStatus == SpeakingAudioStatus.failed)
                            Text(
                              context.l10n.speakingAudioUnavailable,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          if (!student &&
                              !failed &&
                              (turn.audioStatus == SpeakingAudioStatus.ready ||
                                  selected.$3))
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
                                    (audio.phase ==
                                            SpeakingPlaybackPhase.playing ||
                                        audio.phase ==
                                            SpeakingPlaybackPhase.loading);
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (audio.turnId == turn.id &&
                                        audio.phase ==
                                            SpeakingPlaybackPhase.failure)
                                      Text(
                                        context.l10n.speakingAudioUnavailable,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    Align(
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
                                                          .read<
                                                            SpeakingSessionCubit
                                                          >()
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
                                    ),
                                  ],
                                );
                              },
                            ),
                        ],
                      ),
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
