import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../bloc/speaking_report_cubit.dart';
import '../widgets/speaking_evaluation_pending.dart';
import 'speaking_report_view.dart';

final class SpeakingReportPage extends StatefulWidget {
  const SpeakingReportPage({
    required this.repository,
    required this.sessionId,
    super.key,
  });
  final SpeakingRepository repository;
  final int sessionId;
  @override
  State<SpeakingReportPage> createState() => _SpeakingReportPageState();
}

final class _SpeakingReportPageState extends State<SpeakingReportPage>
    with WidgetsBindingObserver {
  late final _cubit = SpeakingReportCubit(widget.repository, widget.sessionId);
  bool _visible = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_cubit.refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (visible != _visible) {
      _visible = visible;
      visible ? _cubit.resume() : _cubit.pause();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _visible) {
      _cubit.resume();
    } else {
      _cubit.pause();
    }
  }

  void _back() {
    _cubit.pause();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.speaking);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(
      context,
      title: Text(context.l10n.speakingReport),
      leading: BackButton(onPressed: _back),
    ),
    body: SafeArea(
      top: false,
      child: BlocBuilder<SpeakingReportCubit, SpeakingReportState>(
        bloc: _cubit,
        builder: (context, state) => state.phase == SpeakingReportPhase.ready
            ? SpeakingReportView(
                session: state.session!,
                onRefresh: _cubit.refresh,
                refreshing: state.refreshing,
                failureMessage: state.failure == null
                    ? null
                    : context.l10n.speakingReportLoadError,
              )
            : SpeakingEvaluationPending(
                pollingPaused: state.pollingPaused,
                checking: state.session == null && state.failure == null,
                failed:
                    state.phase == SpeakingReportPhase.failed ||
                    state.phase == SpeakingReportPhase.unavailable,
                refreshing: state.refreshing,
                failureMessage: state.failure == null
                    ? null
                    : context.l10n.speakingReportLoadError,
                onRefresh: _cubit.refresh,
                onRetry: state.phase == SpeakingReportPhase.failed
                    ? _cubit.retryEvaluation
                    : state.failure != null ||
                          state.phase == SpeakingReportPhase.unavailable
                    ? _cubit.refresh
                    : null,
              ),
      ),
    ),
  );
}
