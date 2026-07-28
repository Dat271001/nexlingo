import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/phoneme_feedback_chip.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_colored_text.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_word_feedback_card.dart';

final class PronunciationDetailedFeedbackSection extends StatelessWidget {
  const PronunciationDetailedFeedbackSection({
    required this.targetText,
    required this.detailedFeedback,
    super.key,
  });

  final String targetText;
  final PronunciationDetailedFeedback? detailedFeedback;

  @override
  Widget build(BuildContext context) {
    final feedback = detailedFeedback;
    final canRenderDetails = feedback != null && feedback.isRenderable;
    final phonemeReason = feedback?.phonemeAssessment?.reason?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          context.l10n.pronunciationDetailedFeedbackTitle,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!canRenderDetails) ...<Widget>[
          Text(context.l10n.pronunciationDetailedUnavailable),
          const SizedBox(height: AppSpacing.xs),
          Text(context.l10n.pronunciationOverallStillAvailable),
          if (phonemeReason != null && phonemeReason.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(phonemeReason),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
        PronunciationColoredText(
          targetText: targetText,
          detailedFeedback: canRenderDetails ? feedback : null,
          onWordSelected: canRenderDetails
              ? (word) => _showWordDetails(context, feedback, word)
              : null,
        ),
        if (canRenderDetails) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          ...feedback.words.map(
            (word) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PronunciationWordFeedbackCard(
                word: word,
                phonemeAssessmentAvailable:
                    feedback.phonemeAssessment?.available == true,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

void _showWordDetails(
  BuildContext context,
  PronunciationDetailedFeedback feedback,
  PronunciationWordFeedback word,
) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final l10n = context.l10n;
      final phonemes = word.phonemes;
      final canRenderPhonemes =
          feedback.phonemeAssessment?.available == true && phonemes.isNotEmpty;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(word.text, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              if (word.score case final score?)
                _DetailRow(label: l10n.pronunciationWordScore, value: '$score'),
              _DetailRow(
                label: l10n.pronunciationWordStatus,
                value: detailedPronunciationStatusLabel(context, word.status),
              ),
              if (word.alignmentConfidence case final confidence?)
                _DetailRow(
                  label: l10n.pronunciationAlignmentConfidence,
                  value: _percentage(confidence),
                ),
              if (canRenderPhonemes) ...<Widget>[
                const Divider(height: AppSpacing.xl),
                Text(
                  l10n.pronunciationPhonemeDetails,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: phonemes
                      .map((phoneme) => PhonemeFeedbackChip(phoneme: phoneme))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

final class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 168,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

String _percentage(double value) => '${(value * 100).toStringAsFixed(1)}%';
