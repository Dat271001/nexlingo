import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class VocabularyGameCard extends StatefulWidget {
  const VocabularyGameCard({
    required this.type,
    required this.onTap,
    super.key,
  });

  final MiniGameType type;
  final VoidCallback onTap;

  @override
  State<VocabularyGameCard> createState() => _VocabularyGameCardState();
}

final class _VocabularyGameCardState extends State<VocabularyGameCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedScale(
      scale: _pressed && !reducedMotion ? AppMetrics.gameCardPressedScale : 1,
      duration: reducedMotion ? Duration.zero : AppMetrics.stateChange,
      curve: Curves.easeOutCubic,
      child: Semantics(
        button: true,
        child: NexLingoCard(
          level: NexLingoCardLevel.interactive,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final text = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vocabularyGameLabel(context, widget.type),
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        vocabularyGameDescription(context, widget.type),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                  final icon = VocabularyGameIcon(type: widget.type);
                  final chevron = ExcludeSemantics(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  );
                  if (constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(16) > 20) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [icon, const Spacer(), chevron]),
                        const SizedBox(height: AppSpacing.space3),
                        text,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      icon,
                      const SizedBox(width: AppSpacing.space4),
                      Expanded(child: text),
                      const SizedBox(width: AppSpacing.space2),
                      chevron,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class VocabularyGameIcon extends StatelessWidget {
  const VocabularyGameIcon({this.type, super.key});
  final MiniGameType? type;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = switch (type) {
      MiniGameType.wordScramble ||
      MiniGameType.matchingFlash => colors.onPrimaryContainer,
      _ => colors.primary,
    };
    return ExcludeSemantics(
      child: Container(
        width: AppMetrics.touchTarget,
        height: AppMetrics.touchTarget,
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            foreground.withValues(alpha: .10),
            colors.surface,
          ),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Icon(
          type == null
              ? Icons.sports_esports_outlined
              : vocabularyGameIcon(type!),
          color: foreground,
        ),
      ),
    );
  }
}
