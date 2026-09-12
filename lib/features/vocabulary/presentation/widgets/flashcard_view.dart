import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class FlashcardView extends StatelessWidget {
  const FlashcardView({
    required this.word,
    required this.revealed,
    required this.onReveal,
    this.definition,
    this.ipa,
    this.imageUrl,
    this.contextContent = const <Widget>[],
    this.audioActions = const <Widget>[],
    super.key,
  });

  final String word;
  final bool revealed;
  final VoidCallback? onReveal;
  final String? definition;
  final String? ipa;
  final String? imageUrl;
  final List<Widget> contextContent;
  final List<Widget> audioActions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Material(
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.small),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (imageUrl?.trim().isNotEmpty == true) ...<Widget>[
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          semanticLabel: context.l10n.vocabImageUnavailable,
                          size: AppSpacing.space12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    word,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (ipa?.trim().isNotEmpty == true) ...<Widget>[
                  const SizedBox(height: AppSpacing.space2),
                  Text(ipa!, textAlign: TextAlign.center),
                ],
                if (audioActions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.space4),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    children: audioActions,
                  ),
                ],
                const SizedBox(height: AppSpacing.space5),
                AnimatedSize(
                  duration: duration,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: duration,
                    child: revealed
                        ? Semantics(
                            key: const Key('vocabRevealedMeaning'),
                            liveRegion: true,
                            child: Text(
                              definition?.trim().isNotEmpty == true
                                  ? definition!
                                  : context.l10n.vocabNoDefinition,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              key: const Key('vocabReveal'),
                              onPressed: onReveal,
                              icon: const Icon(Icons.flip_outlined),
                              label: Text(
                                context.l10n.vocabReveal,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (revealed && contextContent.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.space5),
          ...contextContent,
        ],
      ],
    );
  }
}
