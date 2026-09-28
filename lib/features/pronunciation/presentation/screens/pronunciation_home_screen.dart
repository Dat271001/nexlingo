import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';

final class PronunciationHomeScreen extends StatelessWidget {
  const PronunciationHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.primarySubtle,
        title: Text(l10n.pronunciationTitle),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                key: const Key('pronunciationHomeScreen'),
                constraints: const BoxConstraints(maxWidth: 560),
                child: NexLingoLayeredContent(
                  header: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.pronunciationTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.title,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        l10n.pronunciationPractice,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PronunciationHomeAction(
                        actionKey: const Key(
                          'pronunciationHomeIpaLibraryAction',
                        ),
                        icon: Icons.library_books_rounded,
                        title: l10n.pronunciationHomeIpaLibraryTitle,
                        description:
                            l10n.pronunciationHomeIpaLibraryDescription,
                        onTap: () =>
                            context.push(AppRoutes.pronunciationIpaLibrary),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _PronunciationHomeAction(
                        actionKey: const Key('pronunciationHomeRulesAction'),
                        icon: Icons.menu_book_rounded,
                        title: l10n.pronunciationHomeRulesTitle,
                        description: l10n.pronunciationHomeRulesDescription,
                        onTap: () => context.push(AppRoutes.pronunciationRules),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _PronunciationHomeAction(
                        actionKey: const Key(
                          'pronunciationHomeMinimalPairsAction',
                        ),
                        icon: Icons.compare_arrows_rounded,
                        title: l10n.pronunciationHomeMinimalPairsTitle,
                        description:
                            l10n.pronunciationHomeMinimalPairsDescription,
                        onTap: () =>
                            context.push(AppRoutes.pronunciationMinimalPairs),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _PronunciationHomeAction(
                        actionKey: const Key('pronunciationHomeMasteryAction'),
                        icon: Icons.insights_rounded,
                        title: l10n.pronunciationHomeMasteryTitle,
                        description: l10n.pronunciationHomeMasteryDescription,
                        onTap: () =>
                            context.push(AppRoutes.pronunciationMastery),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      _PronunciationHomeAction(
                        actionKey: const Key(
                          'pronunciationHomeBookmarksAction',
                        ),
                        icon: Icons.bookmark_outline_rounded,
                        title: l10n.pronunciationHomeBookmarksTitle,
                        description: l10n.pronunciationHomeBookmarksDescription,
                        onTap: () =>
                            context.push(AppRoutes.pronunciationBookmarks),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _PronunciationHomeAction extends StatelessWidget {
  const _PronunciationHomeAction({
    required this.actionKey,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final Key actionKey;
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    return Material(
      color: colors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: InkWell(
        key: actionKey,
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Row(
            children: <Widget>[
              Icon(icon, color: colors.muted),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.title,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Icon(Icons.chevron_right_rounded, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
