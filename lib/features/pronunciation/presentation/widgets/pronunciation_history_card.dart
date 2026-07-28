import 'package:flutter/material.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/attempt_summary_tile.dart';

final class PronunciationHistoryCard extends StatelessWidget {
  const PronunciationHistoryCard({
    required this.attempt,
    required this.onTap,
    super.key,
  });

  final PronunciationAttemptSummary attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AttemptSummaryTile(attempt: attempt, onTap: onTap);
  }
}
