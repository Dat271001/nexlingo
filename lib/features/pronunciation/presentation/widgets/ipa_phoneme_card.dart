import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';

final class IpaPhonemeCard extends StatelessWidget {
  const IpaPhonemeCard({
    required this.phoneme,
    this.onTap,
    this.trailing,
    super.key,
  });

  final IpaPhoneme phoneme;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final languageCode = Localizations.localeOf(context).languageCode;
    final resolvedName = phoneme.name.resolve(languageCode)?.trim();
    final displayName = resolvedName == null || resolvedName.isEmpty
        ? phoneme.symbol
        : resolvedName;
    final cefrLabel = phoneme.cefrIntroLevel?.rawValue?.trim();

    return Semantics(
      button: true,
      label: context.l10n.ipaPhonemeOpenDetailSemantics(phoneme.symbol),
      child: Material(
        color: colors.surfaceRaised,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.outline),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        phoneme.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.title,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    if (trailing case final trailing?) ...<Widget>[
                      trailing,
                      const SizedBox(width: AppSpacing.space1),
                    ],
                    Icon(Icons.chevron_right_rounded, color: colors.link),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.body,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space1,
                  children: <Widget>[
                    if (phoneme.isCommonVietnameseError == true)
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
