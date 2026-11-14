import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../domain/roadmap_history.dart';
import 'bloc/roadmap_history_cubit.dart';
import 'roadmap_stage_title.dart';

final class RoadmapHistoryPage extends StatefulWidget {
  const RoadmapHistoryPage({required this.repository, this.version, super.key});
  final RoadmapHistoryRepository repository;
  final int? version;
  @override
  State<RoadmapHistoryPage> createState() => _RoadmapHistoryPageState();
}

final class _RoadmapHistoryPageState extends State<RoadmapHistoryPage> {
  late final _cubit = RoadmapHistoryCubit(widget.repository, widget.version)
    ..load();
  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: nexLingoAppBar(context, title: Text(l.roadmapHistoryTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<RoadmapHistoryCubit, RoadmapHistoryState>(
          bloc: _cubit,
          builder: (context, state) => AppErrorFeedback(
            message: state.failure == null ? null : l.roadmapErrorBody,
            errorIdentity: state.failure,
            child: RefreshIndicator(
              onRefresh: _cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.space4),
                children: [
                  if (!state.loaded && state.loading)
                    const NexLingoSkeleton(rows: 4)
                  else if (state.detail case final detail?) ...[
                    Text(
                      l.roadmapVersionLabel(detail.summary.version),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (detail.roadmap.totalWeeks != null)
                      Text(
                        l.onboardingRoadmapWeeks(detail.roadmap.totalWeeks!),
                      ),
                    for (final stage in detail.roadmap.milestones)
                      ExpansionTile(
                        title: Text(
                          roadmapStageTitle(l, stage.weekNumber, stage.title),
                        ),
                        subtitle: stage.description == null
                            ? null
                            : Text(stage.description!),
                        children: [
                          for (final module in stage.modules)
                            ListTile(
                              title: Text(
                                module.title ??
                                    module.type ??
                                    l.setupLearningContent,
                              ),
                              trailing:
                                  module.doneCount == null ||
                                      module.totalCount == null
                                  ? null
                                  : Text(
                                      '${module.doneCount}/${module.totalCount}',
                                    ),
                            ),
                        ],
                      ),
                  ] else if (state.versions.isEmpty && state.failure == null)
                    Text(l.roadmapHistoryEmpty)
                  else
                    for (final version in state.versions)
                      ListTile(
                        title: Text(l.roadmapVersionLabel(version.version)),
                        subtitle: Text(
                          [
                            if (version.cefrLevel != null) version.cefrLevel!,
                            if (version.progressPercent != null)
                              '${version.progressPercent!.clamp(0, 100).round()}%',
                          ].join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.push('/roadmap/history/${version.version}'),
                      ),
                  if (state.failure != null)
                    TextButton.icon(
                      onPressed: _cubit.load,
                      icon: const Icon(Icons.refresh),
                      label: Text(l.vocabRetry),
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
