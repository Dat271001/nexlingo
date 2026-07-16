import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

final class PronunciationColoredText extends StatelessWidget {
  const PronunciationColoredText({
    required this.targetText,
    required this.detailedFeedback,
    this.onWordSelected,
    super.key,
  });

  final String targetText;
  final PronunciationDetailedFeedback? detailedFeedback;
  final ValueChanged<PronunciationWordFeedback>? onWordSelected;

  @override
  Widget build(BuildContext context) {
    final feedback = detailedFeedback;
    final textStyle = Theme.of(context).textTheme.titleLarge;
    final canRenderDetails = feedback != null && feedback.isRenderable;

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            label: canRenderDetails
                ? _semanticLabel(context, feedback)
                : targetText,
            child: Text.rich(
              TextSpan(
                style: textStyle,
                children: canRenderDetails
                    ? _segmentSpans(context, feedback)
                    : <InlineSpan>[
                        TextSpan(
                          text: targetText,
                          style: textStyle?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
              ),
              textScaler: MediaQuery.textScalerOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const PronunciationStatusLegend(),
        ],
      ),
    );
  }

  List<InlineSpan> _segmentSpans(
    BuildContext context,
    PronunciationDetailedFeedback feedback,
  ) {
    if (!_canUseServerOffsets(feedback)) {
      return _fallbackSegmentSpans(context, feedback);
    }

    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final word in feedback.words) {
      for (final segment in word.displaySegments) {
        final start = segment.startChar!;
        final end = segment.endChar!;
        _appendNeutralText(context, spans, targetText.substring(cursor, start));
        spans.add(_segmentSpan(context, segment, word));
        cursor = end;
      }
    }

    if (cursor < targetText.length) {
      _appendNeutralText(context, spans, targetText.substring(cursor));
    }

    if (spans.isEmpty) {
      _appendNeutralText(context, spans, targetText);
    }

    return spans;
  }

  bool _canUseServerOffsets(PronunciationDetailedFeedback feedback) {
    var cursor = 0;
    var hasOffsetSegment = false;

    for (final word in feedback.words) {
      if (word.displaySegments.isEmpty) {
        return false;
      }

      for (final segment in word.displaySegments) {
        final start = segment.startChar;
        final end = segment.endChar;
        if (start == null ||
            end == null ||
            start < cursor ||
            end < start ||
            end > targetText.length) {
          return false;
        }
        cursor = end;
        hasOffsetSegment = true;
      }
    }

    return hasOffsetSegment;
  }

  List<InlineSpan> _fallbackSegmentSpans(
    BuildContext context,
    PronunciationDetailedFeedback feedback,
  ) {
    final spans = <InlineSpan>[];

    for (final word in feedback.words) {
      if (word.displaySegments.isEmpty) {
        _appendWordFallback(context, spans, word);
        continue;
      }

      for (final segment in word.displaySegments) {
        if (spans.isNotEmpty) {
          _appendNeutralText(context, spans, ' ');
        }
        spans.add(_segmentSpan(context, segment, word));
      }
    }

    if (spans.isEmpty) {
      _appendNeutralText(context, spans, targetText);
    }

    return spans;
  }

  void _appendWordFallback(
    BuildContext context,
    List<InlineSpan> spans,
    PronunciationWordFeedback word,
  ) {
    if (spans.isNotEmpty) {
      _appendNeutralText(context, spans, ' ');
    }
    spans.add(
      _segmentSpan(
        context,
        PronunciationDisplaySegment(
          text: word.text,
          status: word.status,
          score: word.score,
        ),
        word,
      ),
    );
  }

  void _appendNeutralText(
    BuildContext context,
    List<InlineSpan> spans,
    String text,
  ) {
    if (text.isEmpty) {
      return;
    }
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  InlineSpan _segmentSpan(
    BuildContext context,
    PronunciationDisplaySegment segment,
    PronunciationWordFeedback word,
  ) {
    final label = _statusLabel(context, segment.status);
    final color = _statusColor(context, segment.status);
    final style = Theme.of(context).textTheme.titleLarge?.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: color,
      decorationThickness: 1.5,
      backgroundColor: color.withValues(alpha: 0.10),
    );
    final child = Text(segment.text, style: style);
    final selected = onWordSelected;

    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: Tooltip(
        message: label,
        child: Semantics(
          button: selected != null,
          label: '${segment.text}, $label',
          child: selected == null
              ? child
              : InkWell(
                  onTap: () => selected(word),
                  borderRadius: BorderRadius.circular(4),
                  child: child,
                ),
        ),
      ),
    );
  }

  String _semanticLabel(
    BuildContext context,
    PronunciationDetailedFeedback feedback,
  ) {
    final parts = <String>[];
    for (final word in feedback.words) {
      if (word.displaySegments.isEmpty) {
        parts.add('${word.text}: ${_statusLabel(context, word.status)}');
        continue;
      }
      for (final segment in word.displaySegments) {
        parts.add('${segment.text}: ${_statusLabel(context, segment.status)}');
      }
    }
    return parts.join(', ');
  }
}

final class PronunciationStatusLegend extends StatelessWidget {
  const PronunciationStatusLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: DetailedPronunciationStatus.values.map((status) {
        final color = _statusColor(context, status);
        return Chip(
          avatar: Icon(_statusIcon(status), size: 16, color: color),
          label: Text(_statusLabel(context, status)),
          side: BorderSide(color: color.withValues(alpha: 0.40)),
          backgroundColor: color.withValues(alpha: 0.08),
          labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        );
      }).toList(),
    );
  }
}

String detailedPronunciationStatusLabel(
  BuildContext context,
  DetailedPronunciationStatus status,
) {
  return _statusLabel(context, status);
}

Color detailedPronunciationStatusColor(
  BuildContext context,
  DetailedPronunciationStatus status,
) {
  return _statusColor(context, status);
}

Color _statusColor(BuildContext context, DetailedPronunciationStatus status) {
  return switch (status) {
    DetailedPronunciationStatus.correct => const Color(0xFF2E7D32),
    DetailedPronunciationStatus.nearlyCorrect => const Color(0xFFFFA000),
    DetailedPronunciationStatus.wrong => const Color(0xFFC62828),
    DetailedPronunciationStatus.unassessed => const Color(0xFF6B7280),
  };
}

IconData _statusIcon(DetailedPronunciationStatus status) {
  return switch (status) {
    DetailedPronunciationStatus.correct => Icons.check_circle_outline,
    DetailedPronunciationStatus.nearlyCorrect => Icons.warning_amber_rounded,
    DetailedPronunciationStatus.wrong => Icons.cancel_outlined,
    DetailedPronunciationStatus.unassessed => Icons.help_outline,
  };
}

String _statusLabel(BuildContext context, DetailedPronunciationStatus status) {
  final l10n = context.l10n;
  return switch (status) {
    DetailedPronunciationStatus.correct => l10n.pronunciationCorrect,
    DetailedPronunciationStatus.nearlyCorrect =>
      l10n.pronunciationNearlyCorrect,
    DetailedPronunciationStatus.wrong => l10n.pronunciationWrong,
    DetailedPronunciationStatus.unassessed => l10n.pronunciationUnassessed,
  };
}
