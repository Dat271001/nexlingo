import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/custom_scenario.dart';
import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/custom_scenario_repository.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../../domain/repositories/translation_service.dart';
import '../bloc/custom_scenario_cubit.dart';
import '../bloc/speaking_audio_cubit.dart';
import '../bloc/speaking_cleanup.dart';
import '../bloc/speaking_home_cubit.dart';
import '../bloc/speaking_performance.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import '../bloc/speaking_translation_cubit.dart';
import '../widgets/custom_scenario_widgets.dart';
import '../widgets/speaking_discovery.dart';
import '../widgets/speaking_error_feedback.dart';
import '../widgets/speaking_message.dart';
import '../widgets/speaking_session_cards.dart';
import '../widgets/speaking_task_sheet.dart';
import '../widgets/speaking_voice_composer.dart';
import 'custom_scenario_pages.dart';
import 'speaking_report_view.dart';
import 'speaking_scenario_detail_page.dart';

enum _SpeakingExitAction { leave, end }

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
    this.onAssignmentCompleted,
    this.assignmentCreatedAt,
    this.customScenario = false,
    this.initialMine = false,
    this.customRepository,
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
  final Future<Result<void>> Function(int resultRefId)? onAssignmentCompleted;
  final DateTime? assignmentCreatedAt;
  final bool customScenario;
  final bool initialMine;
  final CustomScenarioRepository? customRepository;
  @override
  State<SpeakingPage> createState() => _SpeakingPageState();
}

