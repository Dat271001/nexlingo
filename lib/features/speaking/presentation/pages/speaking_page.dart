import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../../domain/repositories/translation_service.dart';
import '../bloc/speaking_audio_cubit.dart';
import '../bloc/speaking_cleanup.dart';
import '../bloc/speaking_home_cubit.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import '../bloc/speaking_translation_cubit.dart';
import '../widgets/speaking_message.dart';
import '../widgets/speaking_session_cards.dart';
import '../widgets/speaking_voice_composer.dart';
import 'speaking_report_view.dart';

enum _SpeakingExitAction { stay, leave, end }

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
    this.createTranslationService,
    this.studentName = '',
    this.studentAvatarUrl,
    this.initialScenarioId,
    super.key,
  });
  final SpeakingRepository repository;
  final SpeakingJournal journal;
  final AudioRecordingRepository recorder;
  final AudioPlaybackRepository player;
  final PermissionRepository permissions;
  final TranslationService Function()? createTranslationService;
  final String studentName;
  final String? studentAvatarUrl;
  final int? initialScenarioId;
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
  late final _translations = SpeakingTranslationCubit(
    widget.createTranslationService?.call(),
  );
  bool _scenarioOpening = false, _conflictOpen = false;
  SpeakingSessionState? _previousSession;
  bool _leaving = false, _newResponse = false, _foreground = true;
  bool _scrollingLatest = false;
  bool _hintsVisible = false;
  bool _leavePromptOpen = false, _resourcesDetached = false;
  bool _endFromBackPending = false;
  bool _reportsOpening = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    await Future.wait([_home.load(), _session.initialize()]);
    final id = widget.initialScenarioId;
    if (!mounted || id == null) return;
    while (_scenario(id) == null &&
        _home.state.hasMore &&
        _home.state.failure == null) {
      final previousPage = _home.state.page;
      await _home.load(more: true);
      if (!mounted) return;
      if (_home.state.page <= previousPage) break;
    }
    final scenario = _scenario(id);
    if (scenario == null) {
      AppNotification.showError(message: context.l10n.todayPlanUnavailable);
      return;
    }
    await _openScenario(scenario);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_leaving || _reportsOpening) return;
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

  bool get _inConversation =>
      _session.state.session != null ||
      _session.state.phase == SpeakingPhase.starting ||
      _session.state.phase == SpeakingPhase.recovering;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeResources();
    _scroll.dispose();
    super.dispose();
  }

  void _disposeResources() {
    if (_resourcesDetached) return;
    _resourcesDetached = true;
    unawaited(speakingCleanup(_session.close));
    unawaited(speakingCleanup(_recorder.close));
    unawaited(speakingCleanup(_audio.close));
    unawaited(speakingCleanup(_home.close));
    unawaited(speakingCleanup(_translations.close));
  }

  Future<void> _leave() async {
    if (_leaving || _leavePromptOpen) return;
    _leavePromptOpen = true;
    final active = _inConversation;
    final session = _session;
    var chosen = false;
    void choose(BuildContext sheetContext, _SpeakingExitAction action) {
      if (chosen) return;
      chosen = true;
      Navigator.pop(sheetContext, action);
    }

    final action = active && !session.state.showsReport
        ? await showNexLingoBottomSheet<_SpeakingExitAction>(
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
                    const SizedBox(height: AppSpacing.space3),
                    Text(
                      session.state.session?.studentTurnCount == 0
                          ? context.l10n.speakingEndEmptyConfirm
                          : context.l10n.speakingEndSpokenConfirm,
                    ),
                    const SizedBox(height: AppSpacing.space5),
                    NexLingoPrimaryButton(
                      buttonKey: const Key('speakingKeepPracticing'),
                      label: context.l10n.speakingStay,
                      icon: Icons.play_arrow_rounded,
                      onPressed: () =>
                          choose(sheetContext, _SpeakingExitAction.stay),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    OutlinedButton.icon(
                      key: const Key('speakingConfirmLeave'),
                      onPressed: () =>
                          choose(sheetContext, _SpeakingExitAction.leave),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(context.l10n.speakingLeave),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                      bloc: session,
                      builder: (_, _) =>
                          BlocBuilder<
                            SpeakingRecorderCubit,
                            SpeakingRecorderState
                          >(
                            bloc: _recorder,
                            buildWhen: (a, b) => a.phase != b.phase,
                            builder: (_, _) => TextButton.icon(
                              key: const Key('speakingConfirmEnd'),
                              style: TextButton.styleFrom(
                                foregroundColor: Theme.of(
                                  sheetContext,
                                ).colorScheme.error,
                              ),
                              onPressed: _canEndFromBack && !_endFromBackPending
                                  ? () => choose(
                                      sheetContext,
                                      _SpeakingExitAction.end,
                                    )
                                  : null,
                              icon: const Icon(Icons.stop_circle_outlined),
                              label: Text(context.l10n.speakingEnd),
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          )
        : _SpeakingExitAction.leave;
    _leavePromptOpen = false;
    if (!mounted || !identical(session, _session)) return;
    if (action == _SpeakingExitAction.end) {
      await _end();
      return;
    }
    if (action != _SpeakingExitAction.leave) return;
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
    setState(() {
      _session = _createSession();
      _previousSession = null;
      _newResponse = false;
      _scrollingLatest = false;
      _hintsVisible = false;
    });
    unawaited(_session.initialize());
  }

  Future<void> _openReports(String path) async {
    if (_reportsOpening || _leaving) return;
    _reportsOpening = true;
    final owner = _session;
    unawaited(owner.suspend());
    try {
      await context.push(path);
    } finally {
      _reportsOpening = false;
      if (mounted && identical(owner, _session)) unawaited(owner.foreground());
    }
  }

  bool get _canEndFromBack =>
      _session.canEnd &&
      !{
        SpeakingRecordPhase.recording,
        SpeakingRecordPhase.preparing,
        SpeakingRecordPhase.stopping,
      }.contains(_recorder.state.phase);

  Future<void> _end() async {
    if (!_canEndFromBack || _endFromBackPending) return;
    _endFromBackPending = true;
    final session = _session;
    try {
      unawaited(speakingCleanup(_audio.stop));
      if (mounted && identical(session, _session) && _canEndFromBack) {
        await session.endSession();
      }
    } finally {
      _endFromBackPending = false;
    }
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
    // A queued state may precede a newer recovery/report snapshot.
    if (_leaving || !mounted || !identical(state, _session.state)) return;
    final previous = _previousSession;
    _previousSession = state;
    if (previous?.endingWithoutStudentTurns == true && state.session == null) {
      _home.select(null);
    }
    if (_hintsVisible &&
        (state.session?.id != previous?.session?.id ||
            state.phase != SpeakingPhase.ready)) {
      setState(() => _hintsVisible = false);
    }
    if (state.showsReport || state.phase == SpeakingPhase.ending) {
      unawaited(speakingCleanup(_audio.stop));
      unawaited(speakingCleanup(_recorder.cancel));
      return;
    }
    final target = _session.targetAi;
    if (_foreground &&
        state.session != null &&
        target != null &&
        (state.audioReadyIds.contains(target.id) ||
            (target.status == SpeakingTurnStatus.completed &&
                target.audioStatus == SpeakingAudioStatus.ready))) {
      if (_recorder.state.phase != SpeakingRecordPhase.recording &&
          _recorder.state.phase != SpeakingRecordPhase.preparing &&
          _recorder.state.phase != SpeakingRecordPhase.stopping) {
        unawaited(_audio.autoplay(state.session!.id, target.id));
      }
    }
    final sent =
        state.localMessage != null &&
        previous?.localMessage?.key != state.localMessage!.key;
    final changed =
        !identical(previous?.session?.turns, state.session?.turns) ||
        previous?.localMessage != state.localMessage ||
        (_hintsVisible && previous?.hintsLoading != state.hintsLoading);
    if (!sent && !changed) return;
    if (_scrollingLatest) return;
    if (sent || !_scroll.hasClients || _scroll.position.extentAfter < 100) {
      unawaited(_scrollLatest());
    } else if (!_newResponse) {
      setState(() => _newResponse = true);
    }
  }

  void _toggleHints() {
    setState(() => _hintsVisible = !_hintsVisible);
    if (!_hintsVisible) return;
    unawaited(_scrollLatest());
    if (!_session.state.hintsLoaded) unawaited(_session.requestHints());
  }

  Future<void> _scrollLatest() async {
    if (_scrollingLatest || _leaving) return;
    final session = _session;
    _scrollingLatest = true;
    setState(() => _newResponse = false);
    try {
      // Lazy variable-height turns refine their scroll extent after layout.
      for (var pass = 0; pass < 32; pass++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted ||
            _leaving ||
            !identical(session, _session) ||
            !_scroll.hasClients) {
          return;
        }
        if (_scroll.position.extentAfter < 1) break;
        if (pass == 0 && !MediaQuery.disableAnimationsOf(context)) {
          await _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: kThemeAnimationDuration,
            curve: Curves.easeOutCubic,
          );
        } else {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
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
    if (_hintsVisible &&
        (state.phase == SpeakingRecordPhase.preparing ||
            state.phase == SpeakingRecordPhase.recording)) {
      setState(() => _hintsVisible = false);
    }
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
      BlocProvider.value(value: _translations),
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
            appBar: nexLingoAppBar(
              context,
              leading: BackButton(onPressed: _leave),
              actions: [
                BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                  buildWhen: (a, b) =>
                      a.session != b.session || a.phase != b.phase,
                  builder: (context, state) =>
                      state.session == null &&
                          state.phase != SpeakingPhase.starting &&
                          state.phase != SpeakingPhase.recovering
                      ? IconButton(
                          key: const Key('speakingHistoryAction'),
                          tooltip: context.l10n.speakingHistoryTitle,
                          icon: const Icon(Icons.history_rounded),
                          onPressed: () =>
                              _openReports(AppRoutes.speakingHistory),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
              title: BlocBuilder<SpeakingHomeCubit, SpeakingHomeState>(
                builder: (context, home) =>
                    BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                      buildWhen: (a, b) =>
                          a.session?.scenarioId != b.session?.scenarioId ||
                          a.showsReport != b.showsReport,
                      builder: (context, state) => Text(
                        state.showsReport
                            ? context.l10n.speakingReport
                            : speakingScenarioTitle(
                                context,
                                _scenario(state.session?.scenarioId),
                              ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
              ),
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
                            a.activeLoaded != b.activeLoaded ||
                            a.requiresRecovery != b.requiresRecovery ||
                            a.switching != b.switching ||
                            a.failure != b.failure ||
                            a.reportRefreshing != b.reportRefreshing ||
                            a.reportPollingPaused != b.reportPollingPaused ||
                            a.pendingEnd != b.pendingEnd ||
                            a.pendingInput != b.pendingInput ||
                            a.localMessage != b.localMessage ||
                            a.hintsLoading != b.hintsLoading ||
                            a.activeLoading != b.activeLoading ||
                            a.activeFailure != b.activeFailure ||
                            a.activeSessions != b.activeSessions ||
                            (b.showsReport && a.session != b.session) ||
                            a.session?.status != b.session?.status ||
                            !listEquals(
                              a.session?.turns.map((e) => e.id).toList(),
                              b.session?.turns.map((e) => e.id).toList(),
                            ),
                        builder: (context, state) => state.session == null
                            ? _selection(context, state)
                            : state.showsReport
                            ? SpeakingReportView(
                                session: state.session!,
                                refreshing:
                                    state.reportRefreshing ||
                                    state.phase == SpeakingPhase.ending ||
                                    state.phase == SpeakingPhase.retrying,
                                ending: state.phase == SpeakingPhase.ending,
                                failureMessage: state.failure == null
                                    ? null
                                    : state.failure?.code ==
                                              AppErrorCode.timeout &&
                                          state.session?.status ==
                                              SpeakingSessionStatus.evaluating
                                    ? context.l10n.speakingEvaluationDelayed
                                    : _error(context, state.failure),
                                onRefresh: _session.refreshReport,
                                onRetry: _session.canRetrySession
                                    ? () => _session.retryProcessing()
                                    : null,
                                onRetryEnd:
                                    state.endRequested &&
                                        state.failure != null &&
                                        state.session?.status ==
                                            SpeakingSessionStatus.ongoing
                                    ? _session.retryMutation
                                    : null,
                              )
                            : LayoutBuilder(
                                builder: (context, constraints) => Column(
                                  children: [
                                    _taskHeader(context, state),
                                    if (state.pendingEnd)
                                      Padding(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.space3,
                                        ),
                                        child: Text(
                                          context.l10n.speakingEndQueued,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                        ),
                                      ),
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

  SpeakingScenario? _scenario(int? id) {
    final matches = _home.state.items.where((s) => s.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> _openScenario(SpeakingScenario scenario) async {
    if (_scenarioOpening || _conflictOpen) return;
    _scenarioOpening = true;
    final owner = _session;
    _home.select(scenario);
    try {
      var active = owner.state.resumeCandidate;
      if (active != null) {
        if (active.scenarioId == scenario.id) {
          await owner.resumeSpeakingSession(active.sessionId);
        } else {
          await _showConflict(scenario, active);
        }
        return;
      }
      if (!owner.state.activeLoaded || owner.state.activeLoading) {
        AppNotification.showWarning(
          message: context.l10n.speakingCheckingActive,
        );
        await owner.loadActive();
        return;
      }
      if (owner.state.requiresRecovery) {
        await showNexLingoDialog(
          context: context,
          title: context.l10n.speakingTitle,
          message: context.l10n.speakingRecoveryNeeded,
          primaryLabel: context.l10n.speakingRetry,
          secondaryLabel: context.l10n.speakingDismiss,
        ).then((result) async {
          if (result == NexLingoDialogResult.primary &&
              mounted &&
              identical(owner, _session)) {
            await owner.recoverPrevious();
          }
        });
        return;
      }
      await owner.start(scenario.id);
      if (!mounted || !identical(owner, _session)) return;
      active = owner.state.resumeCandidate;
      if (owner.state.session == null && active != null) {
        await _showConflict(scenario, active);
      }
    } finally {
      _scenarioOpening = false;
    }
  }

  Future<void> _showConflict(
    SpeakingScenario scenario,
    SpeakingResumeCandidate active,
  ) async {
    _conflictOpen = true;
    final owner = _session;
    owner.logConflict(active.sessionId);
    try {
      final action = await showNexLingoBottomSheet<SpeakingConflictChoice>(
        context: context,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => SpeakingConflictSheet(
          cubit: owner,
          current: active,
          scenarios: _home.state.items,
          nextScenarioId: scenario.id,
        ),
      );
      if (!mounted || !identical(owner, _session)) return;
      if (action?.action == SpeakingConflictAction.resume) {
        await owner.resumeSpeakingSession(action!.sessionId);
      }
    } finally {
      _conflictOpen = false;
    }
  }

  Widget _selection(
    BuildContext context,
    SpeakingSessionState session,
  ) => BlocBuilder<SpeakingHomeCubit, SpeakingHomeState>(
    builder: (context, state) {
      final busy =
          session.switching ||
          session.phase == SpeakingPhase.starting ||
          session.phase == SpeakingPhase.recovering;
      return ListView(
        padding: ContentConstraints.pagePadding(
          MediaQuery.sizeOf(context).width,
        ),
        children: [
          if (session.activeFailure != null)
            _notice(
              context,
              _error(context, session.activeFailure),
              _session.loadActive,
            ),
          if (session.resumeCandidate case final active?) ...[
            SpeakingSessionCard(
              session: active,
              scenario: _scenario(active.scenarioId),
              loading: busy || session.activeLoading,
              onPressed: () => _session.resumeSpeakingSession(active.sessionId),
            ),
            const SizedBox(height: AppSpacing.space5),
          ],
          for (final active
              in session.activeSessions
                  .where(
                    (s) =>
                        s.status == SpeakingSessionStatus.evaluating ||
                        s.status == SpeakingSessionStatus.evaluationFailed,
                  )
                  .take(1))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space4),
              child: NexLingoCard(
                child: ListTile(
                  key: ValueKey('speakingOpenReport-${active.id}'),
                  leading: Icon(
                    Icons.assessment_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    active.status == SpeakingSessionStatus.evaluating
                        ? context.l10n.speakingEvaluationTitle
                        : context.l10n.speakingEvaluationFailed,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    speakingScenarioTitle(
                      context,
                      _scenario(active.scenarioId),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: busy
                      ? null
                      : () => _openReports(AppRoutes.speakingReport(active.id)),
                ),
              ),
            ),
          Text(
            context.l10n.speakingAllScenarios,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.space3),
          if (state.loading && state.items.isEmpty)
            const NexLingoSkeleton()
          else if (state.loading)
            const LinearProgressIndicator(),
          if (state.failure != null)
            _notice(context, context.l10n.speakingError, () => _home.load()),
          if (!state.loading && state.items.isEmpty && state.failure == null)
            Text(context.l10n.speakingEmpty),
          for (final scenario in state.items)
            SpeakingScenarioCard(
              scenario: scenario,
              loading: busy && state.selected?.id == scenario.id,
              onPressed: busy ? null : () => _openScenario(scenario),
            ),
          if (state.hasMore && !state.loading)
            TextButton(
              onPressed: () => _home.load(more: true),
              child: Text(context.l10n.speakingLoadMore),
            ),
          if (session.failure != null)
            _notice(
              context,
              _error(context, session.failure),
              _session.retrySelection,
            ),
        ],
      );
    },
  );

  Widget _taskHeader(BuildContext context, SpeakingSessionState state) {
    final scenario = _scenario(state.session?.scenarioId);
    if (scenario == null) return const SizedBox.shrink();
    return TextButton.icon(
      key: const Key('speakingTask'),
      icon: const Icon(Icons.info_outline),
      label: Text(context.l10n.speakingTask),
      onPressed: () => showNexLingoBottomSheet<void>(
        context: context,
        builder: (context) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  speakingScenarioTitle(context, scenario),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (scenario.aiRoleName case final role?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.space3),
                    child: Text(role),
                  ),
                if (scenario.contextDescription case final description?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.space3),
                    child: Text(description),
                  ),
                if (scenario.goalDescription case final goal?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.space3),
                    child: Text(
                      goal,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _conversation(BuildContext context, SpeakingSessionState state) {
    final ids = state.session!.turns.map((e) => e.id).toList();
    final avatar = _scenario(state.session?.scenarioId)?.aiRoleAvatarUrl;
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
          ? SpeakingConversationTail(
              showHints: _hintsVisible,
              aiAvatarUrl: avatar,
              studentAvatarUrl: widget.studentAvatarUrl,
              studentName: widget.studentName,
            )
          : SpeakingTurnView(
              key: ValueKey(ids[index]),
              turnId: ids[index],
              aiAvatarUrl: avatar,
              studentAvatarUrl: widget.studentAvatarUrl,
              studentName: widget.studentName,
            ),
    );
  }

  Widget _composer(
    BuildContext context,
    SpeakingSessionState session,
    double availableHeight,
  ) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: availableHeight * .46),
    child: SpeakingVoiceComposer(
      session: session,
      hintsVisible: _hintsVisible,
      onToggleHints: _toggleHints,
      failureText: _error(context, session.failure),
      onChooseAnother: () => _finishSelection(confirm: true),
    ),
  );
}

Widget _notice(BuildContext context, String message, VoidCallback retry) =>
    AppErrorFeedback(
      message: message,
      retryLabel: context.l10n.speakingRetry,
      onRetry: retry,
      child: TextButton.icon(
        onPressed: retry,
        icon: const Icon(Icons.refresh),
        label: Text(context.l10n.speakingRetry),
      ),
    );
String _error(BuildContext context, AppFailure? failure) {
  if (failure?.code == AppErrorCode.timeout) {
    return context.l10n.speakingResponseDelayed;
  }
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
