import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/today_plan.dart';
import '../bloc/today_plan_cubit.dart';
import '../today_plan_presentation.dart';

final class TodayPlanHomeCard extends StatefulWidget {
  const TodayPlanHomeCard({this.snapshot, this.onRetry, super.key});

  /// Home supplies a coordinated snapshot; standalone users retain live reads.
  final TodayPlanState? snapshot;
  final VoidCallback? onRetry;

  @override
  State<TodayPlanHomeCard> createState() => _TodayPlanHomeCardState();
}

final class _TodayPlanHomeCardState extends State<TodayPlanHomeCard> {
  TodayPlanCubit? _cubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit = context.read<TodayPlanCubit?>();
    if (widget.snapshot == null) unawaited(_cubit?.ensureLoaded());
  }

  @override
  Widget build(BuildContext context) {
    Widget summary(TodayPlanState state) => TodayPlanSummary(
      state: state,
      onOpen: () => context.push(AppRoutes.todayPlan),
      onRetry: widget.onRetry ?? _cubit?.refresh,
    );
    Widget content(TodayPlanState state) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppErrorFeedback(
          message: state.failure == null
              ? null
              : state.plan == null
              ? context.l10n.todayPlanError
              : context.l10n.todayPlanRefreshError,
          errorIdentity: state.failure,
        ),
        summary(state),
      ],
    );
    if (widget.snapshot case final snapshot?) return content(snapshot);
    return _cubit == null
        ? summary(const TodayPlanState(status: TodayPlanStatus.empty))
        : BlocBuilder<TodayPlanCubit, TodayPlanState>(
            bloc: _cubit,
            builder: (context, state) => content(state),
          );
  }
}

/// Learning data stays independent of the decorative seasonal header.
final class TodayPlanSummary extends StatelessWidget {
  const TodayPlanSummary({
    required this.state,
    this.onOpen,
    this.onRetry,
    super.key,
  });
  final TodayPlanState state;
  final VoidCallback? onOpen, onRetry;

  @override
  Widget build(BuildContext context) {
    final plan = state.plan;
    final l = context.l10n;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final loading =
        plan == null &&
        (state.status == TodayPlanStatus.initial ||
            state.status == TodayPlanStatus.loading);
    final percent = planPercent(plan?.progressPercent);
    final minutes = planMinutesLabel(context, plan);
    final remaining = plan?.activities.where(
      (activity) =>
          !activity.isCompleted &&
          (activity.status == PlanActivityStatus.todo ||
              activity.status == PlanActivityStatus.inProgress),
    );
    final suggested =
        remaining
            ?.where(
              (activity) =>
                  activity.recommendationId == plan?.nextRecommendationId,
            )
            .firstOrNull ??
        remaining?.firstOrNull;
    final topics = plan?.isCompleted == true
        ? <String>[]
        : (remaining ?? const <TodayPlanActivity>[])
              .where(
                (activity) => activity.navigation is! UnsupportedDestination,
              )
              .map((activity) => planCategory(context, activity.type))
              .toSet()
              .take(3)
              .toList();
    final actionLabel = plan == null
        ? (loading ? l.homeBegin : l.tryAgain)
        : plan.isCompleted
        ? l.todayPlanReview
        : plan.activities.isEmpty
        ? l.todayPlanView
        : l.homeBegin;
    final description = plan?.isCompleted == true
        ? l.todayPlanCompletedBody
        : state.status == TodayPlanStatus.empty ||
              plan?.activities.isEmpty == true
        ? l.todayPlanEmptyBody
        : suggested != null
        ? l.homeTodayPlanPreview(planTitle(context, suggested))
        : l.homeTodayPlanDiscover;
    final progress = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          NexLingoSkeleton(
            label: l.todayPlanTitle,
            child: const SkeletonBox(width: 112, height: 16),
          )
        else if (minutes != null)
          Text(
            minutes,
            key: const Key('homePlanMinutes'),
            style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        if (loading || percent != null) ...[
          if (loading || minutes != null)
            const SizedBox(height: AppSpacing.space2),
          if (loading)
            NexLingoSkeleton(
              label: l.todayPlanProgress,
              child: const SkeletonBox(
                key: Key('homePlanProgressLoading'),
                height: 6,
                width: double.infinity,
              ),
            )
          else
            TweenAnimationBuilder<double>(
              tween: Tween(begin: percent! / 100, end: percent / 100),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                key: const Key('homePlanProgress'),
                value: value,
                minHeight: 6,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                semanticsLabel: l.todayPlanProgress,
                semanticsValue: NumberFormat.percentPattern(
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(percent / 100),
              ),
            ),
        ],
      ],
    );
    final action = FilledButton(
      key: const Key('homePlanAction'),
      onPressed: loading
          ? null
          : plan == null
          ? onRetry
          : onOpen,
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space1,
        ),
        textStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      child: Text(actionLabel, textAlign: TextAlign.center),
    );
    return GestureDetector(
      onTap: plan == null ? null : onOpen,
      excludeFromSemantics: true,
      child: NexLingoCard(
        key: const Key('homeHeroSurface'),
        level: NexLingoCardLevel.featured,
        color: Color.alphaBlend(
          colors.primary.withValues(alpha: .13),
          colors.surface,
        ),
        shadowColor: colors.primary.withValues(alpha: .22),
        border: BorderSide(color: colors.primary.withValues(alpha: .12)),
        borderRadius: BorderRadius.circular(AppRadius.x2Large),
        child: DecoratedBox(
          key: const Key('homePlanBackdrop'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.x2Large),
            color: colors.surface,
            image: DecorationImage(
              image: ResizeImage.resizeIfNeeded(
                1080,
                null,
                const AssetImage('assets/images/home_study_nook.png'),
              ),
              fit: BoxFit.fitWidth,
              alignment: Alignment.topRight,
              opacity: theme.brightness == Brightness.dark ? .12 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: .68,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.homeTodayPlanQuestion,
                        key: const Key('homeHeroTitle'),
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        description,
                        key: const Key('homePlanDescription'),
                        style: text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (topics.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space2),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: .68,
                    child: Text(
                      topics.join(' · '),
                      key: const Key('homePlanTopics'),
                      style: text.labelMedium?.copyWith(color: colors.primary),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.space2),
                LayoutBuilder(
                  key: const Key('homePlanControls'),
                  builder: (context, constraints) {
                    final stacked =
                        constraints.maxWidth < 270 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18;
                    return stacked
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              progress,
                              const SizedBox(height: AppSpacing.space2),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: action,
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(child: progress),
                              const SizedBox(width: AppSpacing.space4),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth * .52,
                                ),
                                child: action,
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
    );
  }
}
