import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

final class ContentMatchBanner extends StatelessWidget {
  const ContentMatchBanner({
    required this.targetText,
    required this.contentMatch,
    this.scoreStatus,
    super.key,
  });

  final String targetText;
  final PronunciationContentMatch? contentMatch;
  final PronunciationScoreStatus? scoreStatus;

  @override
  Widget build(BuildContext context) {
    final match = contentMatch;
    final status = match?.status;
    if (status == null && scoreStatus == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final color = contentMatchStatusColor(context, status);
    final message = _message(context, status);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(contentMatchStatusIcon(status), color: color, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  contentMatchStatusLabel(context, status),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: theme.textTheme.bodyMedium),
          ],
          if (status == ContentMatchStatus.mismatched) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _InlineDetail(
              label: context.l10n.targetSentence,
              value: targetText,
            ),
            if (match?.recognizedText case final recognizedText?)
              _InlineDetail(
                label: context.l10n.recognizedSentence,
                value: recognizedText,
              ),
          ],
          if (match != null &&
              (match.missingWords.isNotEmpty ||
                  match.substitutedWords.isNotEmpty ||
                  match.extraWords.isNotEmpty)) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _WordIssues(match: match),
          ],
        ],
      ),
    );
  }

  String? _message(BuildContext context, ContentMatchStatus? status) {
    final l10n = context.l10n;
    return switch (status) {
      ContentMatchStatus.partialMatch => l10n.contentPartialWarning,
      ContentMatchStatus.mismatched => l10n.contentMismatchWarning,
      ContentMatchStatus.unverifiable => l10n.contentUnverifiableWarning,
      _ => null,
    };
  }
}

final class _InlineDetail extends StatelessWidget {
  const _InlineDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: '$label: ',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: value, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

final class _WordIssues extends StatelessWidget {
  const _WordIssues({required this.match});

  final PronunciationContentMatch match;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      if (match.missingWords.isNotEmpty)
        _InlineDetail(
          label: context.l10n.missingWords,
          value: match.missingWords.map((word) => word.word).join(', '),
        ),
      if (match.substitutedWords.isNotEmpty)
        _InlineDetail(
          label: context.l10n.substitutedWords,
          value: match.substitutedWords
              .map((word) => '${word.targetWord} -> ${word.recognizedWord}')
              .join(', '),
        ),
      if (match.extraWords.isNotEmpty)
        _InlineDetail(
          label: context.l10n.extraWords,
          value: match.extraWords.map((word) => word.word).join(', '),
        ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }
}

String contentMatchStatusLabel(
  BuildContext context,
  ContentMatchStatus? status,
) {
  final l10n = context.l10n;
  return switch (status) {
    ContentMatchStatus.matched => l10n.contentMatched,
    ContentMatchStatus.partialMatch => l10n.contentPartiallyMatched,
    ContentMatchStatus.mismatched => l10n.contentMismatched,
    ContentMatchStatus.unverifiable || null => l10n.contentUnverifiable,
  };
}

String scoreStatusLabel(BuildContext context, PronunciationScoreStatus status) {
  return switch (status) {
    PronunciationScoreStatus.valid => context.l10n.contentMatched,
    PronunciationScoreStatus.limitedPartialContent =>
      context.l10n.contentPartiallyMatched,
    PronunciationScoreStatus.rejectedContentMismatch =>
      context.l10n.contentMismatched,
    PronunciationScoreStatus.unavailableContentUnverifiable =>
      context.l10n.contentUnverifiable,
  };
}

Color contentMatchStatusColor(
  BuildContext context,
  ContentMatchStatus? status,
) {
  return switch (status) {
    ContentMatchStatus.matched => AppColors.secondaryDark,
    ContentMatchStatus.partialMatch => AppColors.accentDark,
    ContentMatchStatus.mismatched => Theme.of(context).colorScheme.error,
    ContentMatchStatus.unverifiable ||
    null => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

IconData contentMatchStatusIcon(ContentMatchStatus? status) {
  return switch (status) {
    ContentMatchStatus.matched => Icons.verified_rounded,
    ContentMatchStatus.partialMatch => Icons.warning_amber_rounded,
    ContentMatchStatus.mismatched => Icons.error_rounded,
    ContentMatchStatus.unverifiable || null => Icons.help_outline_rounded,
  };
}
