import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';

final class IpaPhonemeCard extends StatelessWidget {
  const IpaPhonemeCard({
    required this.phoneme,
    this.onTap,
    this.trailing,
    this.compact = false,
    super.key,
  });

  final IpaPhoneme phoneme;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool compact;

  static int columnsFor(double width, TextScaler scaler) {
    final columns =
        ((width + AppSpacing.space3) / (scaler.scale(128) + AppSpacing.space3))
            .floor();
    return columns.clamp(1, width >= 840 ? 6 : 4);
  }

  static double compactHeight(
    BuildContext context, {
    required Iterable<IpaPhoneme> phonemes,
    required double width,
    bool hasTrailing = false,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final contentWidth = width - AppSpacing.space3 * 2;
    final trailingExtent = hasTrailing
        ? AppMetrics.touchTarget
        : AppMetrics.iconSmall;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: locale,
    );
    var height = AppMetrics.touchTarget;
    // Match the compact card's text and badge layout at the actual grid width.
    for (final phoneme in phonemes) {
      painter.text = TextSpan(
        text: phoneme.symbol,
        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      );
      painter.maxLines = null;
      painter.layout(
        maxWidth: math.max(
          1,
          contentWidth - AppSpacing.space2 - trailingExtent,
        ),
      );
      final headerHeight = math.max(painter.height, trailingExtent);
      painter.text = TextSpan(
        text: _displayName(phoneme, locale.languageCode),
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      );
      painter.layout(maxWidth: math.max(1, contentWidth));
      final nameHeight = painter.height;
      final commonError = phoneme.isCommonVietnameseError == true;
      var metadataHeight = commonError ? AppMetrics.iconSmall : 0.0;
      final cefr = phoneme.cefrIntroLevel?.rawValue?.trim();
      if (cefr != null && cefr.isNotEmpty) {
        painter.text = TextSpan(
          text: cefr,
          style: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
        );
        painter.maxLines = 1;
        // Container includes the badge's one-pixel border in its padding.
        painter.layout(
          maxWidth: math.max(1, contentWidth - AppSpacing.space2 * 2 - 2),
        );
        final badgeHeight = painter.height + AppSpacing.space1 * 2 + 2;
        final badgeWidth = painter.width + AppSpacing.space2 * 2 + 2;
        metadataHeight =
            commonError &&
                AppMetrics.iconSmall + AppSpacing.space2 + badgeWidth >
                    contentWidth
            ? AppMetrics.iconSmall + AppSpacing.space1 + badgeHeight
            : math.max(metadataHeight, badgeHeight);
      }
      height = math.max(
        height,
        AppSpacing.space3 * 2 +
            headerHeight +
            AppSpacing.space1 +
            nameHeight +
            (metadataHeight > 0 ? AppSpacing.space2 + metadataHeight : 0),
      );
    }
    painter.dispose();
    return height.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final languageCode = Localizations.localeOf(context).languageCode;
    final displayName = _displayName(phoneme, languageCode);
    final cefrLabel = phoneme.cefrIntroLevel?.rawValue?.trim();
    final hasMetadata =
        phoneme.isCommonVietnameseError == true ||
        (cefrLabel != null && cefrLabel.isNotEmpty);

    return Semantics(
      button: true,
      label: context.l10n.ipaPhonemeOpenDetailSemantics(phoneme.symbol),
      child: Material(
        color: colors.surfaceRaised,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.outline),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        clipBehavior: compact ? Clip.none : Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: Padding(
            padding: EdgeInsets.all(
              compact ? AppSpacing.space3 : AppSpacing.space4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: compact && trailing != null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        phoneme.symbol,
                        maxLines: compact ? null : 1,
                        overflow: compact
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style:
                            (compact
                                    ? theme.textTheme.titleLarge
                                    : theme.textTheme.headlineSmall)
                                ?.copyWith(
                                  color: compact ? colors.link : colors.title,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    if (trailing case final trailing?)
                      if (compact)
                        SizedBox.square(
                          dimension: AppMetrics.touchTarget,
                          child: trailing,
                        )
                      else ...<Widget>[
                        trailing,
                        const SizedBox(width: AppSpacing.space1),
                      ],
                    if (!compact || trailing == null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: compact ? colors.muted : colors.link,
                        size: compact ? AppMetrics.iconSmall : AppMetrics.icon,
                      ),
                  ],
                ),
                SizedBox(
                  height: compact ? AppSpacing.space1 : AppSpacing.space2,
                ),
                Text(
                  displayName,
                  maxLines: compact ? null : 2,
                  overflow: compact
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.body,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (compact && hasMetadata)
                  const SizedBox(height: AppSpacing.space2),
                Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    if (phoneme.isCommonVietnameseError == true)
                      if (compact)
                        Tooltip(
                          message: context.l10n.ipaPhonemeCommonVietnameseError,
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: AppMetrics.iconSmall,
                            color: colors.warning,
                          ),
                        )
                      else
                        _IpaPhonemeBadge(
                          label: context.l10n.ipaPhonemeCommonVietnameseError,
                          color: colors.warning,
                        ),
                    if (cefrLabel != null && cefrLabel.isNotEmpty)
                      _IpaPhonemeBadge(label: cefrLabel, color: colors.info),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _displayName(IpaPhoneme phoneme, String languageCode) {
  final name = phoneme.name.resolve(languageCode)?.trim();
  return name == null || name.isEmpty ? phoneme.symbol : name;
}

final class _IpaPhonemeBadge extends StatelessWidget {
  const _IpaPhonemeBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: AppSpacing.space1,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
