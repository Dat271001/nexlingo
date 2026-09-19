import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class PracticePage extends StatelessWidget {
  const PracticePage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.practiceTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const PageStorageKey('practiceOverview'),
          padding: ContentConstraints.pagePadding(
            MediaQuery.sizeOf(context).width,
          ),
          children: [
            _PracticeChoice(
              key: const Key('practicePronunciation'),
              icon: Icons.mic_rounded,
              title: l.practicePronunciationLearningTitle,
              description: l.practicePronunciationLearningDescription,
              onTap: () => context.go(AppRoutes.pronunciationList),
            ),
            const SizedBox(height: AppSpacing.lg),
            _PracticeChoice(
              key: const Key('practiceSpeaking'),
              icon: Icons.record_voice_over_rounded,
              title: l.speakingTitle,
              description: l.practiceSpeakingDescription,
              onTap: () => context.go(AppRoutes.speaking),
            ),
          ],
        ),
      ),
    );
  }
}

final class _PracticeChoice extends StatelessWidget {
  const _PracticeChoice({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    super.key,
  });
  final IconData icon;
  final String title, description;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
