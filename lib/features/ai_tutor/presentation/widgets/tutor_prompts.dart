import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

class TutorPrompts extends StatelessWidget {
  const TutorPrompts({super.key, required this.onPrompt});
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n,
        theme = Theme.of(context),
        colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        children: [
          if (constraints.maxHeight >= 260)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space1,
                0,
                AppSpacing.space1,
                AppSpacing.space3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.tutorHello,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          l.tutorEmpty,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    'assets/rive/image.png',
                    height: 48,
                    width: 48,
                    cacheHeight: 120,
                    excludeFromSemantics: true,
                  ),
                ],
              ),
            ),
          for (final (text, icon) in [
            (l.tutorPromptGrammar, Icons.auto_awesome_rounded),
            (l.tutorPromptCorrect, Icons.edit_note_rounded),
            (l.tutorPromptVocabulary, Icons.translate_rounded),
            (l.tutorPromptCompare, Icons.compare_arrows_rounded),
            (l.tutorPromptToday, Icons.today_outlined),
            (l.tutorPromptMistakes, Icons.spellcheck_rounded),
          ])
            _PromptRow(text: text, icon: icon, onPrompt: onPrompt),
        ],
      ),
    );
  }
}

class _PromptRow extends StatelessWidget {
  const _PromptRow({
    required this.text,
    required this.icon,
    required this.onPrompt,
  });
  final String text;
  final IconData icon;
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: radius,
        onTap: () => onPrompt(text),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space1,
            vertical: AppSpacing.space4,
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: colors.primary),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