final class _SpeakingPageState extends State<SpeakingPage>
    with WidgetsBindingObserver {
  late final _home = SpeakingHomeCubit(widget.repository);
  late final _custom = widget.customRepository?.scoped();
  late final _owned = widget.customRepository == null
      ? null
      : CustomScenarioCubit(widget.customRepository!);
  final _customScenarios = <int, SpeakingScenario>{};
  final _metadataRequests = <int>{};
  final _assignmentResultsSubmitted = <int>{};
  final _assignmentExcludedSessions = <int>{};
  late bool _discoveryMine = widget.initialMine;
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
  SpeakingPerformance? _openingPerformance;
  bool _leaving = false, _newResponse = false, _foreground = true;
  bool _scrollingLatest = false;
  bool _followingLatest = true, _userScrolling = false;
  bool _hintsVisible = false;
  bool _leavePromptOpen = false, _resourcesDetached = false;
  bool _endFromBackPending = false;
  bool _reportsOpening = false;
  int _scrollGesture = 0;
  final _banner = SpeakingBannerController();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_audio.prepare());
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    await Future.wait([_home.load(), _session.initialize()]);
    final id = widget.initialScenarioId;
    if (!mounted || id == null) return;
    if (widget.customScenario && _custom != null) {
      final result = await _custom.detail(id);
      if (!mounted) return;
      if (result.isFailure) {
        showScenarioFailure(context, result.failureOrNull);
        return;
      }
      final scenario = result.dataOrNull!.speakingScenario;
      _customScenarios[id] = scenario;
      await _openScenario(scenario);
      return;
    }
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
      _showBanner('scenario', context.l10n.todayPlanUnavailable);
      return;
    }
    await _openScenario(scenario);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_leaving || _reportsOpening) return;
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      unawaited(_audio.prepare());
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
    _custom?.cancel();
    unawaited(_owned?.close());
    _dismissBanner();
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
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Text(context.l10n.speakingLeaveMessage),
                    const SizedBox(height: AppSpacing.space5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('speakingConfirmLeave'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space2,
                                vertical: AppSpacing.space3,
                              ),
                              minimumSize: const Size(
                                0,
                                AppMetrics.touchTarget,
                              ),
                            ),
                            onPressed: () =>
                                choose(sheetContext, _SpeakingExitAction.leave),
                            child: Text(
                              context.l10n.speakingLeave,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child:
                              BlocBuilder<
                                SpeakingSessionCubit,
                                SpeakingSessionState
                              >(
                                bloc: session,
                                builder: (_, _) =>
                                    BlocBuilder<
                                      SpeakingRecorderCubit,
                                      SpeakingRecorderState
                                    >(
                                      bloc: _recorder,
                                      buildWhen: (a, b) => a.phase != b.phase,
                                      builder: (_, _) => FilledButton.tonal(
                                        key: const Key('speakingConfirmEnd'),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Theme.of(
                                            sheetContext,
                                          ).colorScheme.primaryContainer,
                                          foregroundColor: Theme.of(
                                            sheetContext,
                                          ).colorScheme.primary,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.space2,
                                            vertical: AppSpacing.space3,
                                          ),
                                          minimumSize: const Size(
                                            0,
                                            AppMetrics.touchTarget,
                                          ),
                                        ),
                                        onPressed:
                                            _canEndFromBack &&
                                                !_endFromBackPending
                                            ? () => choose(
                                                sheetContext,
                                                _SpeakingExitAction.end,
                                              )
                                            : null,
                                        child: Text(
                                          context.l10n.speakingEnd,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                              ),
                        ),
                      ],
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
    _translations.clear();
    _dismissBanner();
    _home.select(null);
    setState(() {
      _session = _createSession();
      _openingPerformance = null;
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

  void _onSession(SpeakingSessionState state) {
    // A queued state may precede a newer recovery/report snapshot.
    if (_leaving || !mounted || !identical(state, _session.state)) return;
    final previous = _previousSession;
    _previousSession = state;
    final completed = state.session;
    if (state.phase == SpeakingPhase.report &&
        completed?.hasGeneratedReport == true &&
        widget.onAssignmentCompleted != null &&
        !_assignmentExcludedSessions.contains(completed?.id) &&
        _assignmentResultsSubmitted.add(completed!.id)) {
      unawaited(_submitAssignmentResult(completed.id));
    }
    final scenarioId = state.session?.scenarioId;
    if (state.session?.turns.any((turn) => turn.transcriptText.isNotEmpty) ==
            true &&
        _openingPerformance != null) {
      final performance = _openingPerformance!;
      _openingPerformance = null;
      performance.mark('confirmed_text_available');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(_session.state.session, state.session)) {
          performance.mark('confirmed_text_rendered');
        }
      });
    }
    if (scenarioId != null &&
        state.session?.studentTurnLimit != null &&
        _scenario(scenarioId) == null &&
        _custom != null &&
        _metadataRequests.add(scenarioId)) {
      unawaited(
        _custom.detail(scenarioId).then((result) {
          if (!mounted || _resourcesDetached || result.isFailure) return;
          setState(
            () => _customScenarios[scenarioId] =
                result.dataOrNull!.speakingScenario,
          );
        }),
      );
    }
    if (previous?.session != null &&
        previous?.session?.id != state.session?.id) {
      _followingLatest = true;
      _translations.clear();
      unawaited(speakingCleanup(_audio.stop));
    }
    if (state.phase == SpeakingPhase.recovering &&
        (state.failure?.code == AppErrorCode.networkUnavailable ||
            state.failure?.code == AppErrorCode.timeout)) {
      _showBanner('connection', context.l10n.speakingConnectionInterrupted);
    } else if ((state.phase == SpeakingPhase.ready &&
            previous?.phase != SpeakingPhase.ready) ||
        state.showsReport) {
      _dismissBanner();
    }
    if (state.session != null &&
        !state.showsReport &&
        state.failure != null &&
        state.phase != SpeakingPhase.recovering &&
        (state.failure != previous?.failure ||
            state.phase != previous?.phase ||
            previous?.restoring == true)) {
      _showBanner(
        'session',
        _error(context, state.failure),
        actionLabel: context.l10n.speakingRetry,
        onAction: state.canRecord
            ? () => unawaited(_recorder.start())
            : _retryConversation,
      );
    }
    if (state.turnLimitReached &&
        previous?.turnLimitReached != true &&
        state.failure != null) {
      _showBanner('turnLimit', context.l10n.speakingTurnLimit);
    }
    if (state.hintsFailure != null &&
        state.hintsFailure != previous?.hintsFailure) {
      _showBanner('hints', _error(context, state.hintsFailure));
    }
    if (state.activeFailure != null &&
        state.activeFailure != previous?.activeFailure) {
      _showBanner('active', _error(context, state.activeFailure));
    }
    if (state.session == null &&
        state.failure != null &&
        state.failure != previous?.failure) {
      _showBanner('selection', _error(context, state.failure));
    }
    final failedAudio = state.session?.turns.where(
      (turn) =>
          turn.audioStatus == SpeakingAudioStatus.failed &&
          !(previous?.session?.turns.any(
                (old) =>
                    old.id == turn.id &&
                    old.audioStatus == SpeakingAudioStatus.failed,
              ) ??
              false),
    );
    if (state.phase != SpeakingPhase.failure &&
        failedAudio?.isNotEmpty == true) {
      _showBanner(
        'audio-${failedAudio!.last.id}',
        context.l10n.speakingAudioUnavailable,
      );
    }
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
        target.status != SpeakingTurnStatus.failed &&
        (state.audioReadyIds.contains(target.id) ||
            target.audioStatus == SpeakingAudioStatus.ready)) {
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
    if (_followingLatest ||
        !_scroll.hasClients ||
        _scroll.position.extentAfter < 100) {
      unawaited(_scrollLatest());
    } else if (!_newResponse) {
      setState(() => _newResponse = true);
    }
  }

  Future<void> _submitAssignmentResult(int resultRefId) async {
    if (_predatesAssignment(_session.state.session?.startedAt)) {
      AppNotification.showWarning(message: context.l10n.assignmentNewSession);
      return;
    }
    final result = await widget.onAssignmentCompleted!(resultRefId);
    if (!mounted || result.isSuccess) return;
    _showBanner('assignment', context.l10n.roundSubmitFailure);
  }

  bool _predatesAssignment(String? startedAt) {
    final date = DateTime.tryParse(startedAt ?? '');
    return date != null &&
        widget.assignmentCreatedAt != null &&
        date.isBefore(widget.assignmentCreatedAt!);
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
    final gesture = _scrollGesture;
    _scrollingLatest = true;
    _followingLatest = true;
    setState(() => _newResponse = false);
    try {
      // Lazy variable-height turns refine their scroll extent after layout.
      for (var pass = 0; pass < 32; pass++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted ||
            _leaving ||
            gesture != _scrollGesture ||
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
      _showBanner(
        'recording',
        state.permanentlyDenied
            ? context.l10n.speakingPermission
            : state.failure?.cause is SpeakingError
            ? _error(context, state.failure)
            : context.l10n.speakingMicrophoneUnavailable,
        actionLabel: state.permanentlyDenied
            ? context.l10n.speakingSettings
            : context.l10n.speakingRetry,
        onAction: () {
          if (!_session.state.canRecord || _leaving) return;
          unawaited(
            state.permanentlyDenied
                ? _recorder.openSettings()
                : _recorder.start(),
          );
        },
      );
    } else if (state.phase == SpeakingRecordPhase.preparing ||
        state.phase == SpeakingRecordPhase.recording) {
      _dismissBanner();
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

  void _showBanner(
    String issue,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    if (!mounted || _leaving) return;
    _banner.show(
      context,
      issue: issue,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      messenger:
          ModalRoute.of(context)?.isCurrent == false &&
              (issue == 'selection' || issue == 'scenario' || issue == 'active')
          ? null
          : _messengerKey.currentState,
    );
  }

  void _dismissBanner() => _banner.dismiss();

  void _retryConversation() {
    if (_leaving || _session.isClosed) return;
    _dismissBanner();
    final target = _session.targetAi;
    unawaited(
      target != null && _session.canRetryTurn(target.id)
          ? _session.retryProcessing(turnId: target.id)
          : _session.retryMutation(),
    );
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
        BlocListener<SpeakingHomeCubit, SpeakingHomeState>(
          listenWhen: (previous, next) =>
              next.failure != null && next.failure != previous.failure,
          listener: (context, state) =>
              _showBanner('scenarios', context.l10n.speakingError),
        ),
        BlocListener<SpeakingAudioCubit, SpeakingAudioState>(
          listener: (context, state) {
            if (state.phase == SpeakingPlaybackPhase.failure) {
              _showBanner(
                'audio-${state.turnId}',
                context.l10n.speakingAudioUnavailable,
              );
            }
          },
        ),
        BlocListener<
          SpeakingTranslationCubit,
          Map<SpeakingTranslationKey, SpeakingTranslationState>
        >(
          listenWhen: (previous, next) => next.entries.any(
            (entry) =>
                entry.value.failed && previous[entry.key]?.failed != true,
          ),
          listener: (context, state) => _showBanner(
            'translation',
            context.l10n.speakingTranslationFailed,
          ),
        ),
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
      child: ScaffoldMessenger(
        key: _messengerKey,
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
                              : state.session == null
                              ? context.l10n.scenarioDiscovery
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
                              a.restoring != b.restoring ||
                              a.turnLimitReached != b.turnLimitReached ||
                              a.session?.studentTurnLimit !=
                                  b.session?.studentTurnLimit ||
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
                          builder: (context, state) => _recovery(
                            context,
                            state,
                            state.session == null
                                ? _selection(context, state)
                                : state.showsReport
                                ? SpeakingReportView(
                                    session: state.session!,
                                    pollingPaused: state.reportPollingPaused,
                                    refreshing:
                                        state.reportRefreshing ||
                                        state.phase == SpeakingPhase.ending ||
                                        state.phase == SpeakingPhase.retrying,
                                    ending:
                                        state.phase == SpeakingPhase.ending ||
                                        (state.pendingEnd &&
                                            state.failure == null),
                                    failureMessage: state.failure == null
                                        ? null
                                        : state.failure?.code ==
                                                  AppErrorCode.timeout &&
                                              state.session?.status ==
                                                  SpeakingSessionStatus
                                                      .evaluating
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
                                        Expanded(
                                          child: Stack(
                                            children: [
                                              Positioned.fill(
                                                child: _conversation(
                                                  context,
                                                  state,
                                                ),
                                              ),
                                              if (_newResponse)
                                                Positioned(
                                                  right: AppSpacing.space3,
                                                  bottom: AppSpacing.space2,
                                                  child: IconButton.filledTonal(
                                                    key: const Key(
                                                      'speakingLatest',
                                                    ),
                                                    onPressed: _scrollLatest,
                                                    tooltip: context
                                                        .l10n
                                                        .speakingNewResponse,
                                                    icon: const Icon(
                                                      Icons.arrow_downward,
                                                    ),
                                                  ),
                                                ),
                                            ],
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
      ),
    ),
  );

  SpeakingScenario? _scenario(int? id) {
    if (_customScenarios.containsKey(id)) return _customScenarios[id];
    final matches = _home.state.items.where((s) => s.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> _openScenario(SpeakingScenario scenario) async {
    if (_scenarioOpening || _conflictOpen) return;
    setState(() => _scenarioOpening = true);
    final owner = _session;
    final performance = SpeakingPerformance('scenario_selection');
    _home.select(scenario);
    try {
      await owner.loadActive();
      if (!mounted || !identical(owner, _session) || _leaving) return;
      if (!owner.state.activeLoaded || owner.state.activeFailure != null) {
        return;
      }
      final active = owner.state.resumeCandidate;
      if (active != null) {
        await _showConflict(scenario, active);
        return;
      }
      if (owner.state.requiresRecovery) {
        await owner.recoverPrevious();
        return;
      }
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) performance.mark('detail_rendered');
            });
            return SpeakingScenarioDetailPage(
              scenario: scenario,
              onPrepare: () => _prepareScenario(owner, scenario),
            );
          },
        ),
      );
    } finally {
      if (mounted) setState(() => _scenarioOpening = false);
    }
  }

  Future<bool> _prepareScenario(
    SpeakingSessionCubit owner,
    SpeakingScenario scenario,
  ) async {
    if (!mounted || !identical(owner, _session) || _leaving) return false;
    _openingPerformance = SpeakingPerformance('conversation_opening');
    try {
      if (owner.state.session != null) {
        await owner.retryMutation();
      } else if (owner.state.requiresRecovery &&
          !owner.hasUnconfirmedStartFor(scenario.id)) {
        // A journal from another journey is recovered read-only first. Do not
        // replay its Start as though it belonged to the selected scenario.
        await owner.recoverPrevious();
      } else if (owner.hasUnconfirmedStartFor(scenario.id)) {
        // An uncertain Start must reuse its journal key, never create a new one.
        await owner.retryMutation();
      } else {
        await owner.start(scenario.id);
      }
      if (!mounted || !identical(owner, _session) || _leaving) return false;
      final active = owner.state.resumeCandidate;
      if (owner.state.session == null && active != null) {
        await _showConflict(scenario, active);
      }
      return mounted &&
          identical(owner, _session) &&
          !_leaving &&
          owner.state.session != null &&
          _preparedSessionVisible(owner.state);
    } on Object catch (error) {
      if (mounted && identical(owner, _session)) {
        _showBanner(
          'scenario',
          _error(context, ExceptionMapper.toFailure(error)),
        );
      }
      return false;
    }
  }

  bool _preparedSessionVisible(SpeakingSessionState state) =>
      state.failure == null ||
      (state.failure?.cause is SpeakingError &&
          state.session?.turns.any(
                (turn) => turn.status == SpeakingTurnStatus.failed,
              ) ==
              true);

  Future<void> _showConflict(
    SpeakingScenario scenario,
    SpeakingResumeCandidate active,
  ) async {
    _conflictOpen = true;
    final owner = _session;
    owner.logConflict(active.sessionId);
    try {
      final choice = await showNexLingoBottomSheet<SpeakingConflictChoice>(
        context: context,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => SpeakingConflictSheet(
          cubit: owner,
          current: active,
          scenarios: _home.state.items,
          nextScenarioId: scenario.id,
          resumeNotice:
              widget.onAssignmentCompleted != null &&
                  (active.scenarioId != widget.initialScenarioId ||
                      _predatesAssignment(active.startedAt))
              ? context.l10n.speakingAssignmentResumeNotice
              : null,
        ),
      );
      if (mounted &&
          identical(owner, _session) &&
          !_leaving &&
          choice?.action == SpeakingConflictAction.resume) {
        await _resumeSession(choice!.sessionId);
      }
    } finally {
      _conflictOpen = false;
    }
  }

  Future<void> _resumeSession(int sessionId) async {
    final candidate = _session.state.activeSessions
        .where((session) => session.id == sessionId)
        .firstOrNull;
    if (widget.onAssignmentCompleted != null &&
        (candidate?.scenarioId != widget.initialScenarioId ||
            _predatesAssignment(candidate?.startedAt))) {
      _assignmentExcludedSessions.add(sessionId);
    }
    await _session.resumeSpeakingSession(sessionId);
  }

  Widget _selection(BuildContext context, SpeakingSessionState session) =>
      SpeakingDiscovery(
        home: _home,
        owned: _owned,
        session: session,
        opening: _scenarioOpening,
        initialMine: _discoveryMine,
        onTabChanged: (mine) => _discoveryMine = mine,
        onScenario: _openScenario,
        onResume: _resumeSession,
        onPrepareResume: (id) async {
          final owner = _session;
          if (owner.state.session?.id == id) {
            await owner.reconcile();
          } else {
            await _resumeSession(id);
          }
          return mounted &&
              identical(owner, _session) &&
              !_leaving &&
              owner.state.session?.id == id &&
              _preparedSessionVisible(owner.state);
        },
        onReport: (id) => _openReports(AppRoutes.speakingReport(id)),
        onCreate: () => _openScenarioPage(AppRoutes.speakingScenarioCreate),
        onDetail: _openOwnedScenario,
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
        builder: (context) => SpeakingTaskSheet(scenario: scenario),
      ),
    );
  }

  Widget _conversation(BuildContext context, SpeakingSessionState state) {
    final ids = state.session!.turns.map((e) => e.id).toList();
    final local = state.localMessage;
    final localHasTurn = local != null && ids.contains(local.turnId);
    final keys = <Key>[
      for (final id in ids)
        ValueKey(
          'speakingMessage-${state.session!.id}:${_session.messageKey(id)}',
        ),
      if (local != null && !localHasTurn)
        ValueKey('speakingMessage-${state.session!.id}:${local.key}'),
      const ValueKey('speakingTail'),
    ];
    final avatar = _scenario(state.session?.scenarioId)?.aiRoleAvatarUrl;
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Composer height changes are not a request to stop following replies.
        if (notification is ScrollStartNotification &&
            notification.dragDetails != null) {
          _scrollGesture++;
          _userScrolling = true;
          _followingLatest = false;
        }
        if (_userScrolling && notification is ScrollEndNotification) {
          _followingLatest = notification.metrics.extentAfter < 100;
          _userScrolling = false;
        }
        return false;
      },
      child: ListView.builder(
        key: const Key('speakingTimeline'),
        controller: _scroll,
        padding: const EdgeInsets.all(AppSpacing.space4),
        itemCount: keys.length,
        findChildIndexCallback: (key) {
          final index = keys.indexOf(key);
          return index < 0 ? null : index;
        },
        itemBuilder: (context, index) => KeyedSubtree(
          key: keys[index],
          child: index == keys.length - 1
              ? SpeakingConversationTail(
                  showHints: _hintsVisible,
                  aiAvatarUrl: avatar,
                  studentAvatarUrl: widget.studentAvatarUrl,
                  studentName: widget.studentName,
                )
              : local != null &&
                    (index == ids.length || ids[index] == local.turnId)
              ? SpeakingPendingTurnView(
                  message: local,
                  busy: state.phase != SpeakingPhase.failure,
                  avatarUrl: widget.studentAvatarUrl,
                  name: widget.studentName,
                )
              : SpeakingTurnView(
                  turnId: ids[index],
                  aiAvatarUrl: avatar,
                  studentAvatarUrl: widget.studentAvatarUrl,
                  studentName: widget.studentName,
                ),
        ),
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
      onEnd: _canEndFromBack ? _end : null,
      onRetry: session.failure != null ? _retryConversation : null,
      hintsAvailable:
          _scenario(session.session?.scenarioId)?.hintsAvailable != false,
    ),
  );

  Future<void> _openScenarioPage(String path) async {
    if (_reportsOpening || _leaving) return;
    _reportsOpening = true;
    final owner = _session;
    unawaited(owner.suspend());
    CustomScenario? saved;
    try {
      saved = await context.push<CustomScenario>(path);
    } finally {
      _reportsOpening = false;
      if (mounted && identical(owner, _session) && !_leaving) {
        await owner.foreground();
      }
    }
    if (!mounted || _leaving) return;
    if (saved != null) await _openOwnedScenario(saved.id, initial: saved);
    if (mounted && _owned != null && _owned.state.page >= 0) {
      unawaited(_owned.load());
    }
  }

  Future<void> _openOwnedScenario(int id, {CustomScenario? initial}) async {
    final repository = widget.customRepository;
    if (repository == null || _scenarioOpening || _leaving) return;
    final owner = _session;
    setState(() => _scenarioOpening = true);
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => CustomScenarioDetailPage(
            repository: repository,
            id: id,
            initialScenario: initial,
            onPrepare: (confirmed) {
              final scenario = confirmed.speakingScenario;
              _customScenarios[id] = scenario;
              _home.select(scenario);
              return _prepareScenario(owner, scenario);
            },
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _scenarioOpening = false);
        if (_owned != null && _owned.state.page >= 0) unawaited(_owned.load());
      }
    }
  }

  Widget _recovery(
    BuildContext context,
    SpeakingSessionState state,
    Widget child,
  ) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      if (state.restoring && state.session == null && !state.showsReport) ...[
        ModalBarrier(
          dismissible: false,
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .8),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: NexLingoCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      Text(
                        context.l10n.speakingRestoring,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        context.l10n.speakingRestoringSubtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

String _error(BuildContext context, AppFailure? failure) {
  if (failure?.code == AppErrorCode.networkUnavailable) {
    return context.l10n.speakingConnectionInterrupted;
  }
  if (failure?.code == AppErrorCode.timeout) {
    return context.l10n.speakingResponseDelayed;
  }
  final cause = failure?.cause;
  if (cause is SpeakingError) {
    return switch (cause.code) {
      5010 || 5012 => context.l10n.speakingFormat,
      5011 || 4009 => context.l10n.speakingSize,
      8104 => context.l10n.speakingConflict,
      8101 => context.l10n.scenarioMissing,
      8116 => context.l10n.speakingTurnLimit,
      8119 => context.l10n.speakingRetryExhausted,
      6001 => context.l10n.speakingQuota,
      _ =>
        cause.symbolicCode == 'SPEAKING_MIC_PERMISSION'
            ? context.l10n.speakingPermission
            : cause.symbolicCode == 'SPEAKING_AUDIO_NO_SPEECH'
            ? context.l10n.speakingSilence
            : context.l10n.speakingError,
    };
  }
  return context.l10n.speakingError;
}
