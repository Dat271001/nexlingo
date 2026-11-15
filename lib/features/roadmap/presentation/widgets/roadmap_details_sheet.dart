import 'package:flutter/material.dart';

/// The modal owns its scrollable body; header and actions never move with it.
final class RoadmapDetailsSheet extends StatelessWidget {
  const RoadmapDetailsSheet({
    required this.title,
    required this.body,
    this.subtitle,
    this.eyebrow,
    this.footer,
    super.key,
  });
  final String title;
  final Widget? subtitle;
  final String? eyebrow;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final short = MediaQuery.sizeOf(context).height < 600;
    final compactTitle =
        short || MediaQuery.textScalerOf(context).scale(14) > 20;
    return FractionallySizedBox(
      heightFactor: short ? .94 : .84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            key: const Key('roadmapDetailsHeader'),
            padding: EdgeInsets.fromLTRB(20, short ? 8 : 16, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (eyebrow != null) ...[
                            Text(
                              eyebrow!,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Tooltip(
                            message: title,
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  (compactTitle
                                          ? theme.textTheme.titleMedium
                                          : theme.textTheme.titleLarge)
                                      ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      style: ButtonStyle(
                        overlayColor: WidgetStatePropertyAll(
                          theme.colorScheme.primary.withValues(alpha: .06),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                if (subtitle != null) ...[const SizedBox(height: 8), subtitle!],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: body),
          if (footer != null) ...[
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                key: const Key('roadmapDetailsFooter'),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: footer,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
