import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import '../domain/roadmap_history.dart';
import 'bloc/roadmap_history_cubit.dart';
import 'widgets/roadmap_history_content.dart';

final class RoadmapHistoryPage extends StatefulWidget {
  const RoadmapHistoryPage({required this.repository, this.version, super.key});
  final RoadmapHistoryRepository repository;
  final int? version;
  @override
  State<RoadmapHistoryPage> createState() => _RoadmapHistoryPageState();
}

final class _RoadmapHistoryPageState extends State<RoadmapHistoryPage> {
  late RoadmapHistoryCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = RoadmapHistoryCubit(widget.repository, widget.version)..load();
  }

  @override
  void didUpdateWidget(covariant RoadmapHistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository ||
        oldWidget.version != widget.version) {
      unawaited(_cubit.close());
      _cubit = RoadmapHistoryCubit(widget.repository, widget.version)..load();
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: nexLingoAppBar(
        context,
        title: Text(
          widget.version == null
              ? l.roadmapHistoryTitle
              : l.roadmapHistoryDetailTitle,
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.readableMaxWidth,
            ),
            child: BlocBuilder<RoadmapHistoryCubit, RoadmapHistoryState>(
              bloc: _cubit,
              builder: (context, state) => AppErrorFeedback(
                message: state.failure == null ? null : l.roadmapErrorBody,
                errorIdentity: state.failure,
                child: NexLingoRefreshIndicator(
                  onRefresh: _cubit.load,
                  child: RoadmapHistoryContent(
                    state: state,
                    selectedVersion: widget.version,
                    onRetry: _cubit.load,
                    onOpen: (version) => unawaited(
                      context.push<void>('/roadmap/history/$version'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
