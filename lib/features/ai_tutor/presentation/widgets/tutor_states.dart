import 'package:flutter/material.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

class TutorNotice extends StatelessWidget {
  const TutorNotice(
    this.message, {
    super.key,
    required this.action,
    required this.label,
  });
  final String message, label;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.space5),
    child: Column(
      children: [
        const Icon(Icons.auto_awesome_outlined, size: 36),
        const SizedBox(height: AppSpacing.space3),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.space4),
        FilledButton.icon(
          onPressed: action,
          icon: const Icon(Icons.arrow_forward),
          label: Text(label),
        ),
      ],
    ),
  );
}

class TutorWidth extends StatelessWidget {
  const TutorWidth({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ContentConstraints.readableMaxWidth,
      ),
      child: child,
    ),
  );
}
