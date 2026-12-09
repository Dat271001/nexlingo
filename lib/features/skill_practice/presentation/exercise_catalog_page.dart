import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_filter_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';
import 'exercise_catalog_cubit.dart';
import 'exercise_presentation.dart';
import 'grammar_catalog_filters.dart';

final class ExerciseCatalogPage extends StatefulWidget {
  const ExerciseCatalogPage({
    required this.repository,
    required this.skill,
    this.history = false,
    this.initialGrammarPointId,
    super.key,
  });
  final SkillExerciseRepository repository;
  final ExerciseSkill skill;
  final bool history;
  final int? initialGrammarPointId;
  @override
  State<ExerciseCatalogPage> createState() => _ExerciseCatalogPageState();
}

final class _ExerciseCatalogPageState extends State<ExerciseCatalogPage> {
  late final cubit =
      ExerciseCatalogCubit(
        widget.repository,
        widget.skill,
        history: widget.history,
      )..load(
        filter: widget.initialGrammarPointId != null,
        grammarPointId: widget.initialGrammarPointId,
      );
  bool opening = false;
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  Future<void> open(ExerciseSummary item) async {
    if (opening) return;
    opening = true;
    try {
      await context.push<void>(
        widget.history
            ? ExerciseLocations.result(item.attemptId!)
            : ExerciseLocations.attempt(item.id, skill: item.skill),
      );
      if (mounted) await cubit.load();
    } finally {
      opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    return Scaffold(
      appBar: nexLingoAppBar(
        context,
        leading: BackButton(
          onPressed: () => closeExercise(
            context,
            skill: widget.history ? widget.skill : null,
          ),
        ),
        title: Text(
          widget.history
              ? l.rlgHistory
              : exerciseSkillLabel(context, widget.skill),
        ),
        actions: [
          if (!widget.history)
            IconButton(
              tooltip: l.rlgHistory,
              icon: const Icon(Icons.history_rounded),
              onPressed: () =>
                  context.push(ExerciseLocations.history(widget.skill)),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ContentConstraints.readableMaxWidth,
          ),
          child: BlocBuilder<ExerciseCatalogCubit, ExerciseCatalogState>(
            bloc: cubit,
            builder: (context, state) => AppErrorFeedback(
              message: state.failure == null && state.pointsFailure == null
                  ? null
                  : exerciseError(
                      context,
                      state.failure ?? state.pointsFailure,
                    ),
              errorIdentity: state.failure ?? state.pointsFailure,
              child: Column(
                children: [
                  if (!widget.history)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Column(
                        children: [
                          if (widget.skill == ExerciseSkill.grammar)
                            GrammarCatalogFilters(
                              state: state,
                              onLevel: (value) =>
                                  cubit.load(filter: true, cefr: value),
                              onTopic: (value) => cubit.load(
                                filter: true,
                                cefr: state.cefr,
                                grammarPointId: value,
                              ),
                            )
                          else
                            AppFilterBar<String?>(
                              options: {
                                null: l.rlgAllLevels,
                                for (final level in [
                                  'A1',
                                  'A2',
                                  'B1',
                                  'B2',
                                  'C1',
                                  'C2',
                                ])
                                  level: level,
                              },
                              selected: state.cefr,
                              onSelected: (v) =>
                                  cubit.load(filter: true, cefr: v),
                            ),
                          if (state.pointsFailure != null)
                            TextButton(
                              onPressed: cubit.load,
                              child: Text(l.tryAgain),
                            ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: NexLingoRefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        itemCount: state.items.length + 1,
                        itemBuilder: (context, index) {
                          if (index == state.items.length) {
                            if (state.loading && state.items.isEmpty) {
                              return const NexLingoSkeleton(rows: 4);
                            }
                            if (state.failure != null) {
                              return TextButton.icon(
                                onPressed: cubit.load,
                                icon: const Icon(Icons.refresh),
                                label: Text(l.tryAgain),
                              );
                            }
                            if (state.items.isEmpty) {
                              return AppEmptyState(
                                title: widget.history
                                    ? l.rlgHistoryEmpty
                                    : l.rlgCatalogEmpty,
                                icon: exerciseSkillIcon(widget.skill),
                              );
                            }
                            return state.hasMore
                                ? TextButton(
                                    onPressed: state.loading
                                        ? null
                                        : () => cubit.load(more: true),
                                    child: Text(l.rlgMore),
                                  )
                                : const SizedBox.shrink();
                          }
                          final item = state.items[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.space3,
                            ),
                            child: NexLingoCard(
                              child: InkWell(
                                onTap: () => open(item),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    AppSpacing.space4,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              [
                                                item.cefr,
                                                if (item.minutes != null)
                                                  l.rlgMinutes(item.minutes!),
                                              ].join(' · '),
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .primary,
                                                  ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.space2),
                                      Text(
                                        item.title,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      if (item.grammarPoint ?? item.topic
                                          case final subtitle?)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.space2,
                                          ),
                                          child: Text(
                                            subtitle,
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ),
                                      if (item.bestScore != null ||
                                          item.score != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.space3,
                                          ),
                                          child: Text(
                                            widget.history
                                                ? '${item.score}/100'
                                                : l.rlgBest(item.bestScore!),
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                          ),
                                        ),
                                      if (item.lastSubmittedAt != null)
                                        Text(
                                          DateFormat.yMMMd(
                                            Localizations.localeOf(
                                              context,
                                            ).toLanguageTag(),
                                          ).format(item.lastSubmittedAt!),
                                          style: theme.textTheme.bodySmall,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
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
