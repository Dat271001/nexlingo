import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

const finalAssessmentPath = '/final-assessment';
String finalReportPath(int id) => '$finalAssessmentPath/report/$id';

/// Both shell entries observe the same account-owned snapshot.
final class FinalAssessmentEntry extends StatefulWidget {
  const FinalAssessmentEntry({this.home = false, this.onReturn, super.key});
  final bool home;
  final VoidCallback? onReturn;
  @override
  State<FinalAssessmentEntry> createState() => _FinalAssessmentEntryState();
}

final class _FinalAssessmentEntryState extends State<FinalAssessmentEntry>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(context.read<FinalAssessmentCubit?>()?.refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true)) {
      unawaited(context.read<FinalAssessmentCubit?>()?.refresh(force: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinalAssessmentCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    return BlocConsumer<FinalAssessmentCubit, FinalAssessmentState>(
      bloc: cubit,
      listenWhen: (before, after) => before.failure != after.failure,
      listener: (context, state) {
        if (state.failure != null &&
            TickerMode.valuesOf(context).enabled &&
            (ModalRoute.of(context)?.isCurrent ?? true)) {
          AppNotification.showError(message: context.l10n.finalAssessmentError);
        }
      },
      builder: (context, state) {
        final phase = state.phase;
        if (phase == FinalAssessmentPhase.error && !widget.home) {
          return TextButton.icon(
            onPressed: () => cubit.refresh(force: true),
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.finalAssessmentRefresh),
          );
        }
        final access = state.eligibility;
        final report = state.report;
        final isReportPhase =
            phase == FinalAssessmentPhase.reportPending ||
            phase == FinalAssessmentPhase.reportReady ||
            phase == FinalAssessmentPhase.roadmapGenerating ||
            phase == FinalAssessmentPhase.nextRoadmapReady;
        if (isReportPhase &&
            (access?.activeSessionId != null ||
                access?.roadmapVersion == null ||
                report?.roadmapVersion != access?.roadmapVersion)) {
          return const SizedBox.shrink();
        }
        if (phase == FinalAssessmentPhase.loading ||
            phase == FinalAssessmentPhase.error ||
            phase == FinalAssessmentPhase.notEligible ||
            (widget.home &&
                state.dismissedVersion != null &&
                state.dismissedVersion == state.eligibility?.roadmapVersion &&
                phase == FinalAssessmentPhase.readyToStart)) {
          return const SizedBox.shrink();
        }
        final l = context.l10n;
        final theme = Theme.of(context);
        final label = switch (phase) {
          FinalAssessmentPhase.inProgress => l.finalAssessmentContinue,
          FinalAssessmentPhase.readyToStart => l.finalAssessmentStart,
          FinalAssessmentPhase.nextRoadmapReady => l.finalAssessmentOpenRoadmap,
          _ => l.finalAssessmentResults,
        };
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
          child: Container(
            key: Key(
              widget.home ? 'homeFinalAssessment' : 'roadmapFinalAssessment',
            ),
            padding: const EdgeInsets.all(AppSpacing.space4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.home && phase == FinalAssessmentPhase.readyToStart
                      ? l.finalAssessmentMilestone
                      : l.finalAssessmentTitle,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(l.finalAssessmentIntro, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.space3),
                NexLingoPrimaryButton(
                  label: label,
                  onPressed: () async {
                    final report = state.report;
                    await context.push<void>(
                      report != null && phase != FinalAssessmentPhase.inProgress
                          ? finalReportPath(report.id)
                          : finalAssessmentPath,
                    );
                    if (!mounted || cubit.isClosed) return;
                    await cubit.refresh(force: true);
                    widget.onReturn?.call();
                  },
                ),
                if (widget.home && phase == FinalAssessmentPhase.readyToStart)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: cubit.dismissHome,
                      child: Text(l.finalAssessmentLater),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
