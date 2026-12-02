import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

Color? rankMedalColor(int? rank, bool dark) {
  return switch (rank) {
    1 => dark ? const Color(0xFFE9BD52) : const Color(0xFF9C6A00),
    2 => dark ? const Color(0xFFB8C8D9) : const Color(0xFF61758B),
    3 => dark ? const Color(0xFFE3AC88) : const Color(0xFF9F5C32),
    _ => null,
  };
}

final class LeaderboardRankBadge extends StatelessWidget {
  const LeaderboardRankBadge({
    required this.rank,
    required this.medal,
    this.compact = false,
    super.key,
  });

  final bool compact;
  final int rank;
  final Color? medal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = medal ?? colors.onSurfaceVariant;

    if (compact && medal != null && rank >= 1 && rank <= 3) {
      final (rim, face, ink) = switch (rank) {
        1 => (
          const Color(0xFFF3B51D),
          const Color(0xFFFFEB9C),
          const Color(0xFF815100),
        ),
        2 => (
          const Color(0xFFA1B8CA),
          const Color(0xFFDBE7EF),
          const Color(0xFF475F72),
        ),
        _ => (
          const Color(0xFFD79861),
          const Color(0xFFFFD7AB),
          const Color(0xFF824719),
        ),
      };
      return Semantics(
        label: '#$rank',
        excludeSemantics: true,
        child: SizedBox(
          width: 46,
          height: 33,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                bottom: -3,
                child: Icon(Icons.bookmark_rounded, size: 27, color: rim),
              ),
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: face,
                  border: Border.all(color: rim, width: 2.5),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$rank',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: compact ? 46 : 52,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (medal != null && !compact) ...[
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '#$rank',
              style: theme.textTheme.labelLarge?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
