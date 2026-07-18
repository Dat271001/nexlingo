import 'package:flutter/material.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_colored_text.dart';

final class PhonemeFeedbackChip extends StatelessWidget {
  const PhonemeFeedbackChip({required this.phoneme, super.key});

  final PronunciationPhonemeFeedback phoneme;

  @override
  Widget build(BuildContext context) {
    final statusLabel = detailedPronunciationStatusLabel(
      context,
      phoneme.status,
    );
    final color = detailedPronunciationStatusColor(context, phoneme.status);
    final score = phoneme.score;
    final label = score == null
        ? '${phoneme.symbol}: $statusLabel'
        : '${phoneme.symbol}: $statusLabel ($score)';
    final semanticLabel = score == null
        ? '${phoneme.symbol}, $statusLabel'
        : '${phoneme.symbol}, $statusLabel, score $score';

    return Semantics(
      label: semanticLabel,
      child: Chip(
        label: Text(label),
        side: BorderSide(color: color.withValues(alpha: 0.40)),
        backgroundColor: color.withValues(alpha: 0.08),
        labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
