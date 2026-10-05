import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/constraints/shared_constraints.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class AccountSetupRecoveryHub extends StatelessWidget {
  const AccountSetupRecoveryHub({
    required this.destination,
    required this.onRetry,
    required this.onLogout,
    super.key,
  });

  final AccountSetupDestination destination;
  final VoidCallback onRetry;
  final FutureOr<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = destination.status;
    return Scaffold(
      key: const Key('onboardingRecoveryHub'),
      appBar: nexLingoAppBar(
        context,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: l10n.logoutButton,
            onPressed: destination.isBusy ? null : onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SharedConstraints.dialogMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.onboardingRecoveryHubTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(l10n.onboardingRecoveryHubBody),
                  if (status != null) ...[
                    const SizedBox(height: AppSpacing.space6),
                    for (final step in [
                      (l10n.placementTitle, status.placementTestCompleted),
                      (l10n.onboardingGoalTitle, status.goalSurveyCompleted),
                      (l10n.settingsTitle, status.settingsCompleted),
                    ])
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          step.$2
                              ? Icons.check_circle_outline
                              : Icons.circle_outlined,
                        ),
                        title: Text(step.$1),
                        subtitle: Text(
                          step.$2
                              ? l10n.onboardingRecoveryCompleted
                              : l10n.onboardingRecoveryPending,
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.space6),
                  NexLingoPrimaryButton(
                    buttonKey: const Key('onboardingHubCheckAgain'),
                    label: l10n.onboardingRecoveryCheckAgain,
                    loading: destination.isBusy,
                    icon: Icons.refresh,
                    onPressed: onRetry,
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  TextButton.icon(
                    onPressed: destination.isBusy ? null : onLogout,
                    icon: const Icon(Icons.logout),
                    label: Text(l10n.logoutButton),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Presentation-only scheduler. SessionBloc remains the owner of status reads.
final class AccountSetupRecoveryView extends StatefulWidget {
  const AccountSetupRecoveryView({
    required this.destination,
    required this.onRetry,
    required this.onBack,
    required this.onLogout,
    this.onRoadmapRetry,
    this.visible = true,
    this.now = DateTime.now,
    super.key,
  });

  final AccountSetupDestination destination;
  final VoidCallback onRetry;
  final VoidCallback onBack;
  final FutureOr<void> Function() onLogout;
  final DateTime Function() now;
  final VoidCallback? onRoadmapRetry;
  final bool visible;

  @override
  State<AccountSetupRecoveryView> createState() =>
      _AccountSetupRecoveryViewState();
}

final class _AccountSetupRecoveryViewState
    extends State<AccountSetupRecoveryView>
    with WidgetsBindingObserver {
  static const _defaultDelay = Duration(seconds: 2);
  static const _networkRetryDelay = Duration(seconds: 10);
  static const _waitBudget = Duration(seconds: 30);
  Timer? _timer;
  Duration? _remainingPollDelay;
  late DateTime _waitingSince;
  bool _active = true;
  bool _requestPending = false;
  bool _resumeRefreshPending = false;
  bool _dialogOpen = false;
  int _pollAttempt = 0;
  bool _routeVisible = true;

  bool get _waiting =>
      widget.destination.kind == AccountSetupDestinationKind.roadmapWaiting;
  bool get _failed =>
      widget.destination.kind == AccountSetupDestinationKind.roadmapFailed;
  bool get _busy => _requestPending || widget.destination.isBusy;
  Duration get _waited => widget.now().difference(_waitingSince);
  bool get _longWait => _waited >= _waitBudget;
  bool get _networkFailure =>
      widget.destination.failure != null &&
      widget.destination.failure!.code != AppErrorCode.parsing;

  @override
  void initState() {
    super.initState();
    _waitingSince = widget.now();
    WidgetsBinding.instance.addObserver(this);
    _active =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeVisible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    _schedule();
  }

  @override
  void didUpdateWidget(AccountSetupRecoveryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _timer?.cancel();
      _timer = null;
      _schedule();
    }
    if (!identical(oldWidget.destination, widget.destination)) {
      if (oldWidget.destination.kind != widget.destination.kind) {
        _timer?.cancel();
        _timer = null;
        _remainingPollDelay = null;
        if (_waiting) {
          _waitingSince = widget.now();
          _pollAttempt = 0;
        }
      }
      if (oldWidget.destination.isBusy != widget.destination.isBusy ||
          (_requestPending && !widget.destination.isBusy)) {
        _timer?.cancel();
        _timer = null;
        _remainingPollDelay = null;
      }
      _requestPending = false;
      if (_resumeRefreshPending && !widget.destination.isBusy && _active) {
        _resumeRefreshPending = false;
        WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
      }
      _schedule();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_active == active) return;
    _active = active;
    _timer?.cancel();
    _timer = null;
    _remainingPollDelay = null;
    if (_active &&
        _waiting &&
        widget.destination.failure?.code != AppErrorCode.parsing) {
      if (_busy) {
        setState(() => _resumeRefreshPending = true);
        _schedule();
      } else {
        _refresh();
      }
    }
  }

  void _schedule() {
    if (!_active || _dialogOpen || !widget.visible || !_routeVisible) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (_timer != null) return;
    if (_waiting && widget.destination.failure?.code != AppErrorCode.parsing) {
      if (_busy && _longWait) return;
      final retryMs =
          widget.destination.roadmapRetryAfterMs ??
          widget.destination.status?.roadmapRetryAfterMs;
      final minimumDelay = _networkFailure
          ? _networkRetryDelay
          : Duration(
              seconds:
                  (_defaultDelay.inSeconds * (1 << _pollAttempt.clamp(0, 3)))
                      .clamp(2, 10),
            );
      final delay = retryMs != null && retryMs > 0
          ? Duration(milliseconds: retryMs)
          : minimumDelay;
      final remaining = _waitBudget - _waited;
      final untilPoll = _remainingPollDelay ?? delay;
      final scheduled = !_longWait && (_busy || untilPoll >= remaining)
          ? remaining
          : untilPoll;
      final pollDue = !_busy && scheduled >= untilPoll;
      _timer = Timer(scheduled, () {
        _timer = null;
        if (!mounted || !_active) return;
        setState(() {});
        if (!_busy && pollDue) {
          _refresh();
        } else {
          _remainingPollDelay = !_busy ? untilPoll - scheduled : null;
          _schedule();
        }
      });
    }
  }

  void _refresh() {
    if (!mounted ||
        !_active ||
        _busy ||
        _dialogOpen ||
        !widget.visible ||
        !_routeVisible) {
      return;
    }
    _timer?.cancel();
    _timer = null;
    _remainingPollDelay = null;
    setState(() {
      _requestPending = true;
      _pollAttempt++;
    });
    widget.onRetry();
    _schedule();
  }

  void _back() {
    _timer?.cancel();
    _timer = null;
    widget.onBack();
  }

  Future<void> _logout() async {
    if (_dialogOpen || _busy) return;
    _timer?.cancel();
    _timer = null;
    _dialogOpen = true;
    try {
      await widget.onLogout();
    } finally {
      if (mounted) {
        _dialogOpen = false;
        _schedule();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _retryRoadmap() {
    if (_busy || widget.onRoadmapRetry == null) return;
    setState(() => _requestPending = true);
    widget.onRoadmapRetry!();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = widget.destination.status;
    final saved =
        status?.placementTestCompleted == true &&
        status?.goalSurveyCompleted == true;
    final title = _waiting
        ? l10n.onboardingRoadmapWaitingTitle
        : l10n.onboardingRoadmapFailedTitle;
    final message = _waiting
        ? (_longWait
              ? l10n.onboardingRoadmapLongWait
              : l10n.onboardingRoadmapWaitingBody)
        : l10n.onboardingRoadmapFailedBody;
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.visible) _back();
      },
      child: Scaffold(
        key: const Key('accountSetupRecovery'),
        appBar: nexLingoAppBar(
          context,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              key: const Key('onboardingRecoveryLogout'),
              tooltip: l10n.logoutButton,
              icon: const Icon(Icons.logout),
              onPressed: _busy ? null : _logout,
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SetupStage(
            header: const OnboardingStepHeader(step: 3),
            footer: _waiting
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NexLingoPrimaryButton(
                        buttonKey: const Key('onboardingStatusRetryButton'),
                        label: widget.destination.needsStatusRefresh
                            ? l10n.onboardingRecoveryCheckAgain
                            : l10n.onboardingRetry,
                        loading: _busy,
                        icon: Icons.refresh,
                        onPressed:
                            _failed && !widget.destination.needsStatusRefresh
                            ? _retryRoadmap
                            : _refresh,
                      ),
                    ],
                  ),
            child: NexLingoLayeredContent(
              brandedHeader: true,
              header: SetupHero(
                titleKey: const Key('onboardingRecoveryTitle'),
                title: title,
                subtitle: message,
                mascot: _waiting
                    ? NexLingoMascotState.thinking
                    : NexLingoMascotState.encouraging,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_waiting) ...[
                    NexLingoSkeleton(
                      key: const Key('onboardingRoadmapProgress'),
                      rows: 2,
                      label: title,
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      _longWait
                          ? l10n.setupRoadmapWaiting
                          : l10n.setupRoadmapThinking,
                    ),
                  ],
                  if (!_waiting && widget.destination.failure != null)
                    AppErrorFeedback(
                      message: l10n.onboardingRecoveryNetworkBody,
                      errorIdentity: widget.destination.failure,
                    ),
                  if (saved) ...[
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      l10n.onboardingRecoverySaved,
                      key: const Key('onboardingRecoverySaved'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
