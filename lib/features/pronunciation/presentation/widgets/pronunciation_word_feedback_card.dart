import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/phoneme_feedback_chip.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_colored_text.dart';

final class PronunciationWordFeedbackCard extends StatelessWidget {
  const PronunciationWordFeedbackCard({
    required this.word,
    required this.phonemeAssessmentAvailable,
    super.key,
  });

  final PronunciationWordFeedback word;
  final bool phonemeAssessmentAvailable;

  @override
  Widget build(BuildContext context) {
    final color = detailedPronunciationStatusColor(context, word.status);
    final label = detailedPronunciationStatusLabel(context, word.status);
    final phonemes = word.phonemes;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(_statusIcon(word.status), color: color, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      word.text,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (word.score case final score?)
                Chip(
                  label: Text('$score'),
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(color: color.withValues(alpha: 0.28)),
                ),
            ],
          ),
          if (phonemeAssessmentAvailable && phonemes.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: phonemes
                  .map((phoneme) => PhonemeFeedbackChip(phoneme: phoneme))
                  .toList(),
            ),
          ] else ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Chưa có dữ liệu âm vị cho từ này.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

IconData _statusIcon(DetailedPronunciationStatus status) {
  return switch (status) {
    DetailedPronunciationStatus.correct => Icons.check_circle_rounded,
    DetailedPronunciationStatus.nearlyCorrect => Icons.adjust_rounded,
    DetailedPronunciationStatus.wrong => Icons.error_rounded,
    DetailedPronunciationStatus.unassessed => Icons.help_outline_rounded,
  };
}
