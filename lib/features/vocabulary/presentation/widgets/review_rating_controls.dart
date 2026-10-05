import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';

final class ReviewRatingControls extends StatelessWidget {
  const ReviewRatingControls({
    required this.onSelected,
    this.selected,
    this.loading = false,
    super.key,
  });

  final ValueChanged<ReviewRating>? onSelected;
  final ReviewRating? selected;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.vocabRateRecall, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.space2),
        LayoutBuilder(
          builder: (context, constraints) {
            final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
            return Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (final rating in ReviewRating.values)
                  SizedBox(
                    width:
                        (constraints.maxWidth -
                            AppSpacing.space2 *
                                ((largeText || rating.index < 2) ? 1 : 2)) /
                        ((largeText || rating.index < 2) ? 2 : 3),
                    child: Semantics(
                      selected: selected == rating,
                      child: OutlinedButton(
                        key: Key('vocabRate-${rating.backendValue}'),
                        onPressed: loading || onSelected == null
                            ? null
                            : () => onSelected!(rating),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, AppMetrics.touchTarget),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space2,
                            vertical: AppSpacing.space3,
                          ),
                          foregroundColor: colors.onSurface,
                          backgroundColor: selected == rating
                              ? colors.primaryContainer
                              : colors.surface,
                          side: BorderSide(
                            color: switch (rating) {
                              ReviewRating.again => colors.error.withValues(
                                alpha: .4,
                              ),
                              ReviewRating.hard =>
                                context.appColors.warning.withValues(alpha: .4),
                              ReviewRating.fair => colors.outlineVariant,
                              ReviewRating.good => colors.primary.withValues(
                                alpha: .4,
                              ),
                              ReviewRating.easy =>
                                context.appColors.success.withValues(alpha: .4),
                            },
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium,
                            ),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Visibility(
                              visible: !loading || selected != rating,
                              maintainSize: true,
                              maintainAnimation: true,
                              maintainState: true,
                              child: Text(
                                reviewRatingLabel(context, rating),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (loading && selected == rating)
                              NexLingoLoader(
                                size: AppMetrics.iconSmall,
                                showBrand: false,
                                semanticLabel:
                                    '${reviewRatingLabel(context, rating)}, ${l.vocabSubmitting}',
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String reviewRatingLabel(BuildContext context, ReviewRating rating) =>
    switch (rating) {
      ReviewRating.again => context.l10n.vocabAgain,
      ReviewRating.hard => context.l10n.vocabHard,
      ReviewRating.fair => context.l10n.vocabFair,
      ReviewRating.good => context.l10n.vocabGood,
      ReviewRating.easy => context.l10n.vocabEasy,
    };
