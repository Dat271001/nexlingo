import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';

final class CourseLeaderboardRow extends StatelessWidget {
  const CourseLeaderboardRow({required this.entry, super.key});

  final CourseLeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final medal = switch (entry.rank) {
      1 => dark ? const Color(0xFFE9BD52) : const Color(0xFF9C6A00),
      2 => dark ? const Color(0xFFB8C8D9) : const Color(0xFF61758B),
      3 => dark ? const Color(0xFFE3AC88) : const Color(0xFF9F5C32),
      _ => null,
    };
    final score = Text(
      entry.leaderboardScore.toStringAsFixed(1),
      style: theme.textTheme.titleMedium?.copyWith(
        color: medal ?? colors.primary,
        fontWeight: FontWeight.w700,
      ),
    );

    return Semantics(
      container: true,
      child: NexLingoCard(
        borderRadius: BorderRadius.circular(AppRadius.small),
        color: medal == null
            ? colors.surface
            : Color.alphaBlend(
                medal.withValues(alpha: dark ? .10 : .05),
                colors.surface,
              ),
        border: BorderSide(
          color:
              medal?.withValues(alpha: .32) ??
              colors.outlineVariant.withValues(alpha: .5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Row(
            children: [
              _RankBadge(rank: entry.rank, medal: medal),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final stackScore =
                        constraints.maxWidth < 240 ||
                        MediaQuery.textScalerOf(context).scale(14) > 20;
                    final name = Text(
                      entry.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (stackScore)
                          name
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: name),
                              const SizedBox(width: AppSpacing.space3),
                              score,
                            ],
                          ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          '${entry.submittedCount}/${entry.totalAssignments} '
                          '\u00b7 ${context.l10n.classroomStudyMinutes(entry.studyMinutes)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (stackScore) ...[
                          const SizedBox(height: AppSpacing.space1),
                          score,
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank, required this.medal});

  final int rank;
  final Color? medal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = medal ?? colors.onSurfaceVariant;

    return SizedBox(
      width: 52,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (medal != null) ...[
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.alphaBlend(
                    accent.withValues(alpha: .12),
                    colors.surface,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space2),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    color: accent,
                    size: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space1),
          ],
          Text(
            '#$rank',
            style: theme.textTheme.labelLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
